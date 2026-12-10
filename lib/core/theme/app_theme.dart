import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_spacing.dart';
import 'notice_colors.dart';

abstract final class AppTheme {
  static const AppSpacing _spacing = AppSpacing();

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.cyan,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppPalette.cyan,
          onPrimary: AppPalette.white,
          primaryContainer: AppPalette.mist,
          onPrimaryContainer: AppPalette.ink,
          surface: AppPalette.white,
          onSurface: AppPalette.ink,
          onSurfaceVariant: AppPalette.slate500,
          outline: AppPalette.slate200,
          outlineVariant: AppPalette.slate200,
          error: AppPalette.coral,
          onError: AppPalette.white,
        );
    return _build(
      scheme,
      const NoticeColors(
        unreadCard: AppPalette.white,
        unreadBorder: AppPalette.slate200,
        readCard: AppPalette.white,
        readBorder: AppPalette.slate100,
        iconTile: AppPalette.mist,
        skeleton: AppPalette.slate200,
        emptyHalo: AppPalette.mist,
        errorHalo: Color(0xFFFBE4E2),
        snackbarBackground: AppPalette.ink,
        snackbarForeground: AppPalette.white,
        snackbarAction: AppPalette.amber,
        readOpacity: 0.55,
      ),
    );
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.cyan,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppPalette.cyanLight,
          onPrimary: AppPalette.ink,
          primaryContainer: AppPalette.nightSurfaceHigh,
          onPrimaryContainer: AppPalette.nightText,
          surface: AppPalette.nightBg,
          onSurface: AppPalette.nightText,
          onSurfaceVariant: AppPalette.nightMuted,
          outline: AppPalette.nightOutline,
          outlineVariant: AppPalette.nightOutline,
          error: AppPalette.coral,
          onError: AppPalette.white,
        );
    return _build(
      scheme,
      const NoticeColors(
        unreadCard: AppPalette.nightSurfaceHigh,
        unreadBorder: AppPalette.nightOutline,
        readCard: AppPalette.nightSurface,
        readBorder: AppPalette.nightSurface,
        iconTile: AppPalette.nightSurface,
        skeleton: AppPalette.nightSurfaceHigh,
        emptyHalo: AppPalette.nightSurfaceHigh,
        errorHalo: Color(0xFF3A1E22),
        snackbarBackground: AppPalette.mist,
        snackbarForeground: AppPalette.ink,
        snackbarAction: AppPalette.cyan,
        readOpacity: 0.5,
      ),
    );
  }

  static ThemeData _build(ColorScheme scheme, NoticeColors noticeColors) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    return base.copyWith(
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: text.titleMedium?.copyWith(height: 1.25),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: scheme.outline)),
        side: BorderSide(color: scheme.outline),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        padding: EdgeInsets.symmetric(horizontal: _spacing.xs),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: noticeColors.snackbarBackground,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: noticeColors.snackbarForeground,
        ),
        actionTextColor: noticeColors.snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusSm),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(
            horizontal: _spacing.xl,
            vertical: _spacing.sm,
          ),
        ),
      ),
      extensions: [_spacing, noticeColors],
    );
  }
}

extension ThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  NoticeColors get noticeColors => Theme.of(this).extension<NoticeColors>()!;
}
