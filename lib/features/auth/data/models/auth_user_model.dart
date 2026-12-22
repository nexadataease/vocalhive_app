import '../../domain/entities/auth_user.dart';

/// Maps the user JSON from the backend to [AuthUser].
///
/// Accepts common key names so small backend changes do not break the app.
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.phone,
    super.avatarUrl,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: (json['id'] ?? json['uuid'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['name'] ?? json['username'] ?? '')
          .toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone'] as String?,
      avatarUrl: (json['avatar_url'] ?? json['avatar']) as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'avatar_url': avatarUrl,
      };
}
