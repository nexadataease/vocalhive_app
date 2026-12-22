import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/onboarding_page_entity.dart';
import '../../domain/usecases/complete_onboarding.dart';
import '../../domain/usecases/get_onboarding_pages.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({
    required this.getOnboardingPages,
    required this.completeOnboarding,
  }) : super(const OnboardingState()) {
    on<OnboardingStarted>(_onStarted);
    on<OnboardingPageChanged>(_onPageChanged);
    on<OnboardingNextPressed>(_onNextPressed);
    on<OnboardingSkipPressed>(_onSkipPressed);
  }

  final GetOnboardingPages getOnboardingPages;
  final CompleteOnboarding completeOnboarding;

  Future<void> _onStarted(
    OnboardingStarted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      final pages = await getOnboardingPages(const NoParams());
      emit(state.copyWith(
        status: OnboardingStatus.ready,
        pages: pages,
        currentIndex: 0,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: OnboardingStatus.failure,
        errorMessage: 'Could not load onboarding. Please try again.',
      ));
    }
  }

  void _onPageChanged(
    OnboardingPageChanged event,
    Emitter<OnboardingState> emit,
  ) {
    if (event.index < 0 || event.index >= state.pages.length) return;
    emit(state.copyWith(currentIndex: event.index));
  }

  Future<void> _onNextPressed(
    OnboardingNextPressed event,
    Emitter<OnboardingState> emit,
  ) async {
    if (state.isLastPage) {
      await _finish(emit);
    } else {
      emit(state.copyWith(currentIndex: state.currentIndex + 1));
    }
  }

  Future<void> _onSkipPressed(
    OnboardingSkipPressed event,
    Emitter<OnboardingState> emit,
  ) =>
      _finish(emit);

  Future<void> _finish(Emitter<OnboardingState> emit) async {
    if (state.status == OnboardingStatus.completing ||
        state.status == OnboardingStatus.completed) {
      return; // guard against double taps
    }
    emit(state.copyWith(status: OnboardingStatus.completing));
    try {
      await completeOnboarding(const NoParams());
      emit(state.copyWith(status: OnboardingStatus.completed));
    } catch (_) {
      emit(state.copyWith(
        status: OnboardingStatus.failure,
        errorMessage: 'Something went wrong. Please try again.',
      ));
    }
  }
}
