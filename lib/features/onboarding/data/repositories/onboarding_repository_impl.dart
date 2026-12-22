import '../../domain/entities/onboarding_page_entity.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_local_data_source.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  Future<List<OnboardingPageEntity>> getOnboardingPages() =>
      _localDataSource.getOnboardingPages();

  @override
  Future<void> completeOnboarding() => _localDataSource.setOnboardingCompleted();

  @override
  Future<bool> isOnboardingCompleted() => _localDataSource.isOnboardingCompleted();
}
