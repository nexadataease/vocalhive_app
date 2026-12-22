import 'package:go_router/go_router.dart';

import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/signup_page.dart';
import '../features/community/presentation/pages/add_story_page.dart';
import '../features/community/presentation/pages/community_home_page.dart';
import '../features/community/presentation/pages/create_post_page.dart';
import '../features/community/presentation/pages/following_page.dart';
import '../features/community/presentation/pages/messages_page.dart';
import '../features/community/presentation/pages/music_page.dart';
import '../features/community/presentation/pages/view_story_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import '../features/wallet/presentation/pages/buy_coins_page.dart';
import '../features/wallet/presentation/pages/cash_wallet_page.dart';
import '../features/wallet/presentation/pages/coin_categories_page.dart';
import '../features/wallet/presentation/pages/vocalhive_coins_page.dart';
import '../features/wallet/presentation/pages/wallet_dashboard_page.dart';
import '../features/welcome/presentation/pages/welcome_page.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String auth = '/login';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String addStory = '/story/add';
  static const String viewStory = '/story/view';
  static const String createPost = '/create-post';
  static const String following = '/following';
  static const String music = '/music';
  static const String messages = '/messages';
  static const String wallet = '/wallet';
  static const String cashWallet = '/wallet/cash';
  static const String coins = '/wallet/coins';
  static const String buyCoins = '/wallet/buy-coins';
  static const String coinCategories = '/wallet/coin-categories';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, _) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (_, _) => const OnboardingPage(),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (_, _) => const WelcomePage(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (_, _) => const SignUpPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, _) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (_, _) => const CommunityHomePage(),
    ),
    GoRoute(
      path: AppRoutes.addStory,
      builder: (_, _) => const AddStoryPage(),
    ),
    GoRoute(
      path: AppRoutes.viewStory,
      builder: (_, _) => const ViewStoryPage(),
    ),
    GoRoute(
      path: AppRoutes.createPost,
      builder: (_, _) => const CreatePostPage(),
    ),
    GoRoute(
      path: AppRoutes.following,
      builder: (_, _) => const FollowingPage(),
    ),
    GoRoute(
      path: AppRoutes.music,
      builder: (_, _) => const MusicPage(),
    ),
    GoRoute(
      path: AppRoutes.messages,
      builder: (_, _) => const MessagesPage(),
    ),
    GoRoute(
      path: AppRoutes.wallet,
      builder: (_, _) => const WalletDashboardPage(),
    ),
    GoRoute(
      path: AppRoutes.cashWallet,
      builder: (_, _) => const CashWalletPage(),
    ),
    GoRoute(
      path: AppRoutes.coins,
      builder: (_, _) => const VocalhiveCoinsPage(),
    ),
    GoRoute(
      path: AppRoutes.buyCoins,
      builder: (_, _) => const BuyCoinsPage(),
    ),
    GoRoute(
      path: AppRoutes.coinCategories,
      builder: (_, _) => const CoinCategoriesPage(),
    ),
  ],
);
