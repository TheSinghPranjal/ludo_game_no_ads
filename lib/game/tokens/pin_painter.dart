import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../domain/models/player_color.dart';

/// Map-pin token: a white teardrop holding a coloured ball, standing on a
/// coloured disc. All offsets are multiples of the token radius `r`, relative
/// to the centre of the square it stands on.
abstract final class PinPainter {
  /// Extents above and below the centre.
  static const top = 1.7;
  static const bottom = 1.2;

  /// Yard pins sit this many cells lower, so they look centred in the panel.
  static const yardShift = 0.13;

  static const _discY = 0.62;
  static const _discRx = 0.92;
  static const _discRy = 0.42;
  static const _discDepth = 0.15;
  static const _headR = 0.88;
  static const _headY = -0.78;
  static const _tipY = 0.68;
  static const _outline = Color(0xFF1C2333);

  /// Top face of the base disc.
  static Rect discRect(Offset c, double r) => Rect.fromCenter(
    center: c.translate(0, _discY * r),
    width: _discRx * 2 * r,
    height: _discRy * 2 * r,
  );

  /// [lift] raises the pin off its disc, in multiples of [r].
  static void paint(
    Canvas canvas,
    Offset c,
    double r,
    PlayerColor color, {
    double lift = 0,
  }) {
    _paintDisc(canvas, c, r, color);
    _paintPin(canvas, c.translate(0, -lift * r), r, color);
  }

  static void _paintDisc(Canvas canvas, Offset c, double r, PlayerColor color) {
    final base = AppColors.of(color);
    final deep = AppColors.deepOf(color);
    final darker = Color.lerp(deep, Colors.black, 0.4)!;
    final face = discRect(c, r);
    final side = face.shift(Offset(0, _discDepth * r));

    canvas.drawOval(
      side.shift(Offset(0, r * 0.06)).inflate(r * 0.05),
      Paint()..color = const Color(0x40000000),
    );
    canvas.drawOval(side, Paint()..color = darker);
    canvas.drawOval(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base, Color.lerp(base, Colors.white, 0.25)!],
        ).createShader(face),
    );
    // Sunken middle.
    canvas.drawOval(
      Rect.fromCenter(
        center: face.center,
        width: face.width * 0.68,
        height: face.height * 0.64,
      ),
      Paint()..color = deep,
    );
    canvas.drawOval(
      face,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.06
        ..color = darker,
    );
  }

  static void _paintPin(Canvas canvas, Offset c, double r, PlayerColor color) {
    final base = AppColors.of(color);
    final deep = AppColors.deepOf(color);
    final head = c.translate(0, _headY * r);
    final headRect = Rect.fromCircle(center: head, radius: _headR * r);

    // Round head whose sides run along the tangents down to the tip.
    final half = math.acos(_headR / (_tipY - _headY));
    final path = Path()
      ..moveTo(c.dx, c.dy + _tipY * r)
      ..arcTo(headRect, math.pi / 2 + half, math.pi * 2 - half * 2, false)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = r * 0.18
        ..color = _outline,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF6F7FA), Color(0xFFC9CEDA)],
          stops: [0, 0.55, 1],
        ).createShader(path.getBounds()),
    );

    // Coloured ball.
    final ballR = r * 0.58;
    canvas.drawCircle(
      head,
      ballR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.45),
          radius: 1,
          colors: [Color.lerp(base, Colors.white, 0.45)!, base, deep],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromCircle(center: head, radius: ballR)),
    );
    canvas.drawCircle(
      head,
      ballR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.05
        ..color = Color.lerp(deep, Colors.black, 0.3)!,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: head.translate(-ballR * 0.3, -ballR * 0.45),
        width: ballR * 0.6,
        height: ballR * 0.36,
      ),
      Paint()..color = const Color(0xB3FFFFFF),
    );
  }
}
