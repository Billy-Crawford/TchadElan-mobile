/// Utilisateur authentifié TchadElan (réponse `/api/v1/auth/`).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    this.phoneE164,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.isEmailVerified,
    this.acceptedTermsVersion = '',
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneE164: json['phone_e164']?.toString(),
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      role: json['role']?.toString() ?? 'student',
      isEmailVerified: json['is_email_verified'] == true,
      acceptedTermsVersion: json['accepted_terms_version']?.toString() ?? '',
    );
  }

  final String id;
  final String email;
  final String? phoneE164;
  final String firstName;
  final String lastName;
  final String role;
  final bool isEmailVerified;
  final String acceptedTermsVersion;

  String get fullName => '$firstName $lastName'.trim();
}

/// Paire de jetons JWT + utilisateur renvoyée par `/api/v1/auth/login/`.
class AuthLoginResult {
  const AuthLoginResult({
    required this.access,
    required this.refresh,
    required this.user,
  });

  factory AuthLoginResult.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return AuthLoginResult(
      access: json['access']?.toString() ?? '',
      refresh: json['refresh']?.toString() ?? '',
      user: AuthUser.fromJson(
        userJson is Map<String, dynamic> ? userJson : const <String, dynamic>{},
      ),
    );
  }

  final String access;
  final String refresh;
  final AuthUser user;
}
