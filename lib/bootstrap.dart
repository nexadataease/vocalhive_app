// App bootstrap: loads preferences and restores the auth session.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/app_preferences.dart';
import 'features/auth/presentation/auth_controller.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await loadPrefsStore();
  final container = ProviderContainer(
    overrides: [prefsStoreProvider.overrideWithValue(store)],
  );
  // Restore the saved session in the background; the splash screen waits on auth.
  unawaited(container.read(authControllerProvider.notifier).restore());
  runApp(UncontrolledProviderScope(container: container, child: const VocalhiveApp()));
}
