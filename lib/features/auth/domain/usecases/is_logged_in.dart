import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class IsLoggedIn implements UseCase<bool, NoParams> {
  const IsLoggedIn(this._repository);

  final AuthRepository _repository;

  @override
  Future<bool> call(NoParams params) => _repository.isLoggedIn();
}
