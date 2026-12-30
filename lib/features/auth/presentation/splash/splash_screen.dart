// Splash 1-7 — Figma frames 2:77, 301:5154, 301:5238, 301:5350, 301:5469,
// 316:6060 and 316:6186 (390 x 844). A swipeable intro that ends at Welcome.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vocalhive_app/features/auth/presentation/widgets/splash_illustration.dart';
import 'package:vocalhive_app/features/auth/presentation/widgets/splash_widget.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/auth_models.dart';
import '../auth_controller.dart';


/// Text and artwork of Splash 2-7.
const _features = <_Feature>[
  _Feature(
    art: SplashArt.community,
    title: 'Connect With Your\nWorld',
    body: 'Follow creators, share posts, music and videos, chat with friends '
        'and join communities that match your vibe.',
    module: 'FEED & COMMUNITIES',
  ),
  _Feature(
    art: SplashArt.create,
    title: 'Create. Share.\nInspire.',
    body: 'Record music and videos, write posts and go live. Publish your work '
        'and let the world experience your creativity.',
    module: 'CREATE & PUBLISH',
  ),
  _Feature(
    art: SplashArt.entertainment,
    title: 'Entertainment\nWithout Limits',
    body: 'Book DJs for events, watch live sets, join battles, learn at the '
        'Mixhive Academy and shop for gear.',
    module: 'MIXHIVE · DJ BOOKINGS & LIVE SETS',
  ),
  _Feature(
    art: SplashArt.wallet,
    title: 'Create. Earn.\nGrow.',
    body: 'Send gifts, earn V-Coins and pay bills in one wallet. Airtime, '
        'data, electricity, cable TV and more.',
    module: 'WALLET · COINS, BILLS & AIRTIME',
  ),
  _Feature(
    art: SplashArt.studio,
    title: 'Your Studio,\nPowered by AI',
    body: 'Write songs with AI lyrics, generate music and beats, record or '
        'clone your voice and master every track in Vocal Studio.',
    module: 'VOCAL STUDIO · AI MUSIC',
  ),
  _Feature(
    art: SplashArt.contest,
    title: 'Compete.\nPerform. Win.',
    body: 'Enter the Virtual Reality Music Contest, perform across 8 stages, '
        'win judge scores and public votes, and take home the prize.',
    module: 'CONTEST · VIRTUAL REALITY SHOW',
  ),
];

class _Feature {
  const _Feature({
    required this.art,
    required this.title,
    required this.body,
    required this.module,
  });

  final SplashArt art;
  final String title;
  final String body;
  final String module;
}

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  /// How long a signed-in user sees the splash before going Home.
  static const _minSplashTime = Duration(seconds: 2);
  static final _pageCount = _features.length + 1;

  final _pages = PageController();
  final _sessionChecked = Completer<void>();
  int _index = 0;
  bool _leaving = false;

  bool get _isLast => _index == _pageCount - 1;
  bool get _signedIn => ref.read(authStateProvider) is AuthAuthenticated;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Signed-in users go straight Home. Everyone else sees the intro pages.
  Future<void> _boot() async {
    final minTime = Future<void>.delayed(_minSplashTime);
    try {
      await ref.read(authControllerProvider.notifier).restore();
    } finally {
      _sessionChecked.complete();
    }
    await minTime;
    if (!mounted || _leaving || !_signedIn) return;
    _leaving = true;
    context.go(Routes.home);
  }

  /// Skip and Get Started.
  Future<void> _finish() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    await _sessionChecked.future;
    if (!mounted) return;
    context.go(_signedIn ? Routes.home : Routes.welcome);
  }

  void _goTo(int page) {
    if (_leaving) return;
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() => _isLast ? _finish() : _goTo(_index + 1);
  void _back() => _goTo(_index - 1);

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final firstPage = _index == 0;
    return PopScope(
      canPop: firstPage,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              SplashBackground(firstPage: firstPage),
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: PageView(
                        controller: _pages,
                        onPageChanged: (i) => setState(() => _index = i),
                        children: [
                          // Page 1 also moves on with a tap anywhere.
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onTap: () => _goTo(1),
                            child: const _FitPage(children: _introContent),
                          ),
                          for (final feature in _features)
                            _FitPage(children: _featureContent(context, feature)),
                        ],
                      ),
                    ),
                    SplashDots(
                      count: _pageCount,
                      index: _index,
                      onTap: _goTo,
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: VhSizes.maxContentWidth,
                        ),
                        child: SplashNextButton(
                          label: _isLast ? 'Get Started' : 'Next',
                          arrowGap: _isLast ? 19 : 7.4,
                          loading: _leaving,
                          onTap: _next,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 62,
                      child: AnimatedPadding(
                        duration: const Duration(milliseconds: 300),
                        padding: EdgeInsets.only(top: firstPage ? 10 : 30),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.topCenter,
                          child: Text(
                            'CONNECT   •   CREATE   •   COMPETE   •   EARN',
                            style: firstPage
                                ? splashText(
                                    vh.white.withValues(alpha: 0.55),
                                    9,
                                  )
                                : splashText(
                                    vh.white.withValues(alpha: 0.85),
                                    8.5,
                                    weight: FontWeight.w600,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Row(
                    children: [
                      if (!firstPage) SplashBackButton(onTap: _back),
                      const Spacer(),
                      SplashSkipButton(onTap: _finish),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays a page out over the full height, using its Spacers for the free room,
/// and scales it down when the screen is too short to hold it.
class _FitPage extends StatelessWidget {
  const _FitPage({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: SizedBox(
            width: constraints.maxWidth.clamp(0.0, VhSizes.maxContentWidth),
            child: IntrinsicHeight(child: Column(children: children)),
          ),
        ),
      ),
    );
  }
}

// Spacer flex values are the Figma gaps in px.

const _introContent = <Widget>[
  Spacer(flex: 173),
  SplashLogoTile(),
  SizedBox(height: 24),
  _Wordmark(size: 40, height: 48 / 40),
  SizedBox(height: 12),
  _Tagline(size: 13),
  SizedBox(height: 30),
  _ModulesCard(),
  Spacer(flex: 58),
  _WaveBars(),
  Spacer(flex: 45),
];

List<Widget> _featureContent(BuildContext context, _Feature feature) {
  final vh = context.vh;
  return [
    const Spacer(flex: 9),
    const SplashLogoTile(size: 84, radius: 20, padding: 4),
    const SizedBox(height: 10),
    const _Wordmark(size: 26),
    const SizedBox(height: 3),
    const _Tagline(size: 11),
    const SizedBox(height: 19),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: SplashIllustration(feature.art),
    ),
    const SizedBox(height: 18),
    Text(
      feature.title,
      textAlign: TextAlign.center,
      style: splashText(
        vh.white,
        28,
        weight: FontWeight.w700,
        height: 33 / 28,
      ),
    ),
    const SizedBox(height: 12),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 27),
      child: ConstrainedBox(
        // Three lines, so every page keeps the pill at the same height.
        constraints: const BoxConstraints(minHeight: 50),
        child: Text(
          feature.body,
          textAlign: TextAlign.center,
          style: splashText(
            splashSoftText.withValues(alpha: 0.92),
            11.5,
            height: 16.6 / 11.5,
          ),
        ),
      ),
    ),
    const Spacer(flex: 34),
    _ModulePill(feature.module),
    const Spacer(flex: 43),
  ];
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.size, this.height = 1.2});
  final double size;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppConfig.appName,
      style: splashText(
        context.vh.white,
        size,
        weight: FontWeight.w700,
        height: height,
      ),
    );
  }
}

class _Tagline extends StatelessWidget {
  const _Tagline({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppConfig.appTagline,
      style: splashText(context.vh.brandGold, size),
    );
  }
}

/// Module name with a gold dot, e.g. "FEED & COMMUNITIES".
class _ModulePill extends StatelessWidget {
  const _ModulePill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
      decoration: BoxDecoration(
        color: vh.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFFC24B),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: splashText(vh.white, 9, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Page 1 card listing the app's modules.
class _ModulesCard extends StatelessWidget {
  const _ModulesCard();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Stack(
        children: [
          // Fill and border fade together, as in Figma.
          Positioned.fill(
            child: Opacity(
              opacity: 0.10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: vh.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF7FA6FF)),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.fromLTRB(10, 13, 10, 13),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Music · Video · Vocal Studio · Mixhive · Contests · Wallet',
                  textAlign: TextAlign.center,
                  style: splashText(
                    vh.white.withValues(alpha: 0.96),
                    8.4,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Discover, create, perform and earn — all in one app.',
                  textAlign: TextAlign.center,
                  style: splashText(
                    splashSoftText.withValues(alpha: 0.90),
                    9.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Page 1 waveform bars.
class _WaveBars extends StatelessWidget {
  const _WaveBars();

  static const _heights = <double>[14, 26, 40, 22, 54, 34, 60, 30, 44, 24, 16];
  static const _goldIndex = 5;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _heights.length; i++)
          Container(
            width: 4,
            height: _heights[i],
            margin: const EdgeInsets.symmetric(horizontal: 4.5),
            decoration: BoxDecoration(
              color: i == _goldIndex
                  ? vh.brandGold
                  : vh.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}