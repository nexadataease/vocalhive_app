import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/core/catalog/catalog_screen.dart';
import 'package:vocalhive_app/core/data/figma_frames.dart';
import 'package:vocalhive_app/core/router/routes.dart';

void main() {
  test('all route constants are unique', () {
    const paths = <String>[
      Routes.splash, Routes.welcome, Routes.signUp, Routes.login,
      Routes.home, Routes.discover, Routes.contests, Routes.more,
      Routes.search, Routes.notifications, Routes.profile, Routes.createPost,
      Routes.addStory, Routes.story, Routes.reels, Routes.live, Routes.liveViewer,
      Routes.messages, Routes.chat, Routes.following, Routes.music, Routes.media,
      Routes.analytics, Routes.group, Routes.socialScreen,
      Routes.wallet, Routes.kyc, Routes.pin, Routes.bills, Routes.billService, Routes.walletHistory,
      Routes.multiCurrencyWallet, Routes.addCurrency, Routes.ngnWallet, Routes.addMoney, Routes.withdrawMoney, Routes.addMoneyConfirm, Routes.addMoneySuccess,
    Routes.withdrawConfirm, Routes.withdrawProcessing, Routes.withdrawSuccess,
    Routes.withdrawFailed,
      Routes.gifting, Routes.sendGift, Routes.giftHistory, Routes.giftLeaderboard,
      Routes.contestJourney, Routes.contestStage, Routes.contestRegister, Routes.contestDashboard,
      Routes.contestArena, Routes.contestVoting, Routes.contestLeaderboard, Routes.contestResults,
      Routes.contestRules, Routes.contestSupport, Routes.contestJudges, Routes.contestViewer, Routes.contestAdmin,
      Routes.judges, Routes.judgeApply, Routes.judgeAssignments, Routes.judgeScorecard, Routes.judgeHistory,
      Routes.judgeAdmin, Routes.judgeSupport,
      Routes.musicVideo, Routes.musicVideoCreate, Routes.musicVideoLibrary,
      Routes.studio, Routes.studioSongwriting, Routes.studioLyrics, Routes.studioGeneration, Routes.studioBeat,
      Routes.studioVoice, Routes.studioReference, Routes.studioMastering, Routes.studioLibrary, Routes.studioWallet,
      Routes.studioPublish, Routes.studioSettings,
      Routes.distribution, Routes.distributionWizard, Routes.distributionReleases,
      Routes.mixhiveHome, Routes.mixhiveDiscover, Routes.mixhiveContests, Routes.mixhiveMore, Routes.mixhiveSearch,
      Routes.mixhiveNotifications, Routes.mixhiveSettings, Routes.mixhiveDjOnboarding, Routes.mixhiveDjDashboard,
      Routes.mixhiveHireDj, Routes.mixhiveBookings, Routes.mixhiveEvents, Routes.mixhiveLiveShows, Routes.mixhiveBattles,
      Routes.mixhiveWallet, Routes.mixhiveAcademy, Routes.mixhiveMarketplace, Routes.mixhiveLibrary, Routes.mixhiveBusiness,
      Routes.mixhiveSupport, Routes.mixhiveAdmin,
      Routes.settings, Routes.settingsAppearance, Routes.settingsAccount, Routes.settingsSecurity,
      Routes.settingsHelp, Routes.settingsLegal, Routes.settingsPrivacy,
    ];
    expect(paths.toSet().length, paths.length);
    expect(Routes.home, '/home');
    expect(Routes.mixhiveHome, '/mixhive');
  });

  test('catalogPath maps each module to its route', () {
    expect(Routes.catalogPath('contests', 'C04'), '/contests/screen/C04');
    expect(Routes.catalogPath('judges', 'J20'), '/judges/screen/J20');
    expect(Routes.catalogPath('music_video', 'M01'), '/music-video/screen/M01');
    expect(Routes.catalogPath('wallet', 'W25'), '/wallet/screen/W25');
    expect(Routes.catalogPath('gifts', 'G1'), '/gifts/screen/G1');
    expect(Routes.catalogPath('studio', 'S19'), '/studio/screen/S19');
    expect(Routes.catalogPath('distribution', 'D05'), '/distribution/screen/D05');
    expect(Routes.catalogPath('mixhive', 'S22'), '/mixhive/screen/S22');
    expect(Routes.catalogPath('settings', 'GS05'), '/settings/screen/GS05');
    expect(Routes.catalogPath('vocalhive', 'G1'), '/vocalhive/screen/G1');
  });

  test('captured Figma frames load with unique ids and modules', () {
    expect(figmaFrames.length, 523);
    final ids = figmaFrames.map((f) => f.id).toSet();
    expect(ids.length, figmaFrames.length);
    // 'gifts' and 'vocalhive' have no coded frames of their own in the capture:
    // gift states overlap with contest popups and Vocalhive community screens are
    // bespoke routes, so their catalogs are empty by design.
    for (final m in moduleInfos.keys) {
      if (m == 'gifts' || m == 'vocalhive') continue;
      expect(framesForModule(m), isNotEmpty, reason: 'module $m has frames');
    }
    expect(framesForModule('gifts'), isEmpty);
    expect(framesForModule('vocalhive'), isEmpty);
    final frame = figmaFrames.firstWhere((f) => f.id == '2:77');
    expect(frame.code, '01');
    expect(frame.title, 'Splash');
    expect(frame.module, 'auth');
    final contest = figmaFrames.firstWhere((f) => f.code == 'C04');
    expect(contest.module, 'contests');
    final settings = figmaFrames.firstWhere((f) => f.code == 'GS05');
    expect(settings.module, 'settings');
  });
}
