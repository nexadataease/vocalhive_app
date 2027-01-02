// Route path constants for all Vocalhive experiences.
class Routes {
  const Routes._();

  // Auth
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signUp = '/signup';
  static const login = '/login';

  // Vocalhive shell branches. Home shows DiscoverScreen, Discover shows the Community feed.
  static const home = '/home';
  static const discover = '/discover';
  static const contests = '/contests';
  static const more = '/more';

  // Vocalhive social
  static const search = '/search';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const createPost = '/create-post';
  static const addStory = '/add-story';
  static const story = '/story';
  static const reels = '/reels';
  static const trending = '/trending';
  static const live = '/live';
  static const liveViewer = '/live/:id';
  static const messages = '/messages';
  static const chat = '/messages/:id';
  static const following = '/following';
  static const music = '/music';
  static const media = '/media';
  static const analytics = '/analytics';
  static const group = '/groups/:id';
  static const socialScreen = '/vocalhive/screen/:code';

  // Wallet, KYC, PIN, bills & VTU
  static const wallet = '/wallet';
  static const kyc = '/wallet/kyc';
  static const pin = '/wallet/pin';
  static const bills = '/wallet/bills';
  static const billService = '/wallet/bills/:service';
  static const walletHistory = '/wallet/history';
  static const walletHistoryDetails = '/wallet/history/details';
  static const coinWallet = '/wallet/coins';
  static const buyCoins = '/wallet/coins/buy';
  static const coinCategories = '/wallet/coins/categories';
  static const convertCoins = '/wallet/coins/convert';
  static const confirmConvertCoins = '/wallet/coins/convert/confirm';
  static const convertSuccess = '/wallet/coins/convert/success';
  static const sendCoins = '/wallet/coins/send';
  static const confirmSendCoins = '/wallet/coins/send/confirm';
  static const sendSuccess = '/wallet/coins/send/success';
  static const sendMoney = '/wallet/send';
  static const confirmSendMoney = '/wallet/send/confirm';
  static const sendMoneySuccess = '/wallet/send/success';
  static const sendMoneyFailed = '/wallet/send/failed';
  static const currencyConverter = '/wallet/converter';
  static const currencyConvertPreview = '/wallet/converter/preview';
  static const currencyConvertSuccess = '/wallet/converter/success';
  static const multiCurrencyWallet = '/wallet/currencies';
  static const addCurrency = '/wallet/currencies/add';
  static const ngnWallet = '/wallet/currencies/ngn';
  static const addMoney = '/wallet/add-money';
  static const addMoneyConfirm = '/wallet/add-money/confirm';
  static const addMoneySuccess = '/wallet/add-money/success';
  static const withdrawMoney = '/wallet/withdraw';
  static const withdrawConfirm = '/wallet/withdraw/confirm';
  static const withdrawProcessing = '/wallet/withdraw/processing';
  static const withdrawSuccess = '/wallet/withdraw/success';
  static const withdrawFailed = '/wallet/withdraw/failed';
  static const walletScreen = '/wallet/screen/:code';

  // Gifting
  static const gifting = '/gifts';
  static const sendGift = '/gifts/send/:id';
  static const giftHistory = '/gifts/history';
  static const giftLeaderboard = '/gifts/leaderboard';
  static const giftStatistics = '/gifts/statistics';
  static const giftEvent = '/gifts/event';
  static const receivedGift = '/gifts/received';
  static const creatorGifts = '/gifts/creator';
  static const giftScreen = '/gifts/screen/:code';

  // Contests (VR Contest C01-C81)
  static const contestHome = '/contests';
  static const contestJourney = '/contests/journey';
  static const contestStage = '/contests/stage/:stage';
  static const contestRegister = '/contests/register';
  static const contestDashboard = '/contests/dashboard';
  static const contestArena = '/contests/arena';
  static const contestVoting = '/contests/voting';
  static const contestLeaderboard = '/contests/leaderboard';
  static const contestResults = '/contests/results';
  static const contestRules = '/contests/rules';
  static const contestSupport = '/contests/support';
  static const contestJudges = '/contests/judges';
  static const contestViewer = '/contests/viewer';
  static const contestAdmin = '/contests/admin';
  static const contestScreen = '/contests/screen/:code';

  // Judges (J01-J99)
  static const judges = '/judges';
  static const judgeApply = '/judges/apply';
  static const judgeAssignments = '/judges/assignments';
  static const judgeScorecard = '/judges/scorecard/:id';
  static const judgeHistory = '/judges/history';
  static const judgeAdmin = '/judges/admin';
  static const judgeSupport = '/judges/support';
  static const judgeScreen = '/judges/screen/:code';

  // Music Video Generator (M01-M24)
  static const musicVideo = '/music-video';
  static const musicVideoCreate = '/music-video/create';
  static const musicVideoLibrary = '/music-video/library';
  static const musicVideoHistory = '/music-video/history';
  static const musicVideoStates = '/music-video/states';
  static const musicVideoMusic = '/music-video/music';
  static const musicVideoUpload = '/music-video/upload';
  static const musicVideoReferences = '/music-video/references';
  static const musicVideoSettings = '/music-video/settings';
  static const musicVideoLyrics = '/music-video/lyrics';
  static const musicVideoCost = '/music-video/cost';
  static const musicVideoScreen = '/music-video/screen/:code';

  // Vocal Studio (S01-S56)
  static const studio = '/studio';
  static const studioSongwriting = '/studio/songwriting';
  static const studioLyrics = '/studio/lyrics';
  static const studioGeneration = '/studio/generation';
  static const studioVoice = '/studio/voice';
  static const studioReference = '/studio/reference';
  static const studioMastering = '/studio/mastering';
  static const studioLibrary = '/studio/library';
  static const studioWallet = '/studio/wallet';
  static const studioPublish = '/studio/publish';
  static const studioSettings = '/studio/settings';
  static const studioBeat = '/studio/beat';
  static const studioScreen = '/studio/screen/:code';

  // Music Distribution (D01-D31)
  static const distribution = '/distribution';
  static const distributionWizard = '/distribution/wizard';
  static const distributionReleases = '/distribution/releases';
  static const distributionScreen = '/distribution/screen/:code';

  // Mixhive (S01-S102)
  static const mixhiveHome = '/mixhive';
  static const mixhiveDiscover = '/mixhive/discover';
  static const mixhiveContests = '/mixhive/contests';
  static const mixhiveMore = '/mixhive/more';
  static const mixhiveSearch = '/mixhive/search';
  static const mixhiveNotifications = '/mixhive/notifications';
  static const mixhiveSettings = '/mixhive/settings';
  static const mixhiveDjOnboarding = '/mixhive/dj-onboarding';
  static const mixhiveDjDashboard = '/mixhive/dj-dashboard';
  static const mixhiveHireDj = '/mixhive/hire-dj';
  static const mixhiveBookings = '/mixhive/bookings';
  static const mixhiveEvents = '/mixhive/events';
  static const mixhiveLiveShows = '/mixhive/live-shows';
  static const mixhiveBattles = '/mixhive/battles';
  static const mixhiveWallet = '/mixhive/wallet';
  static const mixhiveAcademy = '/mixhive/academy';
  static const mixhiveMarketplace = '/mixhive/marketplace';
  static const mixhiveLibrary = '/mixhive/library';
  static const mixhiveBusiness = '/mixhive/business';
  static const mixhiveSupport = '/mixhive/support';
  static const mixhiveAdmin = '/mixhive/admin';
  static const mixhiveScreen = '/mixhive/screen/:code';

  // General Settings (GS01-GS60)
  static const settings = '/settings';
  static const settingsAppearance = '/settings/appearance';
  static const settingsAccount = '/settings/account';
  static const settingsSecurity = '/settings/security';
  static const settingsHelp = '/settings/help';
  static const settingsLegal = '/settings/legal';
  static const settingsPrivacy = '/settings/privacy';
  static const settingsScreen = '/settings/screen/:code';

  /// Builds a catalog path for a module and frame code.
  static String catalogPath(String module, String code) {
    switch (module) {
      case 'contests':
        return '/contests/screen/$code';
      case 'judges':
        return '/judges/screen/$code';
      case 'music_video':
        return '/music-video/screen/$code';
      case 'wallet':
        return '/wallet/screen/$code';
      case 'gifts':
        return '/gifts/screen/$code';
      case 'studio':
        return '/studio/screen/$code';
      case 'distribution':
        return '/distribution/screen/$code';
      case 'mixhive':
        return '/mixhive/screen/$code';
      case 'settings':
        return '/settings/screen/$code';
      default:
        return '/vocalhive/screen/$code';
    }
  }
}
