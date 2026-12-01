import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/palette.dart';
import '../../domain/models/app_state.dart';
import '../../domain/models/care_models.dart';
import '../sheets/care_sheets.dart';
import '../widgets/ghost_speech_bubble.dart';
import '../widgets/halloween_stickers.dart';
import '../widgets/nursery_stage.dart';
import '../widgets/spring_tap.dart';

/// Main Home Hub — Cozy Nursery Room Stage with smooth animated speech bubble
/// + custom vector reaction icons floating above the baby, and 3 dock cards.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen>
    with TickerProviderStateMixin {
  late AnimationController _hopController;
  late Animation<double> _hopAnimation;
  late AnimationController _wiggleController;
  late Animation<double> _wiggleAnimation;
  late AnimationController _reactionController;
  late Animation<double> _reactionProgress;
  bool _showSparkle = false;
  Timer? _sparkleTimer;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);

    _hopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _hopAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: -18,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -18,
          end: 0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_hopController);

    _wiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _wiggleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.07), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -0.07, end: 0.07), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 0.07, end: -0.03), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.03, end: 0.0), weight: 20),
    ]).animate(
      CurvedAnimation(parent: _wiggleController, curve: Curves.easeInOut),
    );

    _reactionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _reactionProgress = CurvedAnimation(
      parent: _reactionController,
      curve: Curves.easeOutCubic,
    );
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _sparkleTimer?.cancel();
    widget.state.removeListener(_onStateChanged);
    _hopController.dispose();
    _wiggleController.dispose();
    _reactionController.dispose();
    super.dispose();
  }

  Future<void> _celebrateBaby() async {
    if (!mounted) return;
    _sparkleTimer?.cancel();
    setState(() => _showSparkle = true);
    _sparkleTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showSparkle = false);
    });
    _reactionController.forward(from: 0);
    await Future.wait([
      _hopController.forward(from: 0),
      _wiggleController.forward(from: 0),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final state = widget.state;
    final isHalloween = palette.isHalloween;
    final charState = state.characterState;

    final careLabel = isHalloween ? 'Potions' : 'Care & Meds';
    final kickLabel = state.isNewMom
        ? 'Boop'
        : (isHalloween ? 'Trick or Kick' : 'Baby Kicks');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Column(
        children: [
          // ── Center Stage (Nursery Room + Smooth Expanding Speech Bubble) ─
          Expanded(
            child: GestureDetector(
              onTap: _celebrateBaby,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stageHeight = constraints.maxHeight;
                  final avatarSize = (stageHeight * 0.44).clamp(145.0, 200.0);
                  final babyBottom = switch (state.roomIndex % 3) {
                    0 => stageHeight * 0.13,
                    1 => stageHeight * 0.04,
                    _ => stageHeight * 0.06,
                  };

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      NurseryStage(
                        need: state.activePoseNeed,
                        tone: state.babyTone,
                        height: stageHeight,
                        avatarSize: avatarSize,
                        hopAnimation: _hopAnimation,
                        wiggleAnimation: _wiggleAnimation,
                        roomIndex: state.roomIndex,
                        showSparkle:
                            _showSparkle ||
                            (state.medsTotalCount > 0 &&
                                state.medsTakenCount == state.medsTotalCount),
                      ),

                      // Custom Vector Floating Reaction Icons (Hearts & Sparkles)
                      Positioned(
                        bottom: avatarSize * 0.72,
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _reactionProgress,
                            builder: (_, _) {
                              if (_reactionController.isDismissed) {
                                return const SizedBox.shrink();
                              }
                              return CustomPaint(
                                size: const Size(180, 90),
                                painter: _ReactionVectorPainter(
                                  progress: _reactionProgress.value,
                                  accentColor: palette.accent,
                                  heartColor: const Color(0xFFF0758A),
                                  isSleepy:
                                      charState == BabyCharacterState.sleepy,
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Mode-aware Ghostly Wisp (Halloween) / Clean Bubble (Everyday)
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: babyBottom + avatarSize + 6,
                        child: GestureDetector(
                          onTap: state.hasNvidiaApiKey
                              ? () => state.refreshAiThought()
                              : null,
                          child: GhostSpeechBubble(
                            text: state.aiLoading
                                ? 'Thinking of something sweet...'
                                : state.heroSpeechBubble,
                            highlight: state.demoAlertActive,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── Bottom Action Dock (Tinted Cards, Progress Bar, Two-Tone Art) ─
          Row(
            children: [
              Expanded(
                child: _DockCard(
                  palette: palette,
                  kind: _DockKind.care,
                  stat: state.waterCount >= state.waterGoal
                      ? '${state.waterCount} gls'
                      : '${state.waterCount}/${state.waterGoal}',
                  title: careLabel,
                  accentColor: AppPalette.needWater,
                  progress: (state.waterCount / state.waterGoal).clamp(0.0, 1.0),
                  onTap: () => PotionsSheet.show(
                    context,
                    state,
                    onCelebrate: _celebrateBaby,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DockCard(
                  palette: palette,
                  kind: _DockKind.kicks,
                  stat: '${state.kickCount}',
                  title: kickLabel,
                  accentColor: isHalloween
                      ? palette.accent
                      : AppPalette.needIron,
                  progress: (state.kickCount / 10).clamp(0.0, 1.0),
                  onTap: () => TrickOrKickSheet.show(
                    context,
                    state,
                    onCelebrate: _celebrateBaby,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DockCard(
                  palette: palette,
                  kind: _DockKind.mood,
                  stat: state.currentMood?.label ?? 'Calm',
                  title: 'Mood',
                  accentColor: AppPalette.needRest,
                  progress: state.currentMood != null ? 1.0 : 0.25,
                  onTap: () => MoodCravingSheet.show(
                    context,
                    state,
                    onCelebrate: _celebrateBaby,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Custom vector painter for floating heart & sparkle reaction icons.
class _ReactionVectorPainter extends CustomPainter {
  const _ReactionVectorPainter({
    required this.progress,
    required this.accentColor,
    required this.heartColor,
    required this.isSleepy,
  });

  final double progress;
  final Color accentColor;
  final Color heartColor;
  final bool isSleepy;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    final rise = progress * 46;

    // Left floating vector heart
    _drawHeart(
      canvas,
      Offset(size.width * 0.28, size.height * 0.78 - rise),
      9 * (0.6 + 0.4 * (1 - progress)),
      heartColor.withValues(alpha: opacity),
    );

    // Right floating vector 4-point sparkle
    _drawSparkle(
      canvas,
      Offset(size.width * 0.72, size.height * 0.70 - rise * 1.15),
      10 * (0.6 + 0.4 * (1 - progress)),
      accentColor.withValues(alpha: opacity),
    );

    // Center mini sparkle
    _drawSparkle(
      canvas,
      Offset(size.width * 0.50, size.height * 0.55 - rise * 1.3),
      7 * (0.7 + 0.3 * (1 - progress)),
      (isSleepy ? AppPalette.needRest : accentColor).withValues(alpha: opacity),
    );
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.65)
      ..cubicTo(
        c.dx - r * 1.3,
        c.dy - r * 0.2,
        c.dx - r * 0.6,
        c.dy - r * 1.1,
        c.dx,
        c.dy - r * 0.3,
      )
      ..cubicTo(
        c.dx + r * 0.6,
        c.dy - r * 1.1,
        c.dx + r * 1.3,
        c.dy - r * 0.2,
        c.dx,
        c.dy + r * 0.65,
      );
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ReactionVectorPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

enum _DockKind { care, kicks, mood }

class _DockCard extends StatelessWidget {
  const _DockCard({
    required this.palette,
    required this.kind,
    required this.stat,
    required this.title,
    required this.accentColor,
    required this.progress,
    required this.onTap,
  });

  final AppPalette palette;
  final _DockKind kind;
  final String stat;
  final String title;
  final Color accentColor;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      pressedScale: 0.96,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: 94,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.paper.withValues(alpha: 0.98),
                Color.lerp(
                  palette.paper,
                  accentColor,
                  palette.isHalloween ? 0.22 : 0.14,
                )!,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: palette.isHalloween
                ? Border.all(
                    color: accentColor.withValues(alpha: 0.32),
                    width: 1.1,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(
                  alpha: palette.isHalloween ? 0.20 : 0.12,
                ),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Stack(
              children: [
                if (palette.isHalloween)
                  const Positioned(
                    top: 0,
                    left: 0,
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CustomPaint(
                        painter: SpiderWebCornerPainter(topLeft: true),
                      ),
                    ),
                  ),
              // Two-tone custom vector illustration on bottom-right
              Positioned(
                right: -2,
                bottom: 2,
                width: 56,
                height: 56,
                child: CustomPaint(
                  painter: _DockIllustrationPainter(
                    kind: kind,
                    color: accentColor.withValues(
                      alpha: palette.isHalloween ? 0.38 : 0.28,
                    ),
                  ),
                ),
              ),
              // Accent dot + Big Stat on Top + Clean Title at Bottom
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: palette.inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: Tween<double>(begin: 0.85, end: 1.0)
                            .animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: SizedBox(
                        key: ValueKey(stat),
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            stat,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: palette.ink,
                              height: 1.05,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _DockIllustrationPainter extends CustomPainter {
  const _DockIllustrationPainter({required this.kind, required this.color});

  final _DockKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    switch (kind) {
      case _DockKind.care:
        // Soft water droplet silhouette
        final drop = Path()
          ..moveTo(size.width * 0.52, size.height * 0.12)
          ..cubicTo(
            size.width * 0.85,
            size.height * 0.48,
            size.width * 0.82,
            size.height * 0.85,
            size.width * 0.52,
            size.height * 0.88,
          )
          ..cubicTo(
            size.width * 0.22,
            size.height * 0.85,
            size.width * 0.19,
            size.height * 0.48,
            size.width * 0.52,
            size.height * 0.12,
          );
        canvas.drawPath(drop, paint);
      case _DockKind.kicks:
        // Soft baby footprint / twin ovals
        canvas.save();
        canvas.translate(size.width * 0.5, size.height * 0.55);
        canvas.rotate(-0.3);
        canvas.drawOval(
          const Rect.fromLTWH(-10, -14, 18, 28),
          paint,
        );
        canvas.drawCircle(const Offset(-7, -19), 3.2, paint);
        canvas.drawCircle(const Offset(0, -21), 3.4, paint);
        canvas.drawCircle(const Offset(7, -18), 3.0, paint);
        canvas.restore();
      case _DockKind.mood:
        // Soft floating heart / cloud
        final c = Offset(size.width * 0.5, size.height * 0.55);
        const r = 16.0;
        final heart = Path()
          ..moveTo(c.dx, c.dy + r * 0.7)
          ..cubicTo(
            c.dx - r * 1.35,
            c.dy - r * 0.2,
            c.dx - r * 0.65,
            c.dy - r * 1.15,
            c.dx,
            c.dy - r * 0.3,
          )
          ..cubicTo(
            c.dx + r * 0.65,
            c.dy - r * 1.15,
            c.dx + r * 1.35,
            c.dy - r * 0.2,
            c.dx,
            c.dy + r * 0.7,
          );
        canvas.drawPath(heart, paint);
    }
  }

  @override
  bool shouldRepaint(_DockIllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}
