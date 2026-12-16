import 'package:material_ui/material_ui.dart';

/// Raw brand colours from the brief. Only the theme reads these;
/// widgets read colours from [Theme] and [NoticeColors].
abstract final class AppPalette {
  static const Color cyan = Color(0xFF0891B2);
  static const Color mist = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color coral = Color(0xFFE5484D);
  static const Color amber = Color(0xFFF5A524);

  static const Color white = Color(0xFFFFFFFF);
  static const Color slate100 = Color(0xFFF4F7F9);
  static const Color slate200 = Color(0xFFE1E7EC);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);

  static const Color nightBg = Color(0xFF0A1A22);
  static const Color nightSurface = Color(0xFF12262F);
  static const Color nightSurfaceHigh = Color(0xFF1A323D);
  static const Color nightOutline = Color(0xFF2A4552);
  static const Color nightOutlineStrong = Color(0xFF4A6573);
  static const Color nightText = Color(0xFFE3EEF2);
  static const Color nightMuted = Color(0xFF93A9B3);
  static const Color cyanLight = Color(0xFF38BDD8);
}
