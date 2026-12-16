import 'package:material_ui/material_ui.dart';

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
        chipBorder: AppPalette.slate400,
        skeleton: AppPalette.slate200,
        emptyHalo: AppPalette.mist,
        errorHalo: Color(0xFFFBE4E2),
        snackbarBackground: AppPalette.ink,
        snackbarForeground: AppPalette.white,
        snackbarAction: AppPalette.amber,
        readOpacity: 0.45,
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
        chipBorder: AppPalette.nightOutlineStrong,
        skeleton: AppPalette.nightSurfaceHigh,
        emptyHalo: AppPalette.nightSurfaceHigh,
        errorHalo: Color(0xFF3A1E22),
        snackbarBackground: AppPalette.mist,
        snackbarForeground: AppPalette.ink,
        snackbarAction: AppPalette.cyan,
        readOpacity: 0.45,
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
      // Compact header: bold "Notices" on the left, "Mark all read" on the
      // right, both lined up with the cards below.
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 52,
        titleSpacing: _spacing.lg,
        actionsPadding: EdgeInsetsDirectional.only(end: _spacing.lg),
        titleTextStyle: text.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      // Small pill chips: filled cyan when picked, outlined grey otherwise.
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: noticeColors.chipBorder)),
        side: BorderSide(color: noticeColors.chipBorder),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        labelStyle: text.bodyMedium?.copyWith(
          fontSize: 14,
          height: 1.2,
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: text.bodyMedium?.copyWith(
          fontSize: 14,
          height: 1.2,
          color: scheme.onPrimary,
        ),
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        padding: EdgeInsets.symmetric(
          horizontal: _spacing.md + _spacing.xxs,
          vertical: _spacing.xs,
        ),
        labelPadding: EdgeInsets.zero,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: noticeColors.snackbarBackground,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: noticeColors.snackbarForeground,
        ),
        actionTextColor: noticeColors.snackbarAction,
        elevation: 0,
        insetPadding: EdgeInsets.fromLTRB(
          _spacing.md,
          0,
          _spacing.md,
          _spacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusMd),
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
