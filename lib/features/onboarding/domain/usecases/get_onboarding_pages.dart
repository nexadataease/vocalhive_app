import '../../../../core/usecase/usecase.dart';
import '../entities/onboarding_page_entity.dart';
import '../repositories/onboarding_repository.dart';

class GetOnboardingPages implements UseCase<List<OnboardingPageEntity>, NoParams> {
  const GetOnboardingPages(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<List<OnboardingPageEntity>> call(NoParams params) =>
      _repository.getOnboardingPages();
}
