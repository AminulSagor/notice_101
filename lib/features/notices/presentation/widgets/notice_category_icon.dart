import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice_category.dart';

/// The small tile on the left of a card: a pale square holding a drawn,
/// emoji-style picture (megaphone for exams, movie camera for classes,
/// page for general). Drawn in code so it looks the same on every platform.
class NoticeCategoryIcon extends StatelessWidget {
  const NoticeCategoryIcon({super.key, required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final tile = spacing.iconTile - spacing.xs;
    final glyph = spacing.lg + spacing.sm;
    return ExcludeSemantics(
      child: Container(
        width: tile,
        height: tile,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.noticeColors.iconTile,
          borderRadius: BorderRadius.circular(spacing.radiusSm),
        ),
        child: NoticeGlyph(category: category, size: glyph),
      ),
    );
  }
}

/// The drawn picture alone, without the tile. Also used by the empty view.
class NoticeGlyph extends StatelessWidget {
  const NoticeGlyph({super.key, required this.category, required this.size});

  final NoticeCategory category;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _CategoryGlyphPainter(category),
  );
}

/// Paints on a 24 x 24 grid, scaled to the given size.
class _CategoryGlyphPainter extends CustomPainter {
  const _CategoryGlyphPainter(this.category);

  final NoticeCategory category;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    switch (category) {
      case NoticeCategory.exams:
        _paintMegaphone(canvas);
      case NoticeCategory.classes:
        _paintMovieCamera(canvas);
      case NoticeCategory.general:
        _paintPage(canvas);
    }
    canvas.restore();
  }

  static Paint _fill(Color color) => Paint()
    ..color = color
    ..isAntiAlias = true;

  static Paint _gradient(Rect rect, List<Color> colors) => Paint()
    ..isAntiAlias = true
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
    ).createShader(rect);

  /// Grey loudspeaker lying level, bell open to the left.
  void _paintMegaphone(Canvas canvas) {
    // Handle under the horn.
    final handle = RRect.fromRectAndRadius(
      const Rect.fromLTWH(13.2, 13.2, 2.6, 5.6),
      const Radius.circular(1.1),
    );
    canvas.drawRRect(handle, _fill(const Color(0xFF5F6670)));

    // Horn: narrow at the back (right), wide at the bell (left).
    final horn = Path()
      ..moveTo(19, 10)
      ..lineTo(6.2, 4.6)
      ..lineTo(6.2, 19.4)
      ..lineTo(19, 14)
      ..close();
    canvas.drawPath(
      horn,
      _gradient(const Rect.fromLTRB(6, 4.6, 19, 19.4), const [
        Color(0xFFF1F3F5),
        Color(0xFFC9CED4),
        Color(0xFF9AA1AA),
      ]),
    );

    // Back cap.
    final cap = RRect.fromRectAndRadius(
      const Rect.fromLTRB(18.2, 9.2, 21, 14.8),
      const Radius.circular(1.2),
    );
    canvas.drawRRect(
      cap,
      _gradient(cap.outerRect, const [Color(0xFFB8BEC6), Color(0xFF7D848D)]),
    );

    // Bell rim and its dark opening.
    canvas.drawOval(
      const Rect.fromLTRB(3.4, 4.4, 9, 19.6),
      _fill(const Color(0xFFB3B9C1)),
    );
    canvas.drawOval(
      const Rect.fromLTRB(4.1, 5.4, 8.2, 18.6),
      _gradient(const Rect.fromLTRB(4.1, 5.4, 8.2, 18.6), const [
        Color(0xFF5B626B),
        Color(0xFF3A4048),
      ]),
    );

    // Shine along the top of the horn.
    canvas.drawLine(
      const Offset(9.4, 6.6),
      const Offset(17.6, 10.1),
      Paint()
        ..color = const Color(0xCCFFFFFF)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
  }

  /// Black movie camera with two film reels on top and the lens on the
  /// right. Drawn lens-left below, then mirrored.
  void _paintMovieCamera(Canvas canvas) {
    canvas.save();
    canvas.translate(24, 0);
    canvas.scale(-1, 1);

    void reel(Offset c, double r) {
      canvas.drawCircle(
        c,
        r,
        _gradient(Rect.fromCircle(center: c, radius: r), const [
          Color(0xFF4A4D52),
          Color(0xFF1E2023),
        ]),
      );
      canvas.drawCircle(c, r * 0.42, _fill(const Color(0xFF8C9096)));
      canvas.drawCircle(c, r * 0.18, _fill(const Color(0xFF2A2C30)));
    }

    reel(const Offset(9.4, 7.4), 3.7);
    reel(const Offset(16, 7.4), 3.7);

    // Lens hood, widening to the left.
    final lens = Path()
      ..moveTo(8, 12.6)
      ..lineTo(2.4, 10.8)
      ..lineTo(2.4, 18.6)
      ..lineTo(8, 16.8)
      ..close();
    canvas.drawPath(
      lens,
      _gradient(const Rect.fromLTRB(2.4, 10.8, 8, 18.6), const [
        Color(0xFF55585E),
        Color(0xFF26282C),
      ]),
    );
    canvas.drawOval(
      const Rect.fromLTRB(1.6, 10.8, 3.4, 18.6),
      _fill(const Color(0xFF6E7278)),
    );

    // Body.
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTRB(7.2, 10.6, 20.8, 19.6),
      const Radius.circular(2),
    );
    canvas.drawRRect(
      body,
      _gradient(body.outerRect, const [Color(0xFF3B3E43), Color(0xFF141518)]),
    );

    // Highlight on the body's top edge.
    canvas.drawLine(
      const Offset(8.8, 11.6),
      const Offset(19.2, 11.6),
      Paint()
        ..color = const Color(0x66FFFFFF)
        ..strokeWidth = 0.7
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  /// White page with a folded corner and a few grey lines.
  void _paintPage(Canvas canvas) {
    const fold = 5.0;
    final page = Path()
      ..moveTo(5.5, 2.5)
      ..lineTo(18.5 - fold, 2.5)
      ..lineTo(18.5, 2.5 + fold)
      ..lineTo(18.5, 21.5)
      ..lineTo(5.5, 21.5)
      ..close();
    canvas.drawPath(page, _fill(const Color(0xFFFFFFFF)));
    canvas.drawPath(
      page,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFC3C9D0)
        ..isAntiAlias = true,
    );

    final corner = Path()
      ..moveTo(18.5 - fold, 2.5)
      ..lineTo(18.5 - fold, 2.5 + fold)
      ..lineTo(18.5, 2.5 + fold)
      ..close();
    canvas.drawPath(corner, _fill(const Color(0xFFDDE2E7)));

    final line = Paint()
      ..color = const Color(0xFFA3AAB3)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final (y, end) in const [
      (10.5, 15.8),
      (13.5, 15.8),
      (16.5, 15.8),
      (19.0, 12.6),
    ]) {
      canvas.drawLine(Offset(8.2, y), Offset(end, y), line);
    }
  }

  @override
  bool shouldRepaint(_CategoryGlyphPainter oldDelegate) =>
      oldDelegate.category != category;
}
