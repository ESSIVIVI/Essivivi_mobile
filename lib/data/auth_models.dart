/// Utilisateur authentifié, tel que renvoyé par `/auth/login` ou `/me`.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.role,
    this.firstName = '',
    this.lastName = '',
    this.phone,
    this.twoFactorEnabled = false,
  });

  final int id;
  final String email;
  final String role;
  final String firstName;
  final String lastName;
  final String? phone;
  final bool twoFactorEnabled;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? email : name;
  }

  bool get isClient => role == 'client';

  bool get isAgent => role == 'agent';

  String get roleLabel => switch (role) {
    'client' => 'Client',
    'agent' => 'Livreur',
    'gestionnaire' => 'Gestionnaire',
    'admin' => 'Administrateur',
    _ => 'Utilisateur',
  };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final roleValue = json['role'];
    final role = switch (roleValue) {
      final Map<dynamic, dynamic> map => (map['code'] ?? '').toString(),
      final String value => value,
      _ => '',
    };

    return AuthUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      email: (json['email'] as String?) ?? '',
      firstName: (json['first_name'] as String?) ?? '',
      lastName: (json['last_name'] as String?) ?? '',
      role: role,
      phone: json['phone'] as String?,
      twoFactorEnabled: json['two_factor_enabled'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'first_name': firstName,
    'last_name': lastName,
    'role': role,
    'phone': phone,
    'two_factor_enabled': twoFactorEnabled,
  };
}

/// Paire de jetons + utilisateur courant.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final AuthUser user;
}

/// Résultat possible d'une tentative de connexion.
sealed class LoginOutcome {
  const LoginOutcome();
}

class LoginSucceeded extends LoginOutcome {
  const LoginSucceeded(this.session);

  final AuthSession session;
}

class LoginNeedsTwoFactor extends LoginOutcome {
  const LoginNeedsTwoFactor(this.email);

  final String email;
}
