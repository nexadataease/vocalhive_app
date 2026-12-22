import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/onboarding_bloc.dart';
import 'page_indicator.dart';

class OnboardingBottomBar extends StatelessWidget {
  const OnboardingBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      buildWhen: (prev, curr) =>
          prev.currentIndex != curr.currentIndex ||
          prev.status != curr.status ||
          prev.pages.length != curr.pages.length,
      builder: (context, state) {
        final isBusy = state.status == OnboardingStatus.completing;

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PageIndicator(
                count: state.pages.length,
                currentIndex: state.currentIndex,
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                key: const Key('onboarding_next_button'),
                onPressed: isBusy
                    ? null
                    : () => context
                        .read<OnboardingBloc>()
                        .add(const OnboardingNextPressed()),
                child: isBusy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(state.isLastPage ? 'Get Started' : 'Next'),
              ),
            ],
          ),
        );
      },
    );
  }
}
