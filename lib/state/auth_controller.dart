import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/api_exception.dart';
import '../data/auth_api.dart';
import '../data/auth_models.dart';
import '../data/token_storage.dart';

enum AuthStatus { initializing, unauthenticated, authenticated }

/// Source de vérité de la session : jetons, utilisateur et statut.
///
/// Utilisable partout via `AuthController.instance`.
class AuthController extends ChangeNotifier {
  AuthController({AuthApi? api, TokenStorage? storage})
    : _api = api ?? AuthApi(),
      _storage = storage ?? SecureTokenStorage();

  static AuthController? _instance;

  static AuthController get instance => _instance ??= AuthController();

  static set instance(AuthController controller) => _instance = controller;

  final AuthApi _api;
  final TokenStorage _storage;

  AuthStatus _status = AuthStatus.unauthenticated;
  AuthUser? _user;
  String? _accessToken;
  String? _refreshToken;
  bool _bootstrapped = false;

  AuthStatus get status => _status;

  AuthUser? get user => _user;

  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Restaure la session depuis le stockage sécurisé.
  ///
  /// Si un utilisateur est déjà mémorisé, l'application démarre
  /// immédiatement en mode connecté puis rafraîchit le profil en arrière-plan
  /// (utile hors ligne). Sinon, on tente `/me` avant de conclure.
  Future<void> bootstrap() async {
    if (_bootstrapped) {
      return;
    }
    _bootstrapped = true;

    final stored = await _storage.read();
    if (stored == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    _accessToken = stored.accessToken;
    _refreshToken = stored.refreshToken;
    _user = stored.user;
    _status = AuthStatus.authenticated;
    notifyListeners();

    unawaited(_refreshProfile());
  }

  /// Connexion. Renvoie soit une session complète, soit la demande de 2FA.
  Future<LoginOutcome> login({
    required String email,
    required String password,
  }) async {
    final outcome = await _api.login(email: email, password: password);
    if (outcome is LoginSucceeded) {
      await _applySession(outcome.session);
    }
    return outcome;
  }

  Future<void> verifyTwoFactor({
    required String email,
    required String code,
  }) async {
    final session = await _api.verifyTwoFactor(email: email, code: code);
    await _applySession(session);
  }

  Future<void> verifyBackupCode({
    required String email,
    required String code,
  }) async {
    final session = await _api.verifyBackupCode(email: email, code: code);
    await _applySession(session);
  }

  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    final session = await _api.verifyEmail(email: email, code: code);
    await _applySession(session);
  }

  Future<void> register({
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required String firstName,
    required String lastName,
    required String businessName,
    required String establishmentType,
  }) {
    return _api.register(
      email: email,
      phone: phone,
      password: password,
      confirmPassword: confirmPassword,
      firstName: firstName,
      lastName: lastName,
      businessName: businessName,
      establishmentType: establishmentType,
    );
  }

  /// Déconnexion immédiate côté application, puis révocation du refresh token.
  Future<void> logout() async {
    final access = _accessToken;
    final refresh = _refreshToken;

    _accessToken = null;
    _refreshToken = null;
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    await _storage.clear();

    if (access != null && refresh != null) {
      unawaited(_revoke(access, refresh));
    }
  }

  /// Renvoie un jeton d'accès valide, en le rafraîchissant si nécessaire.
  ///
  /// À utiliser par les futurs appels authentifiés.
  Future<String?> validAccessToken() async {
    final token = _accessToken;
    if (token == null) {
      return null;
    }
    if (!_isExpired(token)) {
      return token;
    }
    if (await _tryRefresh()) {
      return _accessToken;
    }
    await _clearSession();
    return null;
  }

  Future<void> _applySession(AuthSession session) async {
    _accessToken = session.accessToken;
    _refreshToken = session.refreshToken;
    _user = session.user;
    _status = AuthStatus.authenticated;
    notifyListeners();
    await _storage.write(session);
  }

  Future<void> _refreshProfile() async {
    final access = _accessToken;
    if (access == null) {
      return;
    }
    try {
      final user = await _api.me(access);
      _user = user;
      await _persist();
      notifyListeners();
    } on ApiException catch (error) {
      if (!error.isUnauthorized) {
        // Erreur réseau : on conserve la session en cache.
        return;
      }
      if (await _tryRefresh()) {
        try {
          final user = await _api.me(_accessToken!);
          _user = user;
          await _persist();
          notifyListeners();
          return;
        } on ApiException {
          // On retombe sur la déconnexion ci-dessous.
        }
      }
      await _clearSession();
    }
  }

  Future<bool> _tryRefresh() async {
    final refresh = _refreshToken;
    if (refresh == null) {
      return false;
    }
    try {
      final access = await _api.refresh(refresh);
      _accessToken = access;
      await _persist();
      return true;
    } on ApiException {
      return false;
    }
  }

  Future<void> _persist() async {
    final access = _accessToken;
    final refresh = _refreshToken;
    final user = _user;
    if (access == null || refresh == null || user == null) {
      return;
    }
    await _storage.write(
      AuthSession(accessToken: access, refreshToken: refresh, user: user),
    );
  }

  Future<void> _clearSession() async {
    _accessToken = null;
    _refreshToken = null;
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    await _storage.clear();
  }

  Future<void> _revoke(String access, String refresh) async {
    try {
      await _api.logout(accessToken: access, refreshToken: refresh);
    } catch (_) {
      // La session locale est déjà fermée : une erreur réseau est sans gravité.
    }
  }

  bool _isExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return false;
      }
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = payload['exp'];
      if (exp is! int) {
        return false;
      }
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(
        expiry.subtract(const Duration(seconds: 30)),
      );
    } catch (_) {
      return false;
    }
  }
}
