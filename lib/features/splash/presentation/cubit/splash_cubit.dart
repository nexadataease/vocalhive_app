import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../auth/domain/usecases/is_logged_in.dart';
import '../../../onboarding/domain/usecases/check_onboarding_status.dart';

enum SplashState { loading, showOnboarding, showAuth, showHome }

/// Decides where a fresh app launch goes. A Cubit is enough here: there are
/// no user events, just one check.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required this.checkOnboardingStatus,
    required this.isLoggedIn,
  }) : super(SplashState.loading);

  final CheckOnboardingStatus checkOnboardingStatus;
  final IsLoggedIn isLoggedIn;

  static const _minSplashDuration = Duration(milliseconds: 1500);

  Future<void> init() async {
    final results = await Future.wait([
      checkOnboardingStatus(const NoParams()),
      isLoggedIn(const NoParams()),
      Future<void>.delayed(_minSplashDuration),
    ]);
    final hasCompletedOnboarding = results.first as bool;
    final hasSession = results[1] as bool;

    if (hasSession) {
      emit(SplashState.showHome);
    } else if (hasCompletedOnboarding) {
      emit(SplashState.showAuth);
    } else {
      emit(SplashState.showOnboarding);
    }
  }
}
