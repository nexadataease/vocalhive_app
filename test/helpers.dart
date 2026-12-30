// Shared test helpers: preferences and a small GoRouter host.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vocalhive_app/core/app_preferences.dart';
import 'package:vocalhive_app/core/storage/prefs_store.dart';
import 'package:vocalhive_app/core/theme/app_theme.dart';

/// In-memory SharedPreferences wrapped in a real PrefsStore.
Future<PrefsStore> createTestPrefs([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return PrefsStore(await SharedPreferences.getInstance());
}

/// Wraps [home] in a ProviderScope + MaterialApp.router with a catch-all route
/// so context.push / context.go calls do not fail in widget tests.
Future<Widget> routedApp(
  Widget home, {
  PrefsStore? prefs,
  double? textScale,
  bool dark = false,
}) async {
  final store = prefs ?? await createTestPrefs();
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/:path(.*)',
        builder: (context, state) => Scaffold(body: Text('route:${state.uri}')),
      ),
    ],
  );
  Widget app = ProviderScope(
    overrides: [prefsStoreProvider.overrideWithValue(store)],
    child: MaterialApp.router(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    ),
  );
  if (textScale != null) {
    app = MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: app,
    );
  }
  return app;
}
