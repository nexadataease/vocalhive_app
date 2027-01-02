// GoRouter configuration for Vocalhive, Vocal Studio, Mixhive and General Settings.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vocalhive_app/core/catalog/catalog_screen.dart';
import 'package:vocalhive_app/core/router/routes.dart';
import 'package:vocalhive_app/core/theme/app_colors.dart';
import 'package:vocalhive_app/core/theme/app_typography.dart';
import 'package:vocalhive_app/core/widgets/vh_buttons.dart';
import 'package:vocalhive_app/features/vocalhive/presentation/shell/vocalhive_shell.dart';
import 'package:vocalhive_app/features/vocalhive/presentation/stories/add_story_screen.dart';
import 'package:vocalhive_app/features/vocalhive/presentation/stories/view_story_screen.dart';
import 'package:vocalhive_app/features/vocalhive/presentation/trending/trending_screen.dart';
import 'package:vocalhive_app/features/wallet/presentation/bills/bills_screens.dart';
import 'package:vocalhive_app/features/wallet/presentation/kyc/kyc_screen.dart';
import 'package:vocalhive_app/features/wallet/presentation/pin/pin_screen.dart';
import 'package:vocalhive_app/features/wallet/presentation/wallet_home/wallet_home_screen.dart';
import '../../features/vocalhive/presentation/shell/more_screen.dart';
import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login/login_screen.dart';
import '../../features/auth/presentation/sign_up/sign_up_screen.dart';
import '../../features/auth/presentation/splash/splash_screen.dart';
import '../../features/auth/presentation/welcome/welcome_screen.dart';
import '../../features/contests/presentation/screens/contest_screens.dart';
import '../../features/distribution/presentation/screens/distribution_screens.dart';
import '../../features/gifting/data/gift_seed.dart';
import '../../features/gifting/domain/gift.dart';
import '../../features/gifting/presentation/gallery/gift_more_screens.dart';
import '../../features/gifting/presentation/gallery/gift_screens.dart';
import '../../features/judges/presentation/screens/judge_screens.dart';
import '../../features/mixhive/presentation/academy/mixhive_academy_screen.dart';
import '../../features/mixhive/presentation/battles/mixhive_battles_screen.dart';
import '../../features/mixhive/presentation/extras/mixhive_extras_screens.dart';
import '../../features/mixhive/presentation/hire_dj/mixhive_hire_dj_screen.dart';
import '../../features/mixhive/presentation/home/mixhive_home_screens.dart';
import '../../features/music_video/presentation/screens/music_video_screens.dart';
import '../../features/music_video/presentation/screens/mv_history_screens.dart';
import '../../features/music_video/presentation/screens/mv_result_screens.dart';
import '../../features/settings/presentation/screens/settings_screens.dart';
import '../../features/studio/presentation/home/studio_home_screen.dart';
import '../../features/studio/presentation/screens/studio_creative_screens.dart';
import '../../features/studio/presentation/screens/studio_tools_screens.dart';
import '../../features/vocalhive/presentation/create_post/create_post_screen.dart';
import '../../features/vocalhive/presentation/discover/discover_screen.dart';
import '../../features/vocalhive/presentation/extra/extra_screens.dart';
import '../../features/vocalhive/presentation/home/community_home.dart';
import '../../features/vocalhive/presentation/live/live_screens.dart';
import '../../features/vocalhive/presentation/messages/messages_screens.dart';
import '../../features/vocalhive/presentation/notifications/notifications_screen.dart';
import '../../features/vocalhive/presentation/profile/profile_screen.dart';
import '../../features/vocalhive/presentation/reels/reels_screen.dart';
import '../../features/vocalhive/presentation/shell/more_screen.dart'  hide MasteringScreen, StudioSettingsScreen, PublishScreen, StudioWalletScreen, StudioLibraryScreen, VoiceStudioScreen, ReferenceAudioScreen;


final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      // final auth = ref.read(authStateProvider);
      // final loc = state.matchedLocation;
      // final isAuthRoute = loc == Routes.splash || loc == Routes.welcome || loc == Routes.login || loc == Routes.signUp;
      // if (auth is AuthUnknown) {
      //   return loc == Routes.splash ? null : Routes.splash;
      // }
      // if (auth is AuthUnauthenticated) {
      //   return isAuthRoute && loc != Routes.splash ? null : Routes.welcome;
      // }
      // // Authenticated: keep away from auth screens.
      // if (isAuthRoute) return Routes.home;
      // return null;
    },
    errorBuilder: (context, state) => _ErrorRoute(location: state.uri.toString()),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: Routes.signUp, builder: (_, _) => const SignUpScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),

      // ------------------------------------------------------------------ Vocalhive shell
           StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => VocalhiveShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.home,
              builder: (_, _) => const DiscoverScreen(),
              routes: [
                GoRoute(path: 'create-post', builder: (_, _) => const CreatePostScreen()),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.discover, builder: (_, _) => const CommunityHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.contests, builder: (_, _) => const ContestHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.more, builder: (_, _) => const MoreScreen()),
          ]),
        ],
      ),

      // ------------------------------------------------------------------ Vocalhive pushed
      GoRoute(path: Routes.createPost, builder: (_, _) => const CreatePostScreen()),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(path: Routes.addStory, builder: (_, _) => const AddStoryScreen()),
      GoRoute(path: Routes.story, builder: (_, _) => const ViewStoryScreen()),
      GoRoute(path: Routes.reels, builder: (_, _) => const ReelsScreen()),
      GoRoute(path: Routes.trending, builder: (_, _) => const TrendingScreen()),
      GoRoute(path: Routes.live, builder: (_, _) => const LiveScreen()),
      GoRoute(path: Routes.liveViewer, builder: (_, s) => LiveViewerScreen(id: s.pathParameters['id'] ?? '1')),
      GoRoute(path: Routes.messages, builder: (_, _) => const MessagesScreen()),
      GoRoute(path: Routes.chat, builder: (_, s) => ConversationScreen(id: s.pathParameters['id'] ?? '1')),
      GoRoute(path: Routes.following, builder: (_, _) => const FollowingScreen()),
      GoRoute(path: Routes.music, builder: (_, _) => const MusicScreen()),
      GoRoute(path: Routes.media, builder: (_, _) => const MediaScreen()),
      GoRoute(path: Routes.analytics, builder: (_, _) => const AnalyticsScreen()),
      GoRoute(path: Routes.group, builder: (_, s) => GroupScreen(id: s.pathParameters['id'] ?? 'g1')),
      GoRoute(path: Routes.socialScreen, builder: (_, s) => FigmaCatalogScreen(module: 'vocalhive', code: s.pathParameters['code'] ?? '')),

      // ------------------------------------------------------------------ Wallet, gifting, contests, judges, video
      GoRoute(path: Routes.wallet, builder: (_, _) => const WalletHomeScreen()),
      GoRoute(path: Routes.walletHistory, builder: (_, _) => const TransactionHistoryScreen()),
      GoRoute(path: Routes.walletHistoryDetails, builder: (_, _) => const TransactionDetailsScreen()),
      GoRoute(path: Routes.coinWallet, builder: (_, _) => const CoinWalletScreen()),
      GoRoute(path: Routes.buyCoins, builder: (_, _) => const BuyCoinsScreen()),
      GoRoute(path: Routes.coinCategories, builder: (_, _) => const CoinCategoriesScreen()),
      GoRoute(path: Routes.convertCoins, builder: (_, _) => const ConvertCoinsScreen()),
      GoRoute(path: Routes.confirmConvertCoins, builder: (_, _) => const ConfirmConvertScreen()),
      GoRoute(path: Routes.convertSuccess, builder: (_, _) => const ConvertSuccessScreen()),
      GoRoute(path: Routes.sendCoins, builder: (_, _) => const SendCoinsScreen()),
      GoRoute(path: Routes.confirmSendCoins, builder: (_, _) => const ConfirmSendScreen()),
      GoRoute(path: Routes.sendSuccess, builder: (_, _) => const ConfirmSendSuccessScreen()),
      GoRoute(path: Routes.sendMoney, builder: (_, _) => const SendMoneyScreen()),
      GoRoute(path: Routes.confirmSendMoney, builder: (_, _) => const ConfirmSendMoneyScreen()),
      GoRoute(path: Routes.sendMoneySuccess, builder: (_, _) => const SendMoneySuccessScreen()),
      GoRoute(path: Routes.sendMoneyFailed, builder: (_, _) => const SendMoneyFailedScreen()),
      GoRoute(path: Routes.currencyConverter, builder: (_, _) => const CurrencyConverterScreen()),
      GoRoute(path: Routes.currencyConvertPreview, builder: (_, _) => const CurrencyConvertPreviewScreen()),
      GoRoute(path: Routes.currencyConvertSuccess, builder: (_, _) => const CurrencyConvertSuccessScreen()),
      GoRoute(path: Routes.multiCurrencyWallet, builder: (_, _) => const MultiCurrencyWalletScreen()),
      GoRoute(path: Routes.addCurrency, builder: (_, _) => const AddCurrencyScreen()),
      GoRoute(path: Routes.ngnWallet, builder: (_, _) => const NgnWalletDetailsScreen()),
      GoRoute(path: Routes.addMoney, builder: (_, _) => const AddMoneyScreen()),
      GoRoute(path: Routes.addMoneyConfirm, builder: (_, _) => const AddMoneyConfirmationScreen()),
      GoRoute(path: Routes.addMoneySuccess, builder: (_, _) => const AddMoneySuccessScreen()),
      GoRoute(path: Routes.withdrawMoney, builder: (_, _) => const WithdrawMoneyScreen()),
      GoRoute(path: Routes.withdrawConfirm, builder: (_, _) => const WithdrawConfirmationScreen()),
      GoRoute(path: Routes.withdrawProcessing, builder: (_, _) => const WithdrawProcessingScreen()),
      GoRoute(path: Routes.withdrawSuccess, builder: (_, _) => const WithdrawSuccessScreen()),
      GoRoute(path: Routes.withdrawFailed, builder: (_, _) => const WithdrawFailedScreen()),
      GoRoute(path: Routes.kyc, builder: (_, _) => const KycScreen()),
      GoRoute(path: Routes.pin, builder: (_, _) => const PinScreen()),
      GoRoute(path: Routes.bills, builder: (_, _) => const BillsScreen()),
      GoRoute(path: Routes.billService, builder: (_, s) => ServicePurchaseFlow(serviceId: s.pathParameters['service'] ?? 'airtime')),
      GoRoute(path: Routes.walletScreen, builder: (_, s) => FigmaCatalogScreen(module: 'wallet', code: s.pathParameters['code'] ?? '')),

      GoRoute(path: Routes.gifting, builder: (_, _) => const GiftGalleryScreen()),
      GoRoute(path: Routes.sendGift, builder: (_, s) => SendGiftScreen(giftId: s.pathParameters['id'] ?? 'g1', recipient: s.uri.queryParameters['to'])),
      GoRoute(path: Routes.giftHistory, builder: (_, _) => const GiftHistoryScreen()),
      GoRoute(path: Routes.giftLeaderboard, builder: (_, _) => const GiftLeaderboardScreen()),
      GoRoute(path: Routes.giftStatistics, builder: (_, _) => const GiftStatisticsScreen()),
      GoRoute(path: Routes.giftEvent, builder: (_, _) => const EventGiftScreen()),
      GoRoute(path: Routes.creatorGifts, builder: (_, s) => CreatorGiftScreen(name: s.uri.queryParameters['name'])),
      GoRoute(
        path: Routes.receivedGift,
        builder: (_, s) {
          final query = s.uri.queryParameters;
          return ConversationScreen(
            id: 'gift',
            received: ReceivedGift(
              gift: GiftSeed.byId(query['gift'] ?? 'g1'),
              from: GiftSeed.person(query['from'] ?? 'Joshua Carter'),
              quantity: int.tryParse(query['count'] ?? '') ?? 1,
              note: query['note'] ?? '',
            ),
          );
        },
      ),
      GoRoute(path: Routes.giftScreen, builder: (_, s) => FigmaCatalogScreen(module: 'gifts', code: s.pathParameters['code'] ?? '')),

      GoRoute(path: Routes.contestJourney, builder: (_, _) => const ContestJourneyScreen()),
      GoRoute(path: Routes.contestStage, builder: (_, s) => ContestStageScreen(stage: int.tryParse(s.pathParameters['stage'] ?? '1') ?? 1)),
      GoRoute(path: Routes.contestRegister, builder: (_, _) => const ContestRegisterScreen()),
      GoRoute(path: Routes.contestDashboard, builder: (_, _) => const ContestantDashboardScreen()),
      GoRoute(path: Routes.contestArena, builder: (_, _) => const ContestArenaScreen()),
      GoRoute(path: Routes.contestVoting, builder: (_, _) => const ContestVotingScreen()),
      GoRoute(path: Routes.contestLeaderboard, builder: (_, _) => const ContestLeaderboardScreen()),
      GoRoute(path: Routes.contestResults, builder: (_, _) => const ContestResultsScreen()),
      GoRoute(path: Routes.contestRules, builder: (_, _) => const ContestRulesScreen()),
      GoRoute(path: Routes.contestSupport, builder: (_, _) => const ContestSupportScreen()),
      GoRoute(path: Routes.contestJudges, builder: (_, _) => const ContestJudgesScreen()),
      GoRoute(path: Routes.contestViewer, builder: (_, _) => const ContestViewerScreen()),
      GoRoute(path: Routes.contestAdmin, builder: (_, _) => const ContestAdminScreen()),
      GoRoute(path: Routes.contestScreen, builder: (_, s) => FigmaCatalogScreen(module: 'contests', code: s.pathParameters['code'] ?? '')),

      GoRoute(path: Routes.judges, builder: (_, _) => const JudgesPortalScreen()),
      GoRoute(path: Routes.judgeApply, builder: (_, _) => const JudgeDashboardScreen()),
      GoRoute(path: Routes.judgeAssignments, builder: (_, _) => const JudgeDashboardScreen()),
      GoRoute(path: Routes.judgeScorecard, builder: (_, s) => JudgeScorecardScreen(id: s.pathParameters['id'] ?? 'as1')),
      GoRoute(path: Routes.judgeHistory, builder: (_, _) => const JudgeHistoryScreen()),
      GoRoute(path: Routes.judgeAdmin, builder: (_, _) => const JudgeAdminScreen()),
      GoRoute(path: Routes.judgeSupport, builder: (_, _) => const JudgeSupportScreen()),
      GoRoute(path: Routes.judgeScreen, builder: (_, s) => FigmaCatalogScreen(module: 'judges', code: s.pathParameters['code'] ?? '')),

      GoRoute(path: Routes.musicVideo, builder: (_, _) => const MusicVideoScreen()),
      GoRoute(path: Routes.musicVideoCreate, builder: (_, _) => const CreateMusicVideoScreen()),
      GoRoute(path: Routes.musicVideoMusic, builder: (_, _) => const SelectMusicScreen()),
      GoRoute(path: Routes.musicVideoUpload, builder: (_, s) => UploadAudioScreen(startWithUrl: s.uri.queryParameters['mode'] == 'url')),
      GoRoute(path: Routes.musicVideoReferences, builder: (_, _) => const VisualReferencesScreen()),
      GoRoute(path: Routes.musicVideoSettings, builder: (_, _) => const GenerationSettingsScreen()),
      GoRoute(path: Routes.musicVideoLyrics, builder: (_, _) => const LyricsVideoScreen()),
      GoRoute(path: Routes.musicVideoCost, builder: (_, _) => const VideoCostScreen()),
      GoRoute(path: Routes.musicVideoHistory, builder: (_, s) => MusicVideoHistoryScreen(previewEmpty: s.uri.queryParameters['empty'] == '1')),
      GoRoute(path: Routes.musicVideoStates, builder: (_, _) => const MusicVideoStatesScreen()),
      GoRoute(path: Routes.musicVideoLibrary, builder: (_, s) => MusicVideoLibraryScreen(previewEmpty: s.uri.queryParameters['empty'] == '1')),
      // One video: its progress or result, playback, details, save and share.
      for (final page in const ['job', 'play', 'details', 'save', 'share'])
        GoRoute(path: '/music-video/$page/:id', builder: (_, s) => MusicVideoPage(id: s.pathParameters['id'] ?? '', page: page)),
      GoRoute(path: Routes.musicVideoScreen, builder: (_, s) => FigmaCatalogScreen(module: 'music_video', code: s.pathParameters['code'] ?? '')),

      // ------------------------------------------------------------------ Vocal Studio
      GoRoute(path: Routes.studio, builder: (_, _) => const StudioHomeScreen()),
      GoRoute(path: Routes.studioSongwriting, builder: (_, _) => const SongwritingScreen()),
      GoRoute(path: Routes.studioLyrics, builder: (_, _) => const LyricsScreen()),
      GoRoute(path: Routes.studioGeneration, builder: (_, _) => const MusicGenerationScreen()),
      GoRoute(path: Routes.studioBeat, builder: (_, _) => const BeatScreen()),
      GoRoute(path: Routes.studioVoice, builder: (_, _) => const VoiceStudioScreen()),
      GoRoute(path: Routes.studioReference, builder: (_, _) => const ReferenceAudioScreen()),
      GoRoute(path: Routes.studioMastering, builder: (_, _) => const MasteringScreen()),
      GoRoute(path: Routes.studioLibrary, builder: (_, _) => const StudioLibraryScreen()),
      GoRoute(path: Routes.studioWallet, builder: (_, _) => const StudioWalletScreen()),
      GoRoute(path: Routes.studioPublish, builder: (_, _) => const PublishScreen()),
      GoRoute(path: Routes.studioSettings, builder: (_, _) => const StudioSettingsScreen()),
      GoRoute(path: Routes.studioScreen, builder: (_, s) => FigmaCatalogScreen(module: 'studio', code: s.pathParameters['code'] ?? '')),

      // ------------------------------------------------------------------ Distribution
      GoRoute(path: Routes.distribution, builder: (_, _) => const DistributionHomeScreen()),
      GoRoute(path: Routes.distributionWizard, builder: (_, _) => const ReleaseWizardScreen()),
      GoRoute(path: Routes.distributionReleases, builder: (_, _) => const ReleasesScreen()),
      GoRoute(path: Routes.distributionScreen, builder: (_, s) => FigmaCatalogScreen(module: 'distribution', code: s.pathParameters['code'] ?? '')),

      // ------------------------------------------------------------------ Mixhive shell
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => VocalhiveShell(navigationShell: shell, isMixhive: true),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.mixhiveHome, builder: (_, _) => const MixhiveHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.mixhiveDiscover, builder: (_, _) => const MixhiveDiscoverScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.mixhiveContests, builder: (_, _) => const MixhiveBattlesScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.mixhiveMore, builder: (_, _) => const MixhiveMoreScreen()),
          ]),
        ],
      ),

      // ------------------------------------------------------------------ Mixhive pushed
      GoRoute(path: Routes.mixhiveSearch, builder: (_, _) => const MixhiveSearchScreen()),
      GoRoute(path: Routes.mixhiveNotifications, builder: (_, _) => const MixhiveNotificationsScreen()),
      GoRoute(path: Routes.mixhiveSettings, builder: (_, _) => const MixhiveProfileSettingsScreen()),
      GoRoute(path: Routes.mixhiveDjOnboarding, builder: (_, _) => const MixhiveDjScreen(onboarding: true)),
      GoRoute(path: Routes.mixhiveDjDashboard, builder: (_, _) => const MixhiveDjScreen(onboarding: false)),
      GoRoute(path: Routes.mixhiveHireDj, builder: (_, _) => const MixhiveHireDjScreen()),
      GoRoute(path: Routes.mixhiveBookings, builder: (_, _) => const MixhiveBookingsScreen()),
      GoRoute(path: Routes.mixhiveEvents, builder: (_, _) => const _MixhiveEventsScreen()),
      GoRoute(path: Routes.mixhiveLiveShows, builder: (_, _) => const _MixhiveLiveShowsScreen()),
      GoRoute(path: Routes.mixhiveBattles, builder: (_, _) => const MixhiveBattlesScreen()),
      GoRoute(path: Routes.mixhiveWallet, builder: (_, _) => const MixhiveWalletScreen()),
      GoRoute(path: Routes.mixhiveAcademy, builder: (_, _) => const MixhiveAcademyScreen()),
      GoRoute(path: Routes.mixhiveMarketplace, builder: (_, _) => const MixhiveMarketplaceScreen()),
      GoRoute(path: Routes.mixhiveLibrary, builder: (_, _) => const _MixhiveLibraryScreen()),
      GoRoute(path: Routes.mixhiveBusiness, builder: (_, _) => const _MixhiveBusinessScreen()),
      GoRoute(path: Routes.mixhiveSupport, builder: (_, _) => const _MixhiveSupportScreen()),
      GoRoute(path: Routes.mixhiveAdmin, builder: (_, _) => const MixhiveAdminScreen()),
      GoRoute(path: Routes.mixhiveScreen, builder: (_, s) => FigmaCatalogScreen(module: 'mixhive', code: s.pathParameters['code'] ?? '')),

      // ------------------------------------------------------------------ Settings
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsHomeScreen()),
      GoRoute(path: Routes.settingsAppearance, builder: (_, _) => const AppearanceScreen()),
      GoRoute(path: Routes.settingsAccount, builder: (_, _) => const AccountScreen()),
      GoRoute(path: Routes.settingsSecurity, builder: (_, _) => const SecurityScreen()),
      GoRoute(path: Routes.settingsPrivacy, builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: Routes.settingsHelp, builder: (_, _) => const HelpScreen()),
      GoRoute(path: Routes.settingsLegal, builder: (_, _) => const LegalScreen()),
      GoRoute(path: Routes.settingsScreen, builder: (_, s) => settingsScreenFor(s.pathParameters['code'] ?? '', extra: s.extra)),    ],
  );
  return router;
});

// Mixhive hub screens defined here to keep the router file compact.
class _MixhiveEventsScreen extends StatelessWidget {
  const _MixhiveEventsScreen();

  @override
  Widget build(BuildContext context) {
    return const MixhiveHubScreen(
      title: 'Stage & Events',
      subtitle: 'Plan events, rehearsals and stage setups',
      code: 'S41-S44',
      items: [
        ('S41 · Virtual Stage Control Room', 'Stage, sound and lighting plan', Icons.tune, '/mixhive/screen/S41'),
        ('S42 · Technical Rehearsal', 'Book and run a rehearsal slot', Icons.mic_external_on_outlined, '/mixhive/screen/S42'),
        ('S43 · Venue Streaming Receiver', 'Connect the venue stream', Icons.cast_connected_outlined, '/mixhive/screen/S43'),
        ('S44 · Physical Event Management', 'Manage the on-site event', Icons.event_outlined, '/mixhive/screen/S44'),
        ('Hire a DJ', 'Book a DJ for your event', Icons.event_available, Routes.mixhiveHireDj),
      ],
    );
  }
}

class _MixhiveLiveShowsScreen extends StatelessWidget {
  const _MixhiveLiveShowsScreen();

  @override
  Widget build(BuildContext context) {
    return const MixhiveHubScreen(
      title: 'Live Shows',
      subtitle: 'Go live, schedule a show and view past shows',
      code: 'S45-S49',
      items: [
        ('S45 · Live DJ Shows', 'Go live, schedule and view shows', Icons.sensors, '/mixhive/screen/S45'),
        ('S46 · Start a Live Show', 'Start a show from your device (demo preview)', Icons.podcasts, '/mixhive/screen/S46'),
        ('S47 · Live DJ Show', 'Viewers, chat and gifts', Icons.groups_outlined, '/mixhive/screen/S47'),
        ('S48 · Song Requests & Dedications', 'Requests and dedications during the show', Icons.queue_music_outlined, '/mixhive/screen/S48'),
        ('S49 · Live Show Complete', 'Show summary, recording and analytics', Icons.insights_outlined, '/mixhive/screen/S49'),
      ],
    );
  }
}

class _MixhiveLibraryScreen extends StatelessWidget {
  const _MixhiveLibraryScreen();

  @override
  Widget build(BuildContext context) {
    return const MixhiveHubScreen(
      title: 'Mix Library',
      subtitle: 'Your mixes, favourites and player',
      code: 'S82-S84',
      items: [
        ('S82 · Mix Library', 'All your mixes and recorded sets', Icons.library_music_outlined, '/mixhive/screen/S82'),
        ('S83 · Mix Player', 'Play a mix with waveform and queue', Icons.play_circle_outline, '/mixhive/screen/S83'),
        ('S84 · Favourites', 'Mixes you saved', Icons.favorite_border, '/mixhive/screen/S84'),
      ],
    );
  }
}

class _MixhiveBusinessScreen extends StatelessWidget {
  const _MixhiveBusinessScreen();

  @override
  Widget build(BuildContext context) {
    return const MixhiveHubScreen(
      title: 'Mixhive for Business',
      subtitle: 'Corporate events, teams and agency tools',
      code: 'S85-S88',
      items: [
        ('S85 · Business Overview', 'Why teams book with Mixhive', Icons.business_center_outlined, '/mixhive/screen/S85'),
        ('S86 · Corporate Events', 'Plan a company event', Icons.apartment_outlined, '/mixhive/screen/S86'),
        ('S87 · Team Accounts', 'Invite your events team', Icons.group_add_outlined, '/mixhive/screen/S87'),
        ('S88 · Agency Partnerships', 'Partner with Mixhive', Icons.handshake_outlined, '/mixhive/screen/S88'),
      ],
    );
  }
}

class _MixhiveSupportScreen extends StatelessWidget {
  const _MixhiveSupportScreen();

  @override
  Widget build(BuildContext context) {
    return const MixhiveHubScreen(
      title: 'Support & Reviews',
      subtitle: 'Rescue, disputes, reviews and help',
      code: 'S89-S94',
      items: [
        ('S89 · Help Centre', 'Common questions', Icons.help_outline, '/mixhive/screen/S89'),
        ('S90 · DJ Rescue', 'Find a replacement DJ at short notice', Icons.emergency_outlined, '/mixhive/screen/S90'),
        ('S91 · Dispute a Booking', 'Open a booking dispute', Icons.gavel_outlined, '/mixhive/screen/S91'),
        ('S92 · Leave a Review', 'Rate your DJ', Icons.reviews_outlined, '/mixhive/screen/S92'),
        ('S93 · Safety', 'Event and payment safety', Icons.health_and_safety_outlined, '/mixhive/screen/S93'),
        ('S94 · Contact Us', 'Send a support message', Icons.support_agent, '/mixhive/screen/S94'),
      ],
    );
  }
}

class _ErrorRoute extends StatelessWidget {
  const _ErrorRoute({required this.location});
  final String location;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.explore_off_outlined, size: 56, color: vh.brandBlue),
              const SizedBox(height: 12),
              Text('Page not found', style: VhTypography.h1(vh.textPrimary)),
              const SizedBox(height: 6),
              Text('No route for $location', textAlign: TextAlign.center, style: VhTypography.body(vh.textSecondary)),
              const SizedBox(height: 18),
              VhPrimaryButton(
                label: 'Go home',
                fullWidth: false,
                onPressed: () => context.go(Routes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
