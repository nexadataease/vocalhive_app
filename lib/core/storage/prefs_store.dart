// Preferences: theme mode, active experience, onboarding flag.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum VhExperience { vocalhive, studio, mixhive }

class PrefsStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static const String themeKey = 'vh.theme_mode';
  static const String experienceKey = 'vh.experience';
  static const String onboardingKey = 'vh.onboarding_seen';

  ThemeMode readThemeMode() {
    switch (_prefs.getString(themeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> writeThemeMode(ThemeMode mode) =>
      _prefs.setString(themeKey, mode.name);

  VhExperience readExperience() {
    switch (_prefs.getString(experienceKey)) {
      case 'studio':
        return VhExperience.studio;
      case 'mixhive':
        return VhExperience.mixhive;
      default:
        return VhExperience.vocalhive;
    }
  }

  Future<void> writeExperience(VhExperience experience) =>
      _prefs.setString(experienceKey, experience.name);

  bool readOnboardingSeen() => _prefs.getBool(onboardingKey) ?? false;

  Future<void> writeOnboardingSeen(bool seen) =>
      _prefs.setBool(onboardingKey, seen);
}
