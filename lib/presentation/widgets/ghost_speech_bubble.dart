import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/palette.dart';

/// Mode-aware speech/thought bubble:
/// - Halloween: One continuous organic puffy lavender cloud with an animated
///   double-ripple S-wave ghost tail flowing down toward the baby.
/// - Everyday: Clean warm paper bubble with a crisp pointer tail.
class GhostSpeechBubble extends StatefulWidget {
  const GhostSpeechBubble({
    super.key,
    required this.text,
    this.highlight = false,
  });

  final String text;
  final bool highlight;

  @override
  State<GhostSpeechBubble> createState() => _GhostSpeechBubbleState();
}

class _GhostSpeechBubbleState extends State<GhostSpeechBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isHalloween = palette.isHalloween;

    final bubbleColor = isHalloween
        ? const Color(0xFFFFF5EB)
        : palette.paper.withValues(alpha: 0.95);
    final textColor = isHalloween ? const Color(0xFF1F1926) : palette.ink;

    return AnimatedBuilder(
      animation: _floatController,
      builder: (_, child) {
        final t = _floatController.value;
        final dy = isHalloween ? -3.0 * Curves.easeInOutSine.transform(t) : 0.0;
        return Transform.translate(
          offset: Offset(0, dy),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 360),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (c, anim) => ScaleTransition(
              scale: Tween<double>(begin: 0.45, end: 1.0).animate(anim),
              alignment: Alignment.bottomCenter,
              child: FadeTransition(opacity: anim, child: c),
            ),
            child: isHalloween
                ? CustomPaint(
                    key: ValueKey('${widget.text}_halloween'),
                    painter: _OrganicGhostBubblePainter(
                      color: bubbleColor,
                      wavePhase: t,
                      borderColor: widget.highlight
                          ? palette.accent
                          : const Color(0xFFFFB469),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 22, 26, 54),
                      child: Text(
                        '"${widget.text}"',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.8,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                          height: 1.35,
                        ),
                      ),
                    ),
                  )
                : child!,
          ),
        );
      },
      child: Column(
        key: ValueKey('${widget.text}_everyday'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(22),
              border: widget.highlight
                  ? Border.all(color: palette.accent, width: 2)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              '"${widget.text}"',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.8,
                fontWeight: FontWeight.w800,
                color: textColor,
                height: 1.35,
              ),
            ),
          ),
          CustomPaint(
            size: const Size(16, 8),
            painter: _TriangleTailPainter(color: bubbleColor),
          ),
        ],
      ),
    );
  }
}

/// Draws ONE seamless organic cloud + animated double-ripple ghost wisp tail.
class _OrganicGhostBubblePainter extends CustomPainter {
  const _OrganicGhostBubblePainter({
    required this.color,
    required this.wavePhase,
    this.borderColor,
  });

  final Color color;
  final double wavePhase;
  final Color? borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final bodyH = size.height - 34;
    final h = size.height;
    final sway = math.sin(wavePhase * math.pi) * 3.0;
    final cx = w * 0.49;

    final path = Path()
      // Top-center of puffy cloud
      ..moveTo(w * 0.50, 0)
      // Top-right & bottom-right organic curves
      ..cubicTo(w * 0.86, 0, w, bodyH * 0.18, w, bodyH * 0.50)
      ..cubicTo(w, bodyH * 0.84, w * 0.84, bodyH, w * 0.58, bodyH)
      // Clean zig-zag ghost tail (right edge going down)
      ..lineTo(cx + 12, bodyH)
      ..lineTo(cx + 2 + sway * 0.4, bodyH + 11)
      ..lineTo(cx + 10 + sway * 0.7, bodyH + 19)
      ..lineTo(cx - 2 + sway, h)
      // Clean zig-zag ghost tail (left edge going back up)
      ..lineTo(cx - 1 + sway * 0.7, bodyH + 21)
      ..lineTo(cx - 9 + sway * 0.4, bodyH + 13)
      ..lineTo(cx - 4, bodyH)
      // Bottom-left & top-left organic curves
      ..cubicTo(w * 0.14, bodyH, 0, bodyH * 0.84, 0, bodyH * 0.50)
      ..cubicTo(0, bodyH * 0.18, w * 0.14, 0, w * 0.50, 0)
      ..close();

    canvas.drawShadow(path, const Color(0xFFFF9A4A), 12, false);
    canvas.drawPath(path, Paint()..color = color);

    if (borderColor != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = borderColor!.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }
  }

  @override
  bool shouldRepaint(_OrganicGhostBubblePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.wavePhase != wavePhase ||
      oldDelegate.borderColor != borderColor;
}

class _TriangleTailPainter extends CustomPainter {
  const _TriangleTailPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TriangleTailPainter oldDelegate) =>
      oldDelegate.color != color;
}
