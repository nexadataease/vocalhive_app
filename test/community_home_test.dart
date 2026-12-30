import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/vocalhive/presentation/home/community_home.dart';
import 'package:vocalhive_app/features/vocalhive/presentation/providers/feed_controller.dart';

import 'helpers.dart';

void main() {
  testWidgets('Community Home shows the captured texts and filter chips', (tester) async {
    await tester.pumpWidget(await routedApp(const CommunityHomeScreen()));
    await tester.pump();

    expect(find.text('Community'), findsWidgets);
    expect(find.text('Connect • Engage • Belong'), findsWidgets);
    expect(find.text('Create Post'), findsOneWidget);
    expect(find.text('Search the Community...'), findsOneWidget);
    expect(find.text('Featured Groups'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Latest'), findsOneWidget);
    expect(find.text('Following'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Music Creators'), findsOneWidget);
  });

  testWidgets('Join flips to Joined on the first group', (tester) async {
    await tester.pumpWidget(await routedApp(const CommunityHomeScreen()));
    await tester.pump();

    expect(find.text('Join'), findsWidgets);
    final before = tester.widgetList(find.text('Join')).length;
    await tester.ensureVisible(find.text('Join').first);
    await tester.tap(find.text('Join').first);
    await tester.pump();
    expect(find.text('Joined'), findsWidgets);
    expect(tester.widgetList(find.text('Join')).length, before - 1);
  });

  testWidgets('Tapping Latest changes the active feed filter', (tester) async {
    final prefs = await createTestPrefs();
    await tester.pumpWidget(await routedApp(const CommunityHomeScreen(), prefs: prefs));
    await tester.pump();

    final element = tester.element(find.byType(CommunityHomeScreen));
    final container = ProviderScope.containerOf(element);
    expect(container.read(feedControllerProvider).filter, 'Trending');

    await tester.ensureVisible(find.text('Latest'));
    await tester.tap(find.text('Latest'));
    await tester.pump();
    expect(container.read(feedControllerProvider).filter, 'Latest');
  });

  testWidgets('Community Home renders in dark mode', (tester) async {
    await tester.pumpWidget(await routedApp(const CommunityHomeScreen(), dark: true));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Community'), findsWidgets);
  });
}
