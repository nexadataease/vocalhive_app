import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RegisterParams {
  const RegisterParams({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.password,
    required this.acceptedTerms,
  });

  final String fullName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String password;
  final bool acceptedTerms;
}

class Register implements UseCase<AuthSession, RegisterParams> {
  const Register(this._repository);

  final AuthRepository _repository;

  @override
  Future<AuthSession> call(RegisterParams params) => _repository.register(
        fullName: params.fullName,
        email: params.email,
        phone: params.phone,
        dateOfBirth: params.dateOfBirth,
        password: params.password,
        acceptedTerms: params.acceptedTerms,
      );
}
