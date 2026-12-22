part of 'onboarding_bloc.dart';

enum OnboardingStatus { initial, loading, ready, completing, completed, failure }

final class OnboardingState extends Equatable {
  const OnboardingState({
    this.status = OnboardingStatus.initial,
    this.pages = const [],
    this.currentIndex = 0,
    this.errorMessage,
  });

  final OnboardingStatus status;
  final List<OnboardingPageEntity> pages;
  final int currentIndex;
  final String? errorMessage;

  bool get isLastPage => pages.isNotEmpty && currentIndex == pages.length - 1;

  OnboardingState copyWith({
    OnboardingStatus? status,
    List<OnboardingPageEntity>? pages,
    int? currentIndex,
    String? errorMessage,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      pages: pages ?? this.pages,
      currentIndex: currentIndex ?? this.currentIndex,
      // Cleared unless explicitly passed.
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, pages, currentIndex, errorMessage];
}
