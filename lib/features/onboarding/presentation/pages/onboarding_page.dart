import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/onboarding_bloc.dart';
import '../widgets/onboarding_bottom_bar.dart';
import '../widgets/onboarding_slide.dart';

/// Entry point for the route: provides the bloc, then builds the view.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Old dark design: keep the dark theme even though the app is now light.
    return Theme(
      data: AppTheme.dark,
      child: BlocProvider(
        create: (_) => sl<OnboardingBloc>()..add(const OnboardingStarted()),
        child: const OnboardingView(),
      ),
    );
  }
}

/// The UI. Kept separate from [OnboardingPage] so tests can inject a bloc.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Keeps the PageView in sync when the bloc changes the index
  /// (e.g. "Next" was tapped). Swipes already match, so they are ignored.
  void _syncPage(int index) {
    if (!_pageController.hasClients) return;
    final current = _pageController.page?.round();
    if (current != index) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OnboardingBloc, OnboardingState>(
          listenWhen: (p, c) => p.currentIndex != c.currentIndex,
          listener: (_, state) => _syncPage(state.currentIndex),
        ),
        BlocListener<OnboardingBloc, OnboardingState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            if (state.status == OnboardingStatus.completed) {
              context.go(AppRoutes.auth);
            } else if (state.status == OnboardingStatus.failure &&
                state.pages.isNotEmpty &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
          },
        ),
      ],
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
          child: SafeArea(
            child: BlocBuilder<OnboardingBloc, OnboardingState>(
              buildWhen: (p, c) => p.pages != c.pages || p.status != c.status,
              builder: (context, state) {
                if (state.pages.isEmpty) {
                  return state.status == OnboardingStatus.failure
                      ? _ErrorView(message: state.errorMessage)
                      : const Center(child: CircularProgressIndicator());
                }

                return Column(
                  children: [
                    const _TopBar(),
                    Expanded(
                      child: PageView.builder(
                        key: const Key('onboarding_page_view'),
                        controller: _pageController,
                        itemCount: state.pages.length,
                        onPageChanged: (i) => context
                            .read<OnboardingBloc>()
                            .add(OnboardingPageChanged(i)),
                        itemBuilder: (_, i) =>
                            OnboardingSlide(page: state.pages[i]),
                      ),
                    ),
                    const OnboardingBottomBar(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
      child: Row(
        children: [
          RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              children: [
                TextSpan(text: 'Vocal', style: TextStyle(color: Colors.white)),
                TextSpan(text: 'hive', style: TextStyle(color: AppColors.accent)),
              ],
            ),
          ),
          const Spacer(),
          BlocSelector<OnboardingBloc, OnboardingState, bool>(
            selector: (state) => state.isLastPage,
            builder: (context, isLastPage) {
              // Hide "Skip" on the last slide, but keep its space so the
              // layout doesn't jump.
              return AnimatedOpacity(
                opacity: isLastPage ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: TextButton(
                  key: const Key('onboarding_skip_button'),
                  onPressed: isLastPage
                      ? null
                      : () => context
                          .read<OnboardingBloc>()
                          .add(const OnboardingSkipPressed()),
                  child: const Text('Skip'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  context.read<OnboardingBloc>().add(const OnboardingStarted()),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
