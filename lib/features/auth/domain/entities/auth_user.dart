import 'package:equatable/equatable.dart';

/// A signed-in Vocalhive user.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;

  @override
  List<Object?> get props => [id, fullName, email, phone, avatarUrl];
}
