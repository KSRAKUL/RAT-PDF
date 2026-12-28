import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';

/// Material 3 themes, built from the accent colour the user selected.
abstract final class AppTheme {
  static const radius = 14.0;

  static ThemeData light(AppAccent accent) => _build(
        ColorScheme.fromSeed(
          seedColor: accent.color,
          primary: accent.color,
          onPrimary: AppColors.white,
          primaryContainer: _blend(accent.color, 0.09, AppColors.white),
          onPrimaryContainer: _blend(AppColors.charcoal, 0.35, accent.color),
          surface: AppColors.white,
          onSurface: AppColors.charcoal,
          onSurfaceVariant: AppColors.slate,
          outlineVariant: AppColors.line,
        ),
        AppColors.background,
      );

  static ThemeData dark(AppAccent accent) {
    final primary = _blend(AppColors.white, 0.45, accent.color);
    return _build(
      ColorScheme.fromSeed(
        seedColor: accent.color,
        brightness: Brightness.dark,
        primary: primary,
        onPrimary: AppColors.nightBackground,
        primaryContainer: _blend(accent.color, 0.3, AppColors.nightSurface),
        onPrimaryContainer: _blend(AppColors.white, 0.6, primary),
        surface: AppColors.nightSurface,
        outlineVariant: AppColors.nightLine,
      ),
      AppColors.nightBackground,
    );
  }

  static Color _blend(Color top, double opacity, Color bottom) =>
      Color.alphaBlend(top.withValues(alpha: opacity), bottom);

  static ThemeData _build(ColorScheme colors, Color background) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    const buttonText = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: (colors.brightness == Brightness.light
                ? SystemUiOverlayStyle.dark
                : SystemUiOverlayStyle.light)
            .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: background,
        ),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: shape.copyWith(side: BorderSide(color: colors.outlineVariant)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: buttonPadding,
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: buttonPadding,
          shape: shape,
          side: BorderSide(color: colors.outlineVariant),
          foregroundColor: colors.onSurface,
          textStyle: buttonText,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: inputBorder(colors.outlineVariant),
        enabledBorder: inputBorder(colors.outlineVariant),
        focusedBorder: inputBorder(colors.primary, 1.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.primaryContainer,
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.outlineVariant,
            width: states.contains(WidgetState.selected) ? 1.5 : 1,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: colors.onSurface,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: colors.surface,
          selectedBackgroundColor: colors.primary,
          selectedForegroundColor: colors.onPrimary,
          side: BorderSide(color: colors.outlineVariant),
          shape: shape,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        space: 1,
        thickness: 1,
      ),
    );
  }
}
