import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class VocalhiveApp extends StatelessWidget {
  const VocalhiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vocalhive',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
