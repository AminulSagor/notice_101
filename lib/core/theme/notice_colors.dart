import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Semantic colours for the notice board that the [ColorScheme] does not
/// cover. Read through `context.noticeColors`.
@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.unreadCard,
    required this.unreadBorder,
    required this.readCard,
    required this.readBorder,
    required this.iconTile,
    required this.chipBorder,
    required this.skeleton,
    required this.emptyHalo,
    required this.errorHalo,
    required this.snackbarBackground,
    required this.snackbarForeground,
    required this.snackbarAction,
    required this.readOpacity,
  });

  final Color unreadCard;
  final Color unreadBorder;
  final Color readCard;
  final Color readBorder;
  final Color iconTile;
  final Color chipBorder;
  final Color skeleton;
  final Color emptyHalo;
  final Color errorHalo;
  final Color snackbarBackground;
  final Color snackbarForeground;
  final Color snackbarAction;

  /// How far read notices fade back.
  final double readOpacity;

  @override
  NoticeColors copyWith({
    Color? unreadCard,
    Color? unreadBorder,
    Color? readCard,
    Color? readBorder,
    Color? iconTile,
    Color? chipBorder,
    Color? skeleton,
    Color? emptyHalo,
    Color? errorHalo,
    Color? snackbarBackground,
    Color? snackbarForeground,
    Color? snackbarAction,
    double? readOpacity,
  }) {
    return NoticeColors(
      unreadCard: unreadCard ?? this.unreadCard,
      unreadBorder: unreadBorder ?? this.unreadBorder,
      readCard: readCard ?? this.readCard,
      readBorder: readBorder ?? this.readBorder,
      iconTile: iconTile ?? this.iconTile,
      chipBorder: chipBorder ?? this.chipBorder,
      skeleton: skeleton ?? this.skeleton,
      emptyHalo: emptyHalo ?? this.emptyHalo,
      errorHalo: errorHalo ?? this.errorHalo,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      snackbarForeground: snackbarForeground ?? this.snackbarForeground,
      snackbarAction: snackbarAction ?? this.snackbarAction,
      readOpacity: readOpacity ?? this.readOpacity,
    );
  }

  @override
  NoticeColors lerp(covariant NoticeColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return NoticeColors(
      unreadCard: c(unreadCard, other.unreadCard),
      unreadBorder: c(unreadBorder, other.unreadBorder),
      readCard: c(readCard, other.readCard),
      readBorder: c(readBorder, other.readBorder),
      iconTile: c(iconTile, other.iconTile),
      chipBorder: c(chipBorder, other.chipBorder),
      skeleton: c(skeleton, other.skeleton),
      emptyHalo: c(emptyHalo, other.emptyHalo),
      errorHalo: c(errorHalo, other.errorHalo),
      snackbarBackground: c(snackbarBackground, other.snackbarBackground),
      snackbarForeground: c(snackbarForeground, other.snackbarForeground),
      snackbarAction: c(snackbarAction, other.snackbarAction),
      readOpacity: lerpDouble(readOpacity, other.readOpacity, t)!,
    );
  }
}
