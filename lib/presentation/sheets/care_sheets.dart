import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/palette.dart';
import '../../domain/models/app_state.dart';
import '../../domain/models/care_models.dart';
import '../widgets/halloween_stickers.dart';
import '../widgets/spring_tap.dart';

/// Sheet 1: Daily Care & Meds (Everyday) / Potions (Halloween)
/// Features: Animated Wave+Bubble Water Glass with visual drop row & Edit Goal,
/// plus 2-Column Visual Pill/Capsule Cards.
class PotionsSheet {
  static Future<void> show(
    BuildContext context,
    AppState state, {
    required VoidCallback onCelebrate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PotionsContent(state: state, onCelebrate: onCelebrate),
    );
  }
}

class _PotionsContent extends StatefulWidget {
  const _PotionsContent({required this.state, required this.onCelebrate});

  final AppState state;
  final VoidCallback onCelebrate;

  @override
  State<_PotionsContent> createState() => _PotionsContentState();
}

class _PotionsContentState extends State<_PotionsContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _editWaterGoal(AppPalette palette, AppState state) async {
    int tempGoal = state.waterGoal;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: palette.paper,
          title: Text(
            'Daily Water Goal',
            style: TextStyle(color: palette.ink, fontWeight: FontWeight.w800),
          ),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: tempGoal > 4
                    ? () => setDialogState(() => tempGoal--)
                    : null,
                icon: Icon(Icons.remove_circle_outline, color: palette.accent),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$tempGoal Glasses',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: tempGoal < 16
                    ? () => setDialogState(() => tempGoal++)
                    : null,
                icon: Icon(Icons.add_circle_outline, color: palette.accent),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: palette.inkSoft)),
            ),
            ElevatedButton(
              onPressed: () async {
                await state.setWaterGoal(tempGoal);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: palette.accentText,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  IconData _timeIcon(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('am') || lower.contains('9')) {
      return Icons.wb_sunny_rounded;
    }
    if (lower.contains('2') || lower.contains('pm')) {
      return Icons.wb_twilight_rounded;
    }
    return Icons.nights_stay_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final state = widget.state;
    final isHalloween = palette.isHalloween;
    final fillRatio = (state.waterCount / state.waterGoal).clamp(0.0, 1.0);

    final sheetTitle = isHalloween ? 'Potions' : 'Care & Meds';
    final waterTitle = isHalloween ? 'Moonlight Elixir' : 'Water Intake';
    final medsTitle = isHalloween ? 'Power Potions' : "Today's Vitamins";

    return _SheetShell(
      palette: palette,
      title: sheetTitle,
      subtitle: isHalloween
          ? 'Tap the glass to sip or tap a potion card'
          : 'Tap the glass to sip or tap a vitamin card',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Water Card with Top-Right Edit & Visual Drops ──────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.paperRaised,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppPalette.needWater.withValues(alpha: 0.28),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    SpringTap(
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await state.addWaterGlass();
                        if (mounted) setState(() {});
                        widget.onCelebrate();
                      },
                      child: _AnimatedWaterGlass(
                        fillRatio: fillRatio,
                        waveAnimation: _waveController,
                        borderColor: palette.inkSoft.withValues(alpha: 0.4),
                        waterColor: AppPalette.needWater,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            waterTitle,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: palette.inkSoft,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${state.waterCount} / ${state.waterGoal} Glasses',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Visual filled vs unfilled water drops
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: List.generate(state.waterGoal, (i) {
                              final filled = i < state.waterCount;
                              return Icon(
                                filled
                                    ? Icons.water_drop_rounded
                                    : Icons.water_drop_outlined,
                                size: 17,
                                color: filled
                                    ? AppPalette.needWater
                                    : palette.inkSoft.withValues(alpha: 0.35),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: SpringTap(
                    onTap: () => _editWaterGoal(palette, state),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: palette.paper,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.edit_rounded,
                        size: 14,
                        color: palette.inkSoft,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Text(
            medsTitle,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: palette.inkSoft,
            ),
          ),
          const SizedBox(height: 10),

          // ── 2-Column Visual Pill / Capsule Cards ───────────────────────
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.potions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (_, index) {
              final med = state.potions[index];
              final isCapsule = index % 2 == 0;
              final pillColor = isCapsule
                  ? const Color(0xFFF4B942) // Golden-yellow softgel
                  : const Color(0xFFF0758A); // Coral-pink tablet

              return SpringTap(
                pressedScale: 0.97,
                onTap: () async {
                  HapticFeedback.lightImpact();
                  await state.togglePotion(med.id);
                  if (mounted) setState(() {});
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: med.takenToday
                          ? [
                              Color.lerp(palette.paper, pillColor, 0.16)!,
                              Color.lerp(palette.paper, pillColor, 0.24)!,
                            ]
                          : [
                              palette.paperRaised,
                              palette.paperRaised,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: med.takenToday
                          ? pillColor
                          : palette.inkSoft.withValues(alpha: 0.14),
                      width: 1.5,
                    ),
                    boxShadow: med.takenToday
                        ? [
                            BoxShadow(
                              color: pillColor.withValues(alpha: 0.20),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: palette.paper.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _timeIcon(med.timeLabel),
                                  size: 11,
                                  color: pillColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  med.timeLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: palette.inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: med.takenToday
                                  ? pillColor
                                  : Colors.transparent,
                              border: Border.all(
                                color: med.takenToday
                                    ? pillColor
                                    : palette.inkSoft.withValues(alpha: 0.30),
                                width: 1.6,
                              ),
                            ),
                            child: med.takenToday
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ],
                      ),
                      Center(
                        child: SizedBox(
                          width: 42,
                          height: 42,
                          child: CustomPaint(
                            painter: _PillIllustrationPainter(
                              isCapsule: isCapsule,
                              color: pillColor,
                              filled: med.takenToday,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        med.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PillIllustrationPainter extends CustomPainter {
  const _PillIllustrationPainter({
    required this.isCapsule,
    required this.color,
    required this.filled,
  });

  final bool isCapsule;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = filled ? color : color.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    if (isCapsule) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-math.pi / 5);
      final rect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, -9, 36, 18),
        const Radius.circular(9),
      );
      canvas.drawRRect(rect, paint);
      canvas.drawRRect(rect, stroke);
      // Softgel highlight sheen
      canvas.drawLine(
        const Offset(-9, -4),
        const Offset(5, -4),
        Paint()
          ..color = Colors.white.withValues(alpha: filled ? 0.65 : 0.4)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    } else {
      // Cute round tablet
      canvas.drawCircle(center, 16, paint);
      canvas.drawCircle(center, 16, stroke);
      canvas.drawLine(
        Offset(center.dx - 8, center.dy),
        Offset(center.dx + 8, center.dy),
        Paint()
          ..color = filled
              ? Colors.white.withValues(alpha: 0.65)
              : color.withValues(alpha: 0.55)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_PillIllustrationPainter oldDelegate) =>
      oldDelegate.filled != filled || oldDelegate.color != color;
}

class _AnimatedWaterGlass extends StatelessWidget {
  const _AnimatedWaterGlass({
    required this.fillRatio,
    required this.waveAnimation,
    required this.borderColor,
    required this.waterColor,
  });

  final double fillRatio;
  final Animation<double> waveAnimation;
  final Color borderColor;
  final Color waterColor;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: fillRatio),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (_, animatedFill, _) {
        return AnimatedBuilder(
          animation: waveAnimation,
          builder: (_, _) {
            return SizedBox(
              width: 96,
              height: 120,
              child: CustomPaint(
                painter: _WaterGlassPainter(
                  fill: animatedFill,
                  phase: waveAnimation.value * 2 * math.pi,
                  borderColor: borderColor,
                  waterColor: waterColor,
                ),
                child: Center(
                  child: Icon(
                    Icons.add_rounded,
                    color: animatedFill > 0.45 ? Colors.white : waterColor,
                    size: 28,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _WaterGlassPainter extends CustomPainter {
  const _WaterGlassPainter({
    required this.fill,
    required this.phase,
    required this.borderColor,
    required this.waterColor,
  });

  final double fill;
  final double phase;
  final Color borderColor;
  final Color waterColor;

  @override
  void paint(Canvas canvas, Size size) {
    final glassPath = Path()
      ..moveTo(6, 4)
      ..lineTo(size.width - 6, 4)
      ..lineTo(size.width - 13, size.height - 6)
      ..quadraticBezierTo(
        size.width / 2,
        size.height,
        13,
        size.height - 6,
      )
      ..close();

    canvas.save();
    canvas.clipPath(glassPath);

    if (fill > 0.01) {
      final topY = size.height - 6 - (size.height - 16) * fill;
      final wavePath = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width; x += 2) {
        final y = topY + math.sin((x / size.width) * 2 * math.pi + phase) * 3.0;
        wavePath.lineTo(x, y);
      }
      wavePath
        ..lineTo(size.width, size.height)
        ..close();

      canvas.drawPath(
        wavePath,
        Paint()..color = waterColor.withValues(alpha: 0.85),
      );

      // Cute rising bubbles inside water
      final bubblePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.45);
      final b1Y = size.height - 14 - ((phase / (2 * math.pi)) * 22);
      if (b1Y > topY + 6) {
        canvas.drawCircle(Offset(size.width * 0.36, b1Y), 2.5, bubblePaint);
      }
      final b2Y = size.height - 20 - (((phase + 2) / (2 * math.pi)) * 18);
      if (b2Y > topY + 8) {
        canvas.drawCircle(Offset(size.width * 0.62, b2Y), 1.8, bubblePaint);
      }
    }
    canvas.restore();

    canvas.drawPath(
      glassPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_WaterGlassPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.phase != phase;
}

/// Sheet 2: Centered Glowing Ripple Kick Counter + 10-Kick Goal Track.
class TrickOrKickSheet {
  static Future<void> show(
    BuildContext context,
    AppState state, {
    required VoidCallback onCelebrate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _TrickOrKickContent(state: state, onCelebrate: onCelebrate),
    );
  }
}

class _TrickOrKickContent extends StatefulWidget {
  const _TrickOrKickContent({required this.state, required this.onCelebrate});

  final AppState state;
  final VoidCallback onCelebrate;

  @override
  State<_TrickOrKickContent> createState() => _TrickOrKickContentState();
}

class _TrickOrKickContentState extends State<_TrickOrKickContent>
    with SingleTickerProviderStateMixin {
  bool _sparkle = false;
  late final AnimationController _rippleController;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  String _lastFeltLabel(DateTime? dt) {
    if (dt == null) return 'Not yet';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return _formatTime(dt);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final state = widget.state;
    final isHalloween = palette.isHalloween;

    final title = state.isNewMom
        ? 'Playful Boop'
        : (isHalloween ? 'Trick or Kick' : 'Baby Kicks');

    final glowColor = isHalloween
        ? const Color(0xFFFF7A3D)
        : const Color(0xFFF0758A);

    return _SheetShell(
      palette: palette,
      title: title,
      subtitle: 'Tap every time ${state.babyDisplayName} moves',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Top Stats Row with Progressive Count Animation ─────────────
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: palette.paperRaised,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isNewMom ? "Today's Boops" : "Today's Kicks",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            switchInCurve: Curves.easeOutBack,
                            transitionBuilder: (child, anim) => SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.35),
                                end: Offset.zero,
                              ).animate(anim),
                              child: FadeTransition(opacity: anim, child: child),
                            ),
                            child: Text(
                              '${state.kickCount}',
                              key: ValueKey(state.kickCount),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: palette.ink,
                              ),
                            ),
                          ),
                          Text(
                            state.isNewMom ? ' Boops' : ' Kicks',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatPillBox(
                  palette: palette,
                  label: 'Last Felt',
                  value: _lastFeltLabel(state.lastKickTime),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Centered Glowing Progressive Ripple Pad ────────────────────
          Center(
            child: SpringTap(
              pressedScale: 0.94,
              onTap: () async {
                HapticFeedback.lightImpact();
                _rippleController.forward(from: 0);
                await state.recordKick();
                widget.onCelebrate();
                if (!mounted) return;
                setState(() => _sparkle = true);
                await Future.delayed(const Duration(milliseconds: 450));
                if (mounted) setState(() => _sparkle = false);
              },
              child: SizedBox(
                width: 196,
                height: 196,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Progressive expanding outer wave on tap
                    AnimatedBuilder(
                      animation: _rippleController,
                      builder: (_, _) {
                        final t = Curves.easeOutCubic.transform(
                          _rippleController.value,
                        );
                        final size = 140.0 + 58.0 * t;
                        final alpha = (1.0 - t) * 0.5;
                        return Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: glowColor.withValues(alpha: alpha),
                              width: 2.5,
                            ),
                          ),
                        );
                      },
                    ),
                    // Subtle resting halo ring
                    Container(
                      width: 162,
                      height: 162,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: glowColor.withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                      ),
                    ),
                    // Core glowing tap pad
                    AnimatedScale(
                      scale: _sparkle ? 1.06 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 136,
                        height: 136,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              glowColor.withValues(alpha: 0.34),
                              glowColor.withValues(alpha: 0.14),
                            ],
                          ),
                          border: Border.all(
                            color: glowColor,
                            width: _sparkle ? 3 : 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: glowColor.withValues(
                                alpha: _sparkle ? 0.42 : 0.2,
                              ),
                              blurRadius: _sparkle ? 28 : 16,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: CustomPaint(
                                painter: _KickPadVectorPainter(
                                  isHalloween: isHalloween,
                                  color: glowColor,
                                  active: _sparkle,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _sparkle ? '+1' : 'TAP',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                                color: glowColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom Mini Timeline Pills (no milestone box, no emojis) ───
          if (state.recentKicks.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: state.recentKicks.map((dt) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: palette.paperRaised,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    _formatTime(dt),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: palette.inkSoft,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _KickPadVectorPainter extends CustomPainter {
  const _KickPadVectorPainter({
    required this.isHalloween,
    required this.color,
    required this.active,
  });

  final bool isHalloween;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color.withValues(alpha: active ? 1.0 : 0.85);
    final cx = size.width / 2;
    final cy = size.height / 2;

    if (isHalloween) {
      // Minimal cozy pumpkin vector
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - 7, cy + 3), width: 18, height: 26),
        Paint()..color = color.withValues(alpha: 0.7),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + 7, cy + 3), width: 18, height: 26),
        Paint()..color = color.withValues(alpha: 0.7),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy + 3), width: 18, height: 28),
        fill,
      );
      // Stem
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy - 13), width: 5, height: 8),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF6E9A5B),
      );
    } else {
      // Soft twin baby footprints vector
      canvas.save();
      canvas.translate(cx - 8, cy + 2);
      canvas.rotate(-0.18);
      canvas.drawOval(const Rect.fromLTWH(-6, -9, 12, 19), fill);
      canvas.drawCircle(const Offset(-4, -13), 2.2, fill);
      canvas.drawCircle(const Offset(0, -14.5), 2.4, fill);
      canvas.drawCircle(const Offset(4, -12.5), 2.0, fill);
      canvas.restore();

      canvas.save();
      canvas.translate(cx + 9, cy - 1);
      canvas.rotate(0.18);
      canvas.drawOval(const Rect.fromLTWH(-6, -9, 12, 19), fill);
      canvas.drawCircle(const Offset(-4, -12.5), 2.0, fill);
      canvas.drawCircle(const Offset(0, -14.5), 2.4, fill);
      canvas.drawCircle(const Offset(4, -13), 2.2, fill);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_KickPadVectorPainter oldDelegate) =>
      oldDelegate.active != active ||
      oldDelegate.isHalloween != isHalloween ||
      oldDelegate.color != color;
}

class _StatPillBox extends StatelessWidget {
  const _StatPillBox({
    required this.palette,
    required this.label,
    required this.value,
  });

  final AppPalette palette;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.paperRaised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: palette.inkSoft,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sheet 3: 2-Step Visual Mood & Craving Selector.
class MoodCravingSheet {
  static Future<void> show(
    BuildContext context,
    AppState state, {
    required VoidCallback onCelebrate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _MoodCravingContent(state: state, onCelebrate: onCelebrate),
    );
  }
}

class _MoodCravingContent extends StatefulWidget {
  const _MoodCravingContent({required this.state, required this.onCelebrate});

  final AppState state;
  final VoidCallback onCelebrate;

  @override
  State<_MoodCravingContent> createState() => _MoodCravingContentState();
}

class _MoodCravingContentState extends State<_MoodCravingContent> {
  BabyMood? _selectedMood;
  String _selectedCraving = '';

  static const List<String> _cravingChips = [
    'Sweet',
    'Spicy',
    'Sour',
    'Salty',
  ];

  @override
  void initState() {
    super.initState();
    _selectedMood = widget.state.currentMood ?? BabyMood.happy;
    _selectedCraving = widget.state.cravingText;
  }

  Color _moodColor(BabyMood mood) => switch (mood) {
    BabyMood.happy => const Color(0xFFF4B942),
    BabyMood.tired => AppPalette.needRest,
    BabyMood.nauseous => AppPalette.needBrain,
    BabyMood.backache => const Color(0xFFF0758A),
    BabyMood.hungry => const Color(0xFFF2A45A),
    BabyMood.emotional => const Color(0xFFE07A96),
  };

  Color _cravingColor(String label) => switch (label) {
    'Sweet' => const Color(0xFFF0758A),
    'Spicy' => const Color(0xFFE05D44),
    'Sour' => const Color(0xFFE6B83A),
    _ => const Color(0xFFD99B52),
  };

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final state = widget.state;
    final isHalloween = palette.isHalloween;

    return _SheetShell(
      palette: palette,
      title: 'How are you feeling, ${state.momDisplayName}?',
      subtitle: 'Pick a mood & optional craving in 2 taps',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.22,
            children: BabyMood.values.map((mood) {
              final selected = _selectedMood == mood;
              final tint = _moodColor(mood);
              return SpringTap(
                onTap: () => setState(() => _selectedMood = mood),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: selected
                        ? tint.withValues(alpha: 0.16)
                        : palette.paperRaised,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? tint : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 30,
                        height: 30,
                        child: CustomPaint(
                          painter: _MoodVectorPainter(
                            mood: mood,
                            color: tint,
                            selected: selected,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        mood.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            isHalloween ? 'Any Little Monster Cravings?' : 'Any Cravings?',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: palette.inkSoft,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: _cravingChips.map((label) {
              final active = _selectedCraving == label;
              final tint = _cravingColor(label);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: SpringTap(
                    onTap: () => setState(() {
                      _selectedCraving = active ? '' : label;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: active
                            ? tint.withValues(alpha: 0.16)
                            : palette.paperRaised,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: active ? tint : Colors.transparent,
                          width: 1.8,
                        ),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CustomPaint(
                              painter: _CravingVectorPainter(
                                label: label,
                                color: tint,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SpringTap(
            onTap: () async {
              HapticFeedback.lightImpact();
              await state.setMoodAndCraving(_selectedMood, _selectedCraving);
              widget.onCelebrate();
              if (context.mounted) Navigator.pop(context);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                'Tell ${state.babyDisplayName}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: palette.accentText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodVectorPainter extends CustomPainter {
  const _MoodVectorPainter({
    required this.mood,
    required this.color,
    required this.selected,
  });

  final BabyMood mood;
  final Color color;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final fill = Paint()..color = color.withValues(alpha: selected ? 1.0 : 0.8);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    switch (mood) {
      case BabyMood.happy:
        // Glowing 4-point star
        final p = Path()
          ..moveTo(c.dx, c.dy - 12)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + 12, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + 12)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - 12, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - 12)
          ..close();
        canvas.drawPath(p, fill);
      case BabyMood.tired:
        // Soft crescent moon
        final outer = Path()..addOval(Rect.fromCircle(center: c, radius: 11));
        final inner = Path()
          ..addOval(Rect.fromCircle(center: c + const Offset(5, -3), radius: 9));
        canvas.drawPath(
          Path.combine(PathOperation.difference, outer, inner),
          fill,
        );
      case BabyMood.nauseous:
        // Gentle mint wave
        final wave = Path()
          ..moveTo(c.dx - 11, c.dy)
          ..quadraticBezierTo(c.dx - 5, c.dy - 7, c.dx, c.dy)
          ..quadraticBezierTo(c.dx + 5, c.dy + 7, c.dx + 11, c.dy);
        canvas.drawPath(wave, stroke);
        canvas.drawPath(
          wave.shift(const Offset(0, 5)),
          stroke..color = color.withValues(alpha: 0.45),
        );
      case BabyMood.backache:
        // Soft lightning / stretch bolt
        final bolt = Path()
          ..moveTo(c.dx + 2, c.dy - 11)
          ..lineTo(c.dx - 5, c.dy + 1)
          ..lineTo(c.dx + 1, c.dy + 1)
          ..lineTo(c.dx - 2, c.dy + 11)
          ..lineTo(c.dx + 6, c.dy - 1)
          ..lineTo(c.dx, c.dy - 1)
          ..close();
        canvas.drawPath(bolt, fill);
      case BabyMood.hungry:
        // Cozy bowl + steam
        canvas.drawArc(
          Rect.fromCenter(center: c + const Offset(0, 2), width: 22, height: 18),
          0,
          math.pi,
          true,
          fill,
        );
        canvas.drawLine(c + const Offset(-4, -3), c + const Offset(-4, -9), stroke);
        canvas.drawLine(c + const Offset(4, -3), c + const Offset(4, -9), stroke);
      case BabyMood.emotional:
        // Soft heart
        const r = 10.0;
        final heart = Path()
          ..moveTo(c.dx, c.dy + r * 0.75)
          ..cubicTo(
            c.dx - r * 1.35,
            c.dy - r * 0.15,
            c.dx - r * 0.65,
            c.dy - r * 1.1,
            c.dx,
            c.dy - r * 0.3,
          )
          ..cubicTo(
            c.dx + r * 0.65,
            c.dy - r * 1.1,
            c.dx + r * 1.35,
            c.dy - r * 0.15,
            c.dx,
            c.dy + r * 0.75,
          );
        canvas.drawPath(heart, fill);
    }
  }

  @override
  bool shouldRepaint(_MoodVectorPainter oldDelegate) =>
      oldDelegate.selected != selected || oldDelegate.mood != mood;
}

class _CravingVectorPainter extends CustomPainter {
  const _CravingVectorPainter({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final fill = Paint()..color = color;
    switch (label) {
      case 'Sweet':
        // Cupcake dome + base
        canvas.drawArc(
          Rect.fromCenter(center: c + const Offset(0, 1), width: 18, height: 14),
          math.pi,
          math.pi,
          true,
          fill,
        );
        final base = Path()
          ..moveTo(c.dx - 7, c.dy + 2)
          ..lineTo(c.dx + 7, c.dy + 2)
          ..lineTo(c.dx + 5, c.dy + 10)
          ..lineTo(c.dx - 5, c.dy + 10)
          ..close();
        canvas.drawPath(base, Paint()..color = color.withValues(alpha: 0.6));
      case 'Spicy':
        // Curved chili
        final chili = Path()
          ..moveTo(c.dx + 5, c.dy - 7)
          ..quadraticBezierTo(c.dx + 7, c.dy + 6, c.dx - 6, c.dy + 8)
          ..quadraticBezierTo(c.dx, c.dy + 2, c.dx + 1, c.dy - 7)
          ..close();
        canvas.drawPath(chili, fill);
      case 'Sour':
        // Lemon oval
        canvas.drawOval(
          Rect.fromCenter(center: c, width: 18, height: 13),
          fill,
        );
      default:
        // Salty pretzel ring
        final stroke = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6;
        canvas.drawCircle(c + const Offset(-4, 0), 5, stroke);
        canvas.drawCircle(c + const Offset(4, 0), 5, stroke);
    }
  }

  @override
  bool shouldRepaint(_CravingVectorPainter oldDelegate) =>
      oldDelegate.label != label || oldDelegate.color != color;
}

/// Bonus Sheet: Visual Weekly Growth / Milestone Card (opened by tapping Top Pill).
class GrowthSheet {
  static Future<void> show(BuildContext context, AppState state) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final palette = AppPalette.of(ctx);
          final growth = state.currentGrowth;
          final weekProgress = state.isNewMom
              ? (state.babyAgeMonths / 24).clamp(0.05, 1.0)
              : ((state.currentWeek - 4) / 36).clamp(0.05, 1.0);

          return _SheetShell(
            palette: palette,
            title: state.isNewMom
                ? '${state.babyDisplayName} • ${growth.sizeLabel}'
                : 'Week ${state.currentWeek} • ${growth.title}',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Visual Hero Milestone Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        palette.paperRaised,
                        Color.lerp(
                          palette.paperRaised,
                          palette.accent,
                          palette.isHalloween ? 0.22 : 0.10,
                        )!,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: palette.paper,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            state.isNewMom
                                ? Icons.auto_awesome_rounded
                                : Icons.spa_rounded,
                            size: 26,
                            color: palette.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              growth.sizeLabel,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: palette.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: LinearProgressIndicator(
                                value: weekProgress,
                                minHeight: 7,
                                backgroundColor: palette.paper,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  palette.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              state.isNewMom
                                  ? '${state.babyAgeMonths} / 24 Months'
                                  : 'Week ${state.currentWeek} / 40',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: palette.paperRaised,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '"${growth.babyNote}"',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Modern 3-Dot Nursery Menu Sheet: Room Switcher, Demo Mode, Supplements & Reset.
class EditScheduleSheet {
  static Future<void> show(BuildContext context, AppState state) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditScheduleContent(state: state),
    );
  }
}

class _EditScheduleContent extends StatefulWidget {
  const _EditScheduleContent({required this.state});

  final AppState state;

  @override
  State<_EditScheduleContent> createState() => _EditScheduleContentState();
}

class _EditScheduleContentState extends State<_EditScheduleContent> {
  final _nameCtrl = TextEditingController();
  final _timeCtrl = TextEditingController(text: '8:00 PM');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final state = widget.state;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: _SheetShell(
        palette: palette,
        title: 'Nursery Menu',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Room Switcher Strip
            Text(
              'Nursery Room',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: palette.inkSoft,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(3, (i) {
                final selected = state.roomIndex == i;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                    child: SpringTap(
                      onTap: () {
                        while (state.roomIndex != i) {
                          state.cycleRoom();
                        }
                        setState(() {});
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? palette.accent
                              : palette.paperRaised,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Room ${i + 1}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? palette.accentText
                                : palette.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // Add Supplement Row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _nameCtrl,
                    style: TextStyle(color: palette.ink, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Add supplement...',
                      hintStyle: TextStyle(color: palette.inkSoft),
                      filled: true,
                      fillColor: palette.paperRaised,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _timeCtrl,
                    style: TextStyle(color: palette.ink, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Time',
                      hintStyle: TextStyle(color: palette.inkSoft),
                      filled: true,
                      fillColor: palette.paperRaised,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SpringTap(
                  onTap: () async {
                    if (_nameCtrl.text.trim().isEmpty) return;
                    await state.addPotion(_nameCtrl.text, _timeCtrl.text);
                    _nameCtrl.clear();
                    if (mounted) setState(() {});
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: palette.accentText,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Supplement Pills
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.potions.map((m) {
                return Container(
                  padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
                  decoration: BoxDecoration(
                    color: palette.paperRaised,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${m.name} • ${m.timeLabel}',
                        style: TextStyle(
                          color: palette.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (state.potions.length > 1) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () async {
                            await state.removePotion(m.id);
                            if (mounted) setState(() {});
                          },
                          child: Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: palette.inkSoft,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            SpringTap(
              onTap: () => _showNvidiaKeyDialog(context, state, palette),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: palette.paperRaised,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: state.hasNvidiaApiKey
                          ? palette.accent
                          : palette.inkSoft,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.hasNvidiaApiKey
                            ? 'NVIDIA AI Thoughts: Connected'
                            : 'Setup NVIDIA API Key (AI Thoughts)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: palette.inkSoft,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              AppConstants.disclaimer,
              style: TextStyle(fontSize: 11, color: palette.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetShell extends StatelessWidget {
  const _SheetShell({
    required this.palette,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final AppPalette palette;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: Container(
        decoration: BoxDecoration(
          color: palette.paper,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: palette.isHalloween
              ? Border(
                  top: BorderSide(
                    color: const Color(0xFFFFA85C).withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                )
              : null,
        ),
        child: Stack(
          children: [
            if (palette.isHalloween) ...[
              const Positioned(
                top: 0,
                left: 0,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CustomPaint(
                    painter: SpiderWebCornerPainter(topLeft: true),
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 18,
                child: MiniBatBadge(
                  size: 20,
                  color: const Color(0xFFFFB469).withValues(alpha: 0.7),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: palette.inkSoft.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: palette.ink,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 12.5, color: palette.inkSoft),
                    ),
                  ],
                  const SizedBox(height: 14),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showNvidiaKeyDialog(
  BuildContext context,
  AppState state,
  AppPalette palette,
) async {
  final keyCtrl = TextEditingController(text: state.nvidiaApiKey);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: palette.paper,
      title: Text(
        'NVIDIA AI Thoughts',
        style: TextStyle(
          color: palette.ink,
          fontWeight: FontWeight.w800,
          fontSize: 18,
        ),
      ),
      content: TextField(
        controller: keyCtrl,
        obscureText: true,
        style: TextStyle(color: palette.ink, fontSize: 13.5),
        decoration: InputDecoration(
          hintText: 'nvapi-...',
          hintStyle: TextStyle(color: palette.inkSoft),
          filled: true,
          fillColor: palette.paperRaised,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        if (state.hasNvidiaApiKey)
          TextButton(
            onPressed: () async {
              await state.saveNvidiaApiKey('');
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text('Clear', style: TextStyle(color: palette.inkSoft)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: TextStyle(color: palette.inkSoft)),
        ),
        ElevatedButton(
          onPressed: () async {
            await state.saveNvidiaApiKey(keyCtrl.text);
            if (ctx.mounted) Navigator.pop(ctx);
            if (state.hasNvidiaApiKey) {
              await state.refreshAiThought();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: palette.accent,
            foregroundColor: palette.accentText,
          ),
          child: const Text('Save & Test'),
        ),
      ],
    ),
  );
}
