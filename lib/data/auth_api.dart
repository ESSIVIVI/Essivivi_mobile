import 'api_client.dart';
import 'api_exception.dart';
import 'auth_models.dart';

/// Points d'entrée d'authentification de l'API ESSIVIVI.
class AuthApi {
  AuthApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<LoginOutcome> login({
    required String email,
    required String password,
  }) async {
    final json = await _client.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );

    if (json['two_factor_required'] == true) {
      final emailFromServer = json['email'];
      return LoginNeedsTwoFactor(
        emailFromServer is String ? emailFromServer : email,
      );
    }

    return LoginSucceeded(_sessionFromJson(json));
  }

  Future<AuthSession> verifyTwoFactor({
    required String email,
    required String code,
  }) async {
    final json = await _client.post(
      '/auth/2fa/verify',
      body: {'email': email, 'totp_code': code},
    );
    return _sessionFromJson(json);
  }

  Future<AuthSession> verifyBackupCode({
    required String email,
    required String code,
  }) async {
    final json = await _client.post(
      '/auth/2fa/backup',
      body: {'email': email, 'backup_code': code},
    );
    return _sessionFromJson(json);
  }

  Future<AuthSession> verifyEmail({
    required String email,
    required String code,
  }) async {
    final json = await _client.post(
      '/auth/email/verify',
      body: {'email': email, 'code': code},
    );
    return _sessionFromJson(json);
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
  }) async {
    await _client.post(
      '/auth/register',
      body: {
        'email': email,
        'phone': phone,
        'password': password,
        'confirm_password': confirmPassword,
        'first_name': firstName,
        'last_name': lastName,
        'business_name': businessName,
        'establishment_type': establishmentType,
      },
    );
  }

  Future<String> refresh(String refreshToken) async {
    final json = await _client.post(
      '/auth/refresh',
      body: {'refresh': refreshToken},
    );
    final access = json['access'];
    if (access is! String || access.isEmpty) {
      throw const ApiException('Réponse du serveur invalide.');
    }
    return access;
  }

  Future<void> logout({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _client.post(
      '/auth/logout',
      body: {'refresh': refreshToken},
      token: accessToken,
    );
  }

  Future<AuthUser> me(String accessToken) async {
    final json = await _client.get('/me', token: accessToken);
    return AuthUser.fromJson(json);
  }

  Future<void> changePassword({
    required String accessToken,
    required String oldPassword,
    required String newPassword,
  }) async {
    await _client.post(
      '/auth/password/change',
      token: accessToken,
      body: {
        'current_password': oldPassword,
        'new_password': newPassword,
        'confirm_password': newPassword,
      },
    );
  }

  AuthSession _sessionFromJson(Map<String, dynamic> json) {
    final access = json['access'];
    final refresh = json['refresh'];
    final user = json['user'];

    if (access is! String ||
        refresh is! String ||
        user is! Map<String, dynamic>) {
      throw const ApiException('Réponse du serveur invalide.');
    }

    return AuthSession(
      accessToken: access,
      refreshToken: refresh,
      user: AuthUser.fromJson(user),
    );
  }
}
