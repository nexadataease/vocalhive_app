// Auth widgets: AuthScaffold, AuthErrorBanner, PasswordStrengthHint.
// Figma: 03 · Sign Up (2:132) decorative ellipse 2:133, 04 · Login (2:190) ellipse 2:191.
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_surfaces.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.top,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
    this.showEllipse = true,
  });

  final Widget child;
  final Widget? top;
  final EdgeInsets padding;
  final bool showEllipse;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      backgroundColor: vh.bgBase,
      body: Stack(
        children: [
          if (showEllipse)
            Positioned(
              right: -110,
              top: -150,
              child: IgnorePointer(
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: vh.bgSurfaceBlue.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                if (top != null) top!,
                Expanded(
                  child: SingleChildScrollView(
                    padding: padding.copyWith(bottom: 32),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: VhBanner(message: message),
    );
  }
}

class PasswordStrengthHint extends StatelessWidget {
  const PasswordStrengthHint({super.key, required this.password});

  final String password;

  static bool hasLength(String p) => p.length >= 12;
  static bool hasUpper(String p) => RegExp('[A-Z]').hasMatch(p);
  static bool hasLower(String p) => RegExp('[a-z]').hasMatch(p);
  static bool hasNumber(String p) => RegExp('[0-9]').hasMatch(p);
  static bool hasSymbol(String p) => RegExp(r'[^A-Za-z0-9]').hasMatch(p);

  static bool isValid(String p) =>
      hasLength(p) && hasUpper(p) && hasLower(p) && hasNumber(p) && hasSymbol(p);

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final items = <(String, bool)>[
      ('12+ characters', hasLength(password)),
      ('Upper case', hasUpper(password)),
      ('Lower case', hasLower(password)),
      ('A number', hasNumber(password)),
      ('A symbol', hasSymbol(password)),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final item in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item.$2 ? Icons.check_circle : Icons.circle_outlined,
                  size: 13,
                  color: item.$2 ? vh.successGreen : vh.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  item.$1,
                  style: VhTypography.caption(
                    item.$2 ? vh.successGreen : vh.textMuted,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
