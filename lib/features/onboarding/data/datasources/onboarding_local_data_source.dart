import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../domain/entities/onboarding_page_entity.dart';
import '../models/onboarding_page_model.dart';

abstract interface class OnboardingLocalDataSource {
  Future<List<OnboardingPageModel>> getOnboardingPages();

  Future<void> setOnboardingCompleted();

  Future<bool> isOnboardingCompleted();
}

class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  const OnboardingLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  static const List<OnboardingPageModel> _pages = [
    OnboardingPageModel(
      title: 'Sing. Compete. Shine.',
      description:
          'Enter the Vocalhive virtual music contest and rise through 8 stages '
          'to become the season champion, all from your phone.',
      illustration: OnboardingIllustration.contest,
    ),
    OnboardingPageModel(
      title: 'Create with AI',
      description:
          'Generate beats and write songs in the AI studio. Turn an idea into '
          'a track in minutes.',
      illustration: OnboardingIllustration.aiStudio,
    ),
    OnboardingPageModel(
      title: 'Vote, Support & Earn',
      description:
          'Back your favourite artists, collect coins in your wallet and '
          'unlock rewards as you play.',
      illustration: OnboardingIllustration.rewards,
    ),
  ];

  @override
  Future<List<OnboardingPageModel>> getOnboardingPages() async => _pages;

  @override
  Future<void> setOnboardingCompleted() async {
    await _prefs.setBool(StorageKeys.onboardingCompleted, true);
  }

  @override
  Future<bool> isOnboardingCompleted() async =>
      _prefs.getBool(StorageKeys.onboardingCompleted) ?? false;
}
