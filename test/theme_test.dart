import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/core/app_preferences.dart';
import 'package:vocalhive_app/core/theme/app_colors.dart';
import 'package:vocalhive_app/core/theme/app_theme.dart';
import 'package:vocalhive_app/features/auth/presentation/login/login_screen.dart';
import 'package:vocalhive_app/features/vocalhive/presentation/home/community_home.dart';

import 'helpers.dart';

void main() {
  test('light and dark token sets are complete and distinct', () {
    const l = VhColors.light;
    const d = VhColors.dark;
    expect(l.brandBlue, isNot(d.brandBlue));
    expect(l.bgBase, isNot(d.bgBase));
    expect(l.textPrimary, isNot(d.textPrimary));
    expect(l.primaryButton.length, 2);
    expect(d.primaryButton.length, 2);
    expect(l.scaffold, l.bgSurface);
    expect(d.scaffold, d.bgSurface);
  });

  test('AppTheme builds light and dark themes with the VhColors extension', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.extension<VhColors>(), isNotNull);
    expect(dark.extension<VhColors>(), isNotNull);
  });

  test('theme preference persists dark across restarts', () async {
    final prefs = await createTestPrefs();
    final c1 = ProviderContainer(overrides: [prefsStoreProvider.overrideWithValue(prefs)]);
    addTearDown(c1.dispose);
    expect(c1.read(themeModeProvider), ThemeMode.system);
    await c1.read(appPreferencesProvider.notifier).setThemeMode(ThemeMode.dark);
    expect(c1.read(themeModeProvider), ThemeMode.dark);

    // New container = app restart, same stored preferences.
    final c2 = ProviderContainer(overrides: [prefsStoreProvider.overrideWithValue(prefs)]);
    addTearDown(c2.dispose);
    expect(c2.read(themeModeProvider), ThemeMode.dark);
  });

  testWidgets('Home and Login render at text scale 1.3', (tester) async {
    await tester.pumpWidget(await routedApp(const CommunityHomeScreen(), textScale: 1.3));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Community'), findsWidgets);

    await tester.pumpWidget(await routedApp(const LoginScreen(), textScale: 1.3));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Welcome Back!'), findsWidgets);
  });
}
