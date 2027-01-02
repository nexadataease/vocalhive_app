// Root widget: MaterialApp.router with light and dark themes.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_preferences.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/wallet/presentation/providers/wallet_controller.dart';

final _messengerKey = GlobalKey<ScaffoldMessengerState>();

class VocalhiveApp extends ConsumerWidget {
  const VocalhiveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final mode = ref.watch(themeModeProvider);
    ref.listen(walletControllerProvider.select((w) => w.blockedCount), (previous, next) {
      if (next <= (previous ?? 0)) return;
      _messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Payments are not available yet. Nothing was charged.')),
      );
    });
    return MaterialApp.router(
      scaffoldMessengerKey: _messengerKey,
      title: 'Vocalhive',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: router,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        // Clamp text scaling to keep layouts stable at large font sizes.
        final scaler = mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3);
        return MediaQuery(
          data: mq.copyWith(textScaler: scaler),
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
    );
  }
}


// // Root widget: MaterialApp.router with light and dark themes.

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import 'core/app_preferences.dart';
// import 'core/router/app_router.dart';
// import 'core/theme/app_theme.dart';

// class VocalhiveApp extends ConsumerWidget {
//   const VocalhiveApp({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final router = ref.watch(routerProvider);
//     final mode = ref.watch(themeModeProvider);
//     return MaterialApp.router(
//       title: 'Vocalhive',
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.light,
//       darkTheme: AppTheme.dark,
//       themeMode: mode,
//       routerConfig: router,
//       builder: (context, child) {
//         final mq = MediaQuery.of(context);
//         // Clamp text scaling to keep layouts stable at large font sizes.
//         final scaler = mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3);
//         return MediaQuery(
//           data: mq.copyWith(textScaler: scaler),
//           child: ColoredBox(
//             color: Theme.of(context).scaffoldBackgroundColor,
//             child: Center(
//               child: ConstrainedBox(
//                 constraints: const BoxConstraints(maxWidth: 480),
//                 child: child ?? const SizedBox.shrink(),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
