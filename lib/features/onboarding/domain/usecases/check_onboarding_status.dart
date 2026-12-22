import '../../../../core/usecase/usecase.dart';
import '../repositories/onboarding_repository.dart';

/// Returns `true` if the user has already finished (or skipped) onboarding.
class CheckOnboardingStatus implements UseCase<bool, NoParams> {
  const CheckOnboardingStatus(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<bool> call(NoParams params) => _repository.isOnboardingCompleted();
}
