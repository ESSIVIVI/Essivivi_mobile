import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_models.dart';

/// Session telle qu'elle est persistée sur l'appareil.
class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final AuthUser user;
}

abstract class TokenStorage {
  Future<StoredSession?> read();

  Future<void> write(AuthSession session);

  Future<void> clear();
}

/// Stockage chiffré des jetons (Keychain iOS / Keystore Android).
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _accessKey = 'essivivi.access_token';
  static const String _refreshKey = 'essivivi.refresh_token';
  static const String _userKey = 'essivivi.user';

  final FlutterSecureStorage _storage;

  @override
  Future<StoredSession?> read() async {
    try {
      final access = await _storage.read(key: _accessKey);
      final refresh = await _storage.read(key: _refreshKey);
      final rawUser = await _storage.read(key: _userKey);
      if (access == null || refresh == null || rawUser == null) {
        return null;
      }
      final user = AuthUser.fromJson(
        jsonDecode(rawUser) as Map<String, dynamic>,
      );
      return StoredSession(
        accessToken: access,
        refreshToken: refresh,
        user: user,
      );
    } catch (_) {
      // Plugin indisponible (tests) ou données corrompues : on repart de zéro.
      return null;
    }
  }

  @override
  Future<void> write(AuthSession session) async {
    try {
      await _storage.write(key: _accessKey, value: session.accessToken);
      await _storage.write(key: _refreshKey, value: session.refreshToken);
      await _storage.write(
        key: _userKey,
        value: jsonEncode(session.user.toJson()),
      );
    } catch (_) {
      // Ne jamais empêcher la connexion à cause du stockage.
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
      await _storage.delete(key: _userKey);
    } catch (_) {
      // Rien à faire.
    }
  }
}

/// Implémentation en mémoire, pratique pour les tests.
class MemoryTokenStorage implements TokenStorage {
  StoredSession? _session;

  @override
  Future<StoredSession?> read() async => _session;

  @override
  Future<void> write(AuthSession session) async {
    _session = StoredSession(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      user: session.user,
    );
  }

  @override
  Future<void> clear() async {
    _session = null;
  }
}
