import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  const LoginParams({
    required this.identifier,
    required this.password,
    this.rememberMe = false,
  });

  final String identifier;
  final String password;
  final bool rememberMe;
}

class Login implements UseCase<AuthSession, LoginParams> {
  const Login(this._repository);

  final AuthRepository _repository;

  @override
  Future<AuthSession> call(LoginParams params) => _repository.login(
        identifier: params.identifier,
        password: params.password,
        rememberMe: params.rememberMe,
      );
}
