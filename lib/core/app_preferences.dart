// App preferences state (theme mode + active experience) in Riverpod.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'storage/prefs_store.dart';

class AppPreferences {
  const AppPreferences({
    required this.themeMode,
    required this.experience,
    required this.onboardingSeen,
  });

  final ThemeMode themeMode;
  final VhExperience experience;
  final bool onboardingSeen;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    VhExperience? experience,
    bool? onboardingSeen,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      experience: experience ?? this.experience,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    );
  }
}

/// Overridden in bootstrap after SharedPreferences is loaded.
final prefsStoreProvider = Provider<PrefsStore>((ref) {
  throw UnimplementedError('prefsStoreProvider is overridden in bootstrap');
});

final appPreferencesProvider =
    NotifierProvider<AppPreferencesController, AppPreferences>(
  AppPreferencesController.new,
);

class AppPreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() {
    final store = ref.watch(prefsStoreProvider);
    return AppPreferences(
      themeMode: store.readThemeMode(),
      experience: store.readExperience(),
      onboardingSeen: store.readOnboardingSeen(),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await ref.read(prefsStoreProvider).writeThemeMode(mode);
  }

  Future<void> setExperience(VhExperience experience) async {
    state = state.copyWith(experience: experience);
    await ref.read(prefsStoreProvider).writeExperience(experience);
  }

  Future<void> setOnboardingSeen(bool seen) async {
    state = state.copyWith(onboardingSeen: seen);
    await ref.read(prefsStoreProvider).writeOnboardingSeen(seen);
  }
}

final themeModeProvider = Provider<ThemeMode>(
  (ref) => ref.watch(appPreferencesProvider).themeMode,
);

final activeExperienceProvider = Provider<VhExperience>(
  (ref) => ref.watch(appPreferencesProvider).experience,
);

/// Loads SharedPreferences for bootstrap and tests.
Future<PrefsStore> loadPrefsStore() async {
  final prefs = await SharedPreferences.getInstance();
  return PrefsStore(prefs);
}
