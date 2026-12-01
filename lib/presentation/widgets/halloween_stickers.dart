import 'package:flutter/material.dart';

/// Full-screen subtle Halloween sky atmosphere: glowing crescent moon,
/// soft bat silhouettes, twinkling stars, and floating mini ghosts/pumpkins.
class HalloweenSkyAtmosphere extends StatelessWidget {
  const HalloweenSkyAtmosphere({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _HalloweenSkyPainter());
  }
}

class _HalloweenSkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Twinkling 4-point stars & soft dust dots
    final starPaint = Paint()..color = const Color(0xFFFFD8A8).withValues(alpha: 0.55);
    for (final p in [
      Offset(size.width * 0.34, size.height * 0.09),
      Offset(size.width * 0.72, size.height * 0.14),
      Offset(size.width * 0.12, size.height * 0.42),
      Offset(size.width * 0.90, size.height * 0.49),
    ]) {
      _drawSparkle(canvas, p, 5.5, starPaint);
    }
    final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.22);
    for (final p in [
      Offset(size.width * 0.22, size.height * 0.12),
      Offset(size.width * 0.58, size.height * 0.11),
      Offset(size.width * 0.86, size.height * 0.22),
      Offset(size.width * 0.18, size.height * 0.34),
      Offset(size.width * 0.82, size.height * 0.36),
    ]) {
      canvas.drawCircle(p, 1.8, dotPaint);
    }

    // 3. Subtle dark-plum bat silhouettes in upper sky
    final batPaint = Paint()..color = const Color(0xFF120B1F).withValues(alpha: 0.42);
    _drawBat(canvas, Offset(size.width * 0.67, size.height * 0.13), 18, batPaint);
    _drawBat(canvas, Offset(size.width * 0.23, size.height * 0.33), 15, batPaint);
    _drawBat(canvas, Offset(size.width * 0.77, size.height * 0.31), 16, batPaint);

    // 4. Floating cute mini ghosts & mini glowing pumpkins beside hero
    _drawMiniGhost(canvas, Offset(size.width * 0.21, size.height * 0.42), 18);
    _drawMiniGhost(canvas, Offset(size.width * 0.85, size.height * 0.43), 17);
    _drawMiniPumpkin(canvas, Offset(size.width * 0.14, size.height * 0.49), 14);
    _drawMiniPumpkin(canvas, Offset(size.width * 0.78, size.height * 0.35), 11);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, paint);
  }

  void _drawBat(Canvas canvas, Offset c, double w, Paint paint) {
    final p = Path()
      ..moveTo(c.dx, c.dy + w * 0.1)
      ..quadraticBezierTo(c.dx - w * 0.5, c.dy - w * 0.45, c.dx - w, c.dy - w * 0.05)
      ..quadraticBezierTo(c.dx - w * 0.55, c.dy + w * 0.12, c.dx - w * 0.3, c.dy + w * 0.3)
      ..quadraticBezierTo(c.dx, c.dy + w * 0.2, c.dx, c.dy + w * 0.38)
      ..quadraticBezierTo(c.dx, c.dy + w * 0.2, c.dx + w * 0.3, c.dy + w * 0.3)
      ..quadraticBezierTo(c.dx + w * 0.55, c.dy + w * 0.12, c.dx + w, c.dy - w * 0.05)
      ..quadraticBezierTo(c.dx + w * 0.5, c.dy - w * 0.45, c.dx, c.dy + w * 0.1)
      ..close();
    canvas.drawPath(p, paint);
  }

  void _drawMiniGhost(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 1.15,
      Paint()
        ..color = const Color(0xFFFFD8A8).withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    final ghost = Path()
      ..moveTo(c.dx - r * 0.72, c.dy + r * 0.65)
      ..lineTo(c.dx - r * 0.72, c.dy - r * 0.1)
      ..cubicTo(
        c.dx - r * 0.72,
        c.dy - r * 0.95,
        c.dx + r * 0.72,
        c.dy - r * 0.95,
        c.dx + r * 0.72,
        c.dy - r * 0.1,
      )
      ..lineTo(c.dx + r * 0.72, c.dy + r * 0.65)
      ..quadraticBezierTo(c.dx + r * 0.38, c.dy + r * 0.35, c.dx + r * 0.12, c.dy + r * 0.68)
      ..quadraticBezierTo(c.dx - r * 0.16, c.dy + r * 0.35, c.dx - r * 0.45, c.dy + r * 0.65)
      ..close();
    canvas.drawPath(ghost, Paint()..color = const Color(0xFFFFF4E6).withValues(alpha: 0.92));
    final eyePaint = Paint()..color = const Color(0xFF2B203D);
    canvas.drawCircle(c.translate(-r * 0.24, -r * 0.15), r * 0.11, eyePaint);
    canvas.drawCircle(c.translate(r * 0.24, -r * 0.15), r * 0.11, eyePaint);
  }

  void _drawMiniPumpkin(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 1.15,
      Paint()
        ..color = const Color(0xFFFF8C3B).withValues(alpha: 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    final fill = Paint()..color = const Color(0xFFFF8A3D).withValues(alpha: 0.92);
    canvas.drawOval(Rect.fromCenter(center: c, width: r * 1.9, height: r * 1.45), fill);
    canvas.drawLine(
      c.translate(0, -r * 0.65),
      c.translate(2, -r * 1.05),
      Paint()
        ..color = const Color(0xFF7CA66A)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    final face = Paint()..color = const Color(0xFF2B1810);
    canvas.drawCircle(c.translate(-r * 0.32, -r * 0.08), r * 0.12, face);
    canvas.drawCircle(c.translate(r * 0.32, -r * 0.08), r * 0.12, face);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Soft misty glowing rug beneath the baby in Halloween mode.
class HalloweenMistyRugPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 6, size.width, size.height - 8);
    // Warm amber outer rim glow
    canvas.drawOval(
      rect.inflate(4),
      Paint()
        ..color = const Color(0xFFFFA559).withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    // Soft lavender-plum misty cloud body
    canvas.drawOval(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF8D78B8).withValues(alpha: 0.55),
            const Color(0xFF473666).withValues(alpha: 0.85),
          ],
        ).createShader(rect),
    );
    // Subtle glowing amber rim
    canvas.drawOval(
      rect,
      Paint()
        ..color = const Color(0xFFFFB26B).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ghost-shaped Skip button with glowing amber outline.
class GhostSkipPill extends StatelessWidget {
  const GhostSkipPill({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _GhostSkipPainter(),
        child: const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text(
            'Skip',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFFFFF4E6),
            ),
          ),
        ),
      ),
    );
  }
}

class _GhostSkipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.48)
      ..cubicTo(0, 0, w, 0, w, h * 0.48)
      ..lineTo(w, h - 4)
      ..quadraticBezierTo(w * 0.82, h - 10, w * 0.66, h - 2)
      ..quadraticBezierTo(w * 0.50, h - 10, w * 0.34, h - 2)
      ..quadraticBezierTo(w * 0.16, h - 10, 0, h - 4)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFF2B203D).withValues(alpha: 0.88),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFA85C).withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cute spiderweb corner accent for Halloween stage cards.
class SpiderWebCornerPainter extends CustomPainter {
  const SpiderWebCornerPainter({this.topLeft = true});

  final bool topLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final origin = topLeft ? Offset.zero : Offset(0, size.height);
    final dirY = topLeft ? 1.0 : -1.0;

    for (final end in [
      Offset(size.width, topLeft ? size.height * 0.15 : size.height * 0.85),
      Offset(size.width * 0.75, origin.dy + dirY * size.height * 0.55),
      Offset(size.width * 0.42, origin.dy + dirY * size.height * 0.88),
      Offset(size.width * 0.12, origin.dy + dirY * size.height),
    ]) {
      canvas.drawLine(origin, end, p);
    }

    for (final r in [0.32, 0.62, 0.92]) {
      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: size.width * r),
        topLeft ? 0 : -1.57,
        1.57,
        false,
        p,
      );
    }

    // Hanging cute tiny spider when topLeft
    if (topLeft) {
      final threadX = size.width * 0.54;
      final spiderY = size.height * 0.78;
      canvas.drawLine(
        Offset(threadX, size.height * 0.28),
        Offset(threadX, spiderY),
        p,
      );
      final sp = Paint()..color = const Color(0xFFFFB469).withValues(alpha: 0.88);
      canvas.drawCircle(Offset(threadX, spiderY), 3.4, sp);
      canvas.drawCircle(Offset(threadX, spiderY - 3.6), 2.1, sp);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cute tiny bat silhouette for cards & Continue CTA.
class MiniBatBadge extends StatelessWidget {
  const MiniBatBadge({super.key, this.size = 22, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.65,
      child: CustomPaint(painter: _MiniBatPainter(color: color)),
    );
  }
}

class _MiniBatPainter extends CustomPainter {
  const _MiniBatPainter({this.color});

  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);
    final p = Path()
      // Left ear
      ..moveTo(c.dx - w * 0.08, c.dy - h * 0.12)
      ..lineTo(c.dx - w * 0.12, c.dy - h * 0.36)
      ..lineTo(c.dx - w * 0.02, c.dy - h * 0.18)
      // Right ear
      ..lineTo(c.dx + w * 0.02, c.dy - h * 0.18)
      ..lineTo(c.dx + w * 0.12, c.dy - h * 0.36)
      ..lineTo(c.dx + w * 0.08, c.dy - h * 0.12)
      // Right wing
      ..quadraticBezierTo(c.dx + w * 0.32, c.dy - h * 0.50, c.dx + w * 0.50, c.dy - h * 0.06)
      ..quadraticBezierTo(c.dx + w * 0.32, c.dy + h * 0.12, c.dx + w * 0.18, c.dy + h * 0.28)
      ..quadraticBezierTo(c.dx + w * 0.08, c.dy + h * 0.16, c.dx, c.dy + h * 0.36)
      // Left wing
      ..quadraticBezierTo(c.dx - w * 0.08, c.dy + h * 0.16, c.dx - w * 0.18, c.dy + h * 0.28)
      ..quadraticBezierTo(c.dx - w * 0.32, c.dy + h * 0.12, c.dx - w * 0.50, c.dy - h * 0.06)
      ..quadraticBezierTo(c.dx - w * 0.32, c.dy - h * 0.50, c.dx - w * 0.08, c.dy - h * 0.12)
      ..close();
    canvas.drawPath(
      p,
      Paint()..color = color ?? const Color(0xFF2B1810).withValues(alpha: 0.90),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Tiny smiling jack-o'-lantern for card bottom-right corner.
class CornerMiniPumpkin extends StatelessWidget {
  const CornerMiniPumpkin({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CornerPumpkinPainter()),
    );
  }
}

class _CornerPumpkinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 2);
    final r = size.width * 0.40;
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 2.0, height: r * 1.5),
      Paint()..color = const Color(0xFFFF8C3B),
    );
    canvas.drawLine(
      c.translate(0, -r * 0.7),
      c.translate(1.5, -r * 1.05),
      Paint()
        ..color = const Color(0xFF7CA66A)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    final f = Paint()..color = const Color(0xFF2B1810);
    canvas.drawCircle(c.translate(-r * 0.32, -r * 0.12), 1.6, f);
    canvas.drawCircle(c.translate(r * 0.32, -r * 0.12), 1.6, f);
    canvas.drawArc(
      Rect.fromCenter(center: c.translate(0, r * 0.12), width: r * 0.9, height: r * 0.55),
      0.15,
      2.84,
      false,
      Paint()
        ..color = const Color(0xFF2B1810)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pumpkin with glowing heart cutout for Expecting Mom card.
class HeartPumpkinPainter extends CustomPainter {
  const HeartPumpkinPainter({required this.selected});

  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 2);
    final r = size.width * 0.42;

    if (selected) {
      canvas.drawCircle(
        c,
        r * 1.25,
        Paint()..color = const Color(0xFFFF8A3D).withValues(alpha: 0.20),
      );
    }
    // Stem
    canvas.drawLine(
      c.translate(0, -r * 0.75),
      c.translate(2, -r * 1.1),
      Paint()
        ..color = const Color(0xFF7CA66A)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    // Pumpkin body
    final fill = Paint()
      ..color = selected
          ? const Color(0xFFFF8F49)
          : const Color(0xFFFF8F49).withValues(alpha: 0.65);
    canvas.drawOval(Rect.fromCenter(center: c, width: r * 2.05, height: r * 1.55), fill);

    // Heart cutout
    final hr = r * 0.36;
    final heart = Path()
      ..moveTo(c.dx, c.dy + hr * 0.85)
      ..cubicTo(c.dx - hr * 1.4, c.dy - hr * 0.15, c.dx - hr * 0.7, c.dy - hr * 1.1, c.dx, c.dy - hr * 0.3)
      ..cubicTo(c.dx + hr * 0.7, c.dy - hr * 1.1, c.dx + hr * 1.4, c.dy - hr * 0.15, c.dx, c.dy + hr * 0.85);
    canvas.drawPath(heart, Paint()..color = const Color(0xFF2B1810));
  }

  @override
  bool shouldRepaint(HeartPumpkinPainter oldDelegate) =>
      oldDelegate.selected != selected;
}

/// Cute starry-eyed friendly ghost for New Mom card.
class StarryGhostPainter extends CustomPainter {
  const StarryGhostPainter({required this.selected});

  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.38;

    if (selected) {
      canvas.drawCircle(
        c,
        r * 1.3,
        Paint()..color = const Color(0xFFDDD1FA).withValues(alpha: 0.22),
      );
    }
    final ghost = Path()
      ..moveTo(c.dx - r * 0.82, c.dy + r * 0.85)
      ..lineTo(c.dx - r * 0.82, c.dy - r * 0.1)
      ..cubicTo(
        c.dx - r * 0.82,
        c.dy - r * 1.05,
        c.dx + r * 0.82,
        c.dy - r * 1.05,
        c.dx + r * 0.82,
        c.dy - r * 0.1,
      )
      ..lineTo(c.dx + r * 0.82, c.dy + r * 0.85)
      ..quadraticBezierTo(c.dx + r * 0.42, c.dy + r * 0.45, c.dx + r * 0.15, c.dy + r * 0.88)
      ..quadraticBezierTo(c.dx - r * 0.15, c.dy + r * 0.45, c.dx - r * 0.48, c.dy + r * 0.85)
      ..close();
    canvas.drawPath(
      ghost,
      Paint()
        ..color = selected
            ? const Color(0xFFFFF8F2)
            : const Color(0xFFFFF8F2).withValues(alpha: 0.72),
    );
    final eyePaint = Paint()..color = const Color(0xFF2B203D);
    canvas.drawCircle(c.translate(-r * 0.28, -r * 0.18), r * 0.13, eyePaint);
    canvas.drawCircle(c.translate(r * 0.28, -r * 0.18), r * 0.13, eyePaint);
    canvas.drawCircle(c.translate(0, r * 0.10), r * 0.11, eyePaint);
  }

  @override
  bool shouldRepaint(StarryGhostPainter oldDelegate) =>
      oldDelegate.selected != selected;
}

/// Tiny ghost + pumpkin icon for inside the Name input in Halloween mode.
class GhostPumpkinPrefixIcon extends StatelessWidget {
  const GhostPumpkinPrefixIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 28,
      child: CustomPaint(painter: _GhostPumpkinPrefixPainter()),
    );
  }
}

class _GhostPumpkinPrefixPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Mini ghost
    final g = Offset(size.width * 0.40, size.height * 0.50);
    final ghost = Path()
      ..moveTo(g.dx - 7, g.dy + 7)
      ..lineTo(g.dx - 7, g.dy - 1)
      ..cubicTo(g.dx - 7, g.dy - 10, g.dx + 7, g.dy - 10, g.dx + 7, g.dy - 1)
      ..lineTo(g.dx + 7, g.dy + 7)
      ..quadraticBezierTo(g.dx + 3, g.dy + 4, g.dx, g.dy + 7)
      ..quadraticBezierTo(g.dx - 3, g.dy + 4, g.dx - 7, g.dy + 7)
      ..close();
    canvas.drawPath(ghost, Paint()..color = const Color(0xFFFFF4E6));
    final eye = Paint()..color = const Color(0xFF2B203D);
    canvas.drawCircle(g.translate(-2.4, -2), 1.2, eye);
    canvas.drawCircle(g.translate(2.4, -2), 1.2, eye);

    // Mini pumpkin tucked beside ghost
    final p = Offset(size.width * 0.72, size.height * 0.65);
    canvas.drawOval(
      Rect.fromCenter(center: p, width: 11, height: 8.5),
      Paint()..color = const Color(0xFFFF8A3D),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
