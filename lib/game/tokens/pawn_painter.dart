import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../domain/models/player_color.dart';

/// Classic glossy pawn: a ball on a flared body with a round foot.
/// Drawn on a 100×120 design grid and scaled to fit.
class PawnPainter extends CustomPainter {
  const PawnPainter(this.color);

  final PlayerColor color;

  static const aspectRatio = 100 / 120;

  @override
  void paint(Canvas canvas, Size size) {
    final base = AppColors.of(color);
    final deep = AppColors.deepOf(color);
    final light = Color.lerp(base, Colors.white, 0.5)!;

    canvas.save();
    canvas.scale(size.width / 100, size.height / 120);

    // Shades left to right, so every part reads as a turned solid.
    Paint turned(Rect r) => Paint()
      ..shader = LinearGradient(
        colors: [base, light, base, deep],
        stops: const [0, 0.28, 0.58, 1],
      ).createShader(r);

    canvas.drawOval(
      const Rect.fromLTRB(4, 88, 96, 120),
      Paint()..color = const Color(0x40000000),
    );

    // Foot: lower lip, then its top face.
    const lip = Rect.fromLTRB(6, 82, 94, 116);
    canvas.drawOval(lip, Paint()..color = deep);
    const face = Rect.fromLTRB(6, 76, 94, 108);
    canvas.drawOval(face, turned(face));

    // Flared body.
    const body = Rect.fromLTRB(19, 42, 81, 100);
    canvas.drawOval(
      const Rect.fromLTRB(16, 80, 84, 103),
      Paint()..color = deep.withValues(alpha: 0.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(37, 42)
        ..quadraticBezierTo(35, 68, 19, 88)
        ..quadraticBezierTo(50, 108, 81, 88)
        ..quadraticBezierTo(65, 68, 63, 42)
        ..close(),
      turned(body),
    );

    // Shadow under the head, then the head itself.
    canvas.drawOval(
      const Rect.fromLTRB(35, 42, 65, 55),
      Paint()..color = deep.withValues(alpha: 0.7),
    );
    final head = Rect.fromCircle(center: const Offset(50, 27), radius: 24);
    canvas.drawOval(
      head,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1,
          colors: [light, base, deep],
          stops: const [0, 0.5, 1],
        ).createShader(head),
    );
    canvas.drawOval(
      const Rect.fromLTRB(35, 10, 49, 20),
      Paint()..color = const Color(0xB3FFFFFF),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PawnPainter oldDelegate) =>
      oldDelegate.color != color;
}
