import '../entities/onboarding_page_entity.dart';

/// Contract the presentation layer depends on. The data layer implements it.
abstract interface class OnboardingRepository {
  Future<List<OnboardingPageEntity>> getOnboardingPages();

  Future<void> completeOnboarding();

  Future<bool> isOnboardingCompleted();
}
