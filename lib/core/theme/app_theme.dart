// AppTheme: light + dark ThemeData with the VhColors extension.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

class AppTheme {
  static ThemeData get light => _build(VhColors.light, Brightness.light);
  static ThemeData get dark => _build(VhColors.dark, Brightness.dark);

  static ThemeData _build(VhColors vh, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: vh.brandBlue,
      onPrimary: vh.white,
      secondary: vh.brandOrange,
      onSecondary: vh.white,
      tertiary: vh.brandGold,
      onTertiary: vh.brandNavy,
      error: vh.liveRed,
      onError: vh.white,
      surface: vh.bgBase,
      onSurface: vh.textPrimary,
      surfaceContainerHighest: vh.bgSurfaceBlue,
      onSurfaceVariant: vh.textSecondary,
      outline: vh.border,
      outlineVariant: vh.border,
      shadow: vh.brandNavyDeep,
      scrim: vh.brandNavyDeep,
      inverseSurface: vh.brandNavy,
      onInverseSurface: vh.white,
    );

    final textTheme = VhTypography.textTheme(vh);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: VhTypography.family,
      textTheme: textTheme,
      scaffoldBackgroundColor: vh.scaffold,
      canvasColor: vh.scaffold,
      dividerColor: vh.border,
      splashFactory: InkSparkle.splashFactory,
      iconTheme: IconThemeData(color: vh.textPrimary, size: VhSizes.iconLg),
      appBarTheme: AppBarTheme(
        backgroundColor: vh.scaffold,
        foregroundColor: vh.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: VhTypography.title(vh.textPrimary),
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: vh.bgBase,
        hintStyle: VhTypography.body(vh.textMuted),
        labelStyle: VhTypography.label(vh.textSecondary),
        errorStyle: VhTypography.caption(vh.liveRed),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _border(vh.border),
        enabledBorder: _border(vh.border),
        focusedBorder: _border(vh.brandBlue, width: 1.6),
        errorBorder: _border(vh.liveRed),
        focusedErrorBorder: _border(vh.liveRed, width: 1.6),
        disabledBorder: _border(vh.border),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: vh.brandBlue,
          foregroundColor: vh.white,
          minimumSize: const Size(44, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VhRadii.pill),
          ),
          textStyle: VhTypography.bodyStrong(vh.white),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: vh.brandBlue,
          side: BorderSide(color: vh.border),
          minimumSize: const Size(44, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VhRadii.pill),
          ),
          textStyle: VhTypography.bodyStrong(vh.brandBlue),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: vh.brandBlue,
          minimumSize: const Size(44, 44),
          textStyle: VhTypography.bodyStrong(vh.brandBlue),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: vh.bgSurfaceBlue,
        selectedColor: vh.brandBlue,
        disabledColor: vh.bgSurfaceBlue,
        labelStyle: VhTypography.label(vh.textSecondary),
        secondaryLabelStyle: VhTypography.label(vh.white),
        side: BorderSide(color: vh.border),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: vh.bgBase,
        indicatorColor: vh.bgSurfaceBlue,
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(VhTypography.badge(vh.textSecondary)),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? vh.brandBlue
                : vh.textSecondary,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: vh.bgBase,
        modalBackgroundColor: vh.bgBase,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(VhRadii.sheet)),
        ),
      ),
      cardTheme: CardThemeData(
        color: vh.bgBase,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VhRadii.xl),
          side: BorderSide(color: vh.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: vh.bgBase,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VhRadii.xl),
        ),
        titleTextStyle: VhTypography.title(vh.textPrimary),
        contentTextStyle: VhTypography.body(vh.textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: vh.brandNavy,
        contentTextStyle: VhTypography.body(vh.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VhRadii.md),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: vh.textSecondary,
        textColor: vh.textPrimary,
        titleTextStyle: VhTypography.bodyStrong(vh.textPrimary),
        subtitleTextStyle: VhTypography.caption(vh.textSecondary),
      ),
      dividerTheme: DividerThemeData(color: vh.border, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: vh.brandBlue),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll(vh.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? vh.brandBlue : vh.border,
        ),
      ),
      extensions: [vh],
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(VhRadii.lg),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
