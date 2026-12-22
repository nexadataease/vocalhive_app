part of 'onboarding_bloc.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when the screen opens: loads the slides.
final class OnboardingStarted extends OnboardingEvent {
  const OnboardingStarted();
}

/// Fired when the user swipes the PageView.
final class OnboardingPageChanged extends OnboardingEvent {
  const OnboardingPageChanged(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

/// "Next" button. On the last slide it finishes onboarding.
final class OnboardingNextPressed extends OnboardingEvent {
  const OnboardingNextPressed();
}

/// "Skip" button: finish onboarding straight away.
final class OnboardingSkipPressed extends OnboardingEvent {
  const OnboardingSkipPressed();
}
