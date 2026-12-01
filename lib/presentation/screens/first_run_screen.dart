import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/palette.dart';
import '../../domain/models/app_state.dart';
import '../../domain/models/care_models.dart';
import '../../domain/models/need.dart';
import '../widgets/baby_avatar.dart';
import '../widgets/ghost_speech_bubble.dart';
import '../widgets/halloween_stickers.dart';
import '../widgets/spring_tap.dart';

/// Rich, modern, zero-emoji 3-Step Onboarding matching TodayScreen's
/// borderless tinted-card design, with Skip & bottom-pinned CTA.
class FirstRunScreen extends StatefulWidget {
  const FirstRunScreen({super.key, required this.state});

  final AppState state;

  @override
  State<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends State<FirstRunScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pages = PageController();
  final TextEditingController _momController = TextEditingController();
  final TextEditingController _babyController = TextEditingController();
  late final AnimationController _waveController;

  int _step = 0;
  MomStage _stage = MomStage.expecting;
  int _week = 18;
  int _babyAgeMonths = 4;
  int _waterGoal = 8;
  late bool _pickHalloween;
  late List<PotionMed> _potions;
  bool _saving = false;

  static const List<String> _halloweenBumpChips = [
    'Little Boo',
    'Pumpkin',
    'Tiny Bat',
    'Candy Corn',
  ];

  static const List<String> _everydayBumpChips = [
    'Little Bean',
    'Peanut',
    'Sunshine',
    'Sweet Pea',
  ];

  @override
  void initState() {
    super.initState();
    _pickHalloween = widget.state.isHalloween;
    _potions = List<PotionMed>.from(PotionMed.defaultsFor(_stage));
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pages.dispose();
    _momController.dispose();
    _babyController.dispose();
    super.dispose();
  }

  void _selectStage(MomStage next) {
    if (_stage == next) return;
    setState(() {
      _stage = next;
      _potions = List<PotionMed>.from(PotionMed.defaultsFor(next));
    });
  }

  void _goNext() {
    if (_step < 2) {
      setState(() => _step++);
      _pages.animateToPage(
        _step,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      _submit();
    }
  }

  void _goBack() {
    if (_step > 0) {
      setState(() => _step--);
      _pages.animateToPage(
        _step,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
  }

  String get _effectiveBabyName {
    final typed = _babyController.text.trim();
    if (typed.isNotEmpty) return typed;
    return _stage == MomStage.newMom ? 'Baby' : 'Little Boo';
  }

  int get _monthFromWeek => ((_week - 1) ~/ 4 + 1).clamp(1, 9);

  Future<void> _showAddPotionDialog(AppPalette palette) async {
    final nameCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '8:00 PM');
    final added = await showDialog<PotionMed>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.paper,
        title: Text(
          'Add Daily Supplement',
          style: TextStyle(color: palette.ink, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: TextStyle(color: palette.ink),
              decoration: InputDecoration(
                labelText: 'Medicine / Vitamin name',
                labelStyle: TextStyle(color: palette.inkSoft),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: timeCtrl,
              style: TextStyle(color: palette.ink),
              decoration: InputDecoration(
                labelText: 'Time (e.g. 8:00 PM)',
                labelStyle: TextStyle(color: palette.inkSoft),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: palette.inkSoft)),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(
                ctx,
                PotionMed(
                  id: 'med_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  timeLabel: timeCtrl.text.trim().isEmpty
                      ? 'Anytime'
                      : timeCtrl.text.trim(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: palette.accentText,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (added != null && mounted) {
      setState(() => _potions.add(added));
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);

    if (_pickHalloween != widget.state.isHalloween) {
      await widget.state.toggleMode();
    }

    final remainingDays = (40 - _week) * 7;
    final dueDate = DateTime.now().add(Duration(days: remainingDays));

    await widget.state.completeOnboarding(
      momName: _momController.text,
      stage: _stage,
      nickname: _babyController.text,
      dueDate: dueDate,
      babyAgeMonths: _babyAgeMonths,
      potions: _potions,
      waterGoal: _waterGoal,
    );
  }

  String get _ctaLabel {
    if (_saving) return 'Opening Nursery...';
    if (_step == 0) return 'Continue';
    if (_step == 1) return 'Next';
    return 'Meet $_effectiveBabyName';
  }

  @override
  Widget build(BuildContext context) {
    final palette = _pickHalloween ? AppPalette.halloween : AppPalette.everyday;

    return Theme(
      data: Theme.of(context).copyWith(extensions: [palette]),
      child: Scaffold(
        backgroundColor: palette.skyBottom,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [palette.skyTop, palette.skyBottom],
                ),
              ),
              child: Stack(
                children: [
                  if (_pickHalloween && _step == 0)
                    const Positioned.fill(
                      child: IgnorePointer(child: HalloweenSkyAtmosphere()),
                    ),
                  SafeArea(
                    child: Column(
                      children: [
                    // Clean Header: Back (when >0), dead-center Step Pills, Lamp Toggle + Skip
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: SizedBox(
                        height: 38,
                        child: Row(
                          children: [
                            if (_step > 0) ...[
                              _HeaderPillButton(
                                palette: palette,
                                icon: Icons.arrow_back_ios_new_rounded,
                                onTap: _goBack,
                              ),
                              const SizedBox(width: 8),
                            ],
                            _StepProgressPills(
                              currentStep: _step,
                              totalSteps: 3,
                              palette: palette,
                            ),
                            const Spacer(),
                            _HeaderPillButton(
                              palette: palette,
                              icon: _pickHalloween
                                  ? Icons.wb_sunny_rounded
                                  : Icons.nightlight_round,
                              iconColor: palette.moon,
                              onTap: () => setState(
                                () => _pickHalloween = !_pickHalloween,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (_pickHalloween)
                              GhostSkipPill(
                                onTap: _saving ? null : _submit,
                              )
                            else
                              SpringTap(
                                onTap: _saving ? null : _submit,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.paper.withValues(
                                      alpha: 0.88,
                                    ),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Text(
                                    'Skip',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.inkSoft,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Pages
                    Expanded(
                      child: PageView(
                        controller: _pages,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildStep1(palette),
                          _buildStep2(palette),
                          _buildStep3(palette),
                        ],
                      ),
                    ),

                    // Pinned Bottom CTA
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                      child: SpringTap(
                        onTap: _saving ? null : _goNext,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: _pickHalloween
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFFFFA552),
                                      Color(0xFFFF6E24),
                                    ],
                                  )
                                : null,
                            color: _pickHalloween ? null : palette.accent,
                            borderRadius: BorderRadius.circular(100),
                            boxShadow: [
                              BoxShadow(
                                color: (_pickHalloween
                                        ? const Color(0xFFFF7A2E)
                                        : palette.accent)
                                    .withValues(alpha: 0.34),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (_pickHalloween)
                                const Positioned(
                                  top: 0,
                                  left: 6,
                                  child: SizedBox(
                                    width: 34,
                                    height: 34,
                                    child: CustomPaint(
                                      painter: SpiderWebCornerPainter(
                                        topLeft: true,
                                      ),
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _ctaLabel,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: palette.accentText,
                                      ),
                                    ),
                                    if (_pickHalloween) ...[
                                      const SizedBox(width: 8),
                                      const MiniBatBadge(size: 24),
                                    ],
                                  ],
                                ),
                              ),
                            ],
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
    ),
  );
}

  Widget _buildStep1(AppPalette palette) {
    final typedName = _momController.text.trim();
    final liveGreeting = typedName.isEmpty
        ? 'Hi Mom! What should I call you?'
        : (_stage == MomStage.expecting
            ? 'Hi $typedName! Ready to count down together?'
            : 'Hi $typedName! Let’s take cozy care of both of us.');

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0.0, constraints.maxHeight - 10),
          ),
          child: IntrinsicHeight(
            child: Column(
              children: [
                // Hero: Bubble + Baby on a soft painted rug
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GhostSpeechBubble(text: liveGreeting),
                        const SizedBox(height: 4),
                        Stack(
                          alignment: Alignment.bottomCenter,
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              bottom: -10,
                              child: SizedBox(
                                width: 240,
                                height: 50,
                                child: CustomPaint(
                                  painter: palette.isHalloween
                                      ? HalloweenMistyRugPainter()
                                      : _SoftRugPainter(
                                          isHalloween: false,
                                          color: const Color(0xFFE8DFD0),
                                        ),
                                ),
                              ),
                            ),
                            BabyAvatar(
                              need: _stage == MomStage.expecting
                                  ? MaternalNeed.rest
                                  : MaternalNeed.vitamin,
                              size: 200,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Clean Name Input (standalone, no card wrap)
                Container(
                  decoration: BoxDecoration(
                    color: palette.paper.withValues(
                      alpha: palette.isHalloween ? 0.85 : 0.95,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: palette.isHalloween
                        ? Border.all(
                            color: const Color(0xFFFFA85C).withValues(alpha: 0.5),
                            width: 1.3,
                          )
                        : null,
                  ),
                  child: TextField(
                    controller: _momController,
                    onChanged: (_) => setState(() {}),
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.words,
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: palette.isHalloween
                          ? const Padding(
                              padding: EdgeInsets.only(left: 10, right: 2),
                              child: GhostPumpkinPrefixIcon(),
                            )
                          : null,
                      suffixIcon: palette.isHalloween
                          ? const SizedBox(width: 48)
                          : null,
                      hintText: 'Your Name (e.g. Priya, Rachel)',
                      hintStyle: TextStyle(
                        color: palette.inkSoft.withValues(alpha: 0.65),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Two Tall Illustrated Stage Cards Side-by-Side
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _StageCard(
                        palette: palette,
                        selected: _stage == MomStage.expecting,
                        isExpecting: true,
                        title: 'Expecting Mom',
                        subtitle: 'Baby is on the way',
                        tint: const Color(0xFFF0758A),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _selectStage(MomStage.expecting);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StageCard(
                        palette: palette,
                        selected: _stage == MomStage.newMom,
                        isExpecting: false,
                        title: 'New Mom',
                        subtitle: 'Baby is here',
                        tint: AppPalette.needWater,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _selectStage(MomStage.newMom);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep2(AppPalette palette) {
    final isExpecting = _stage == MomStage.expecting;
    final chips = palette.isHalloween
        ? _halloweenBumpChips
        : _everydayBumpChips;
    final growth = isExpecting
        ? SpookyGrowth.forWeek(_week)
        : SpookyGrowth.forNewMom(_babyAgeMonths);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0.0, constraints.maxHeight - 18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isExpecting ? 'Timeline & Nickname' : "Baby's Name & Age",
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: palette.moonlight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isExpecting
                        ? 'Swipe the smile to pick your week & choose a nickname'
                        : 'Swipe to pick age & enter baby’s name',
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.moonlightSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Interactive Curved Monster-Smile Week / Age Picker ─────────
              _CurvedTimelinePicker(
                palette: palette,
                minVal: isExpecting ? 4 : 0,
                maxVal: isExpecting ? 40 : 24,
                initialVal: isExpecting ? _week : _babyAgeMonths,
                unitLabel: isExpecting
                    ? 'Month $_monthFromWeek • ${growth.title}'
                    : (_babyAgeMonths == 1 ? 'Month Old' : 'Months Old'),
                headerTitle: isExpecting
                    ? 'Which week are you in?'
                    : 'How old is baby?',
                onChanged: (val) {
                  setState(() {
                    if (isExpecting) {
                      _week = val;
                    } else {
                      _babyAgeMonths = val;
                    }
                  });
                },
              ),

              const SizedBox(height: 12),

              // ── Merged Nickname + Milestone Card ────────────────────────
              _GlassCard(
                palette: palette,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: isExpecting
                              ? () {
                                  HapticFeedback.selectionClick();
                                  final current = _babyController.text.trim();
                                  final idx = chips.indexOf(current);
                                  final next = chips[(idx + 1) % chips.length];
                                  setState(() => _babyController.text = next);
                                }
                              : null,
                          child: _AnimatedPumpkinBadge(
                            color: palette.isHalloween
                                ? const Color(0xFFFF7A3D)
                                : const Color(0xFFF2A45A),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Label(
                                palette: palette,
                                text: isExpecting
                                    ? 'Bump Nickname'
                                    : "Baby's Name",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (isExpecting) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: chips.map((chip) {
                          final active = _babyController.text.trim() == chip;
                          return _BubblyNicknamePill(
                            palette: palette,
                            label: chip,
                            selected: active,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _babyController.text = chip);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                      controller: _babyController,
                      onChanged: (_) => setState(() {}),
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(color: palette.ink),
                      decoration: _inputDecoration(
                        palette,
                        isExpecting
                            ? 'Or type custom nickname...'
                            : 'e.g. Aarav, Myra',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickPotionTime(PotionMed med) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Reminder time for ${med.name}',
    );
    if (picked != null && mounted) {
      final h = picked.hourOfPeriod == 0 ? 12 : picked.hourOfPeriod;
      final m = picked.minute.toString().padLeft(2, '0');
      final period = picked.period == DayPeriod.am ? 'AM' : 'PM';
      final formatted = '$h:$m $period';
      setState(() {
        _potions = _potions
            .map((p) => p.id == med.id ? p.copyWith(timeLabel: formatted) : p)
            .toList();
      });
    }
  }

  Widget _buildStep3(AppPalette palette) {
    final waterFill = (_waterGoal / 16).clamp(0.25, 1.0);
    final suggestions = _stage == MomStage.expecting
        ? const [
            (name: 'Calcium', time: '8:00 PM'),
            (name: 'Omega-3 DHA', time: '1:00 PM'),
            (name: 'Vitamin D', time: '9:00 AM'),
          ]
        : const [
            (name: 'Calcium', time: '8:00 PM'),
            (name: 'Vitamin D', time: '9:00 AM'),
            (name: 'Omega-3', time: '1:00 PM'),
          ];

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0.0, constraints.maxHeight - 18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Care Setup',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: palette.moonlight,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Real Animated Water Glass + Smart +/- Stepper ──────────
                  _GlassCard(
                    palette: palette,
                    child: Row(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: waterFill),
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                          builder: (_, animFill, _) => AnimatedBuilder(
                            animation: _waveController,
                            builder: (_, _) => SizedBox(
                              width: 72,
                              height: 94,
                              child: CustomPaint(
                                painter: _RealWaterGlassPainter(
                                  fill: animFill,
                                  phase: _waveController.value * 2 * math.pi,
                                  borderColor: palette.inkSoft.withValues(
                                    alpha: 0.35,
                                  ),
                                  waterColor: AppPalette.needWater,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Water Goal',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: palette.inkSoft,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(
                                      milliseconds: 220,
                                    ),
                                    transitionBuilder: (child, anim) =>
                                        SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0, 0.35),
                                            end: Offset.zero,
                                          ).animate(anim),
                                          child: FadeTransition(
                                            opacity: anim,
                                            child: child,
                                          ),
                                        ),
                                    child: Text(
                                      '$_waterGoal',
                                      key: ValueKey(_waterGoal),
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: palette.ink,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    ' Glasses',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: palette.paperRaised,
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (_waterGoal > 4) ...[
                                        _StepCircleButton(
                                          palette: palette,
                                          icon: Icons.remove_rounded,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _waterGoal--);
                                          },
                                        ),
                                        if (_waterGoal < 16)
                                          const SizedBox(width: 8),
                                      ],
                                      if (_waterGoal < 16)
                                        _StepCircleButton(
                                          palette: palette,
                                          icon: Icons.add_rounded,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _waterGoal++);
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Supplements',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: palette.moonlight,
                ),
              ),
              SpringTap(
                onTap: () => _showAddPotionDialog(palette),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16, color: palette.accent),
                      const SizedBox(width: 4),
                      Text(
                        'Custom',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Full-Width Swipe-to-Remove Supplement Cards ────────────────
          ...List.generate(_potions.length, (index) {
            final med = _potions[index];
            final isCapsule = index % 2 == 0;
            final tint = isCapsule
                ? const Color(0xFFF4B942)
                : const Color(0xFFF0758A);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(med.id),
                direction: _potions.length > 1
                    ? DismissDirection.horizontal
                    : DismissDirection.none,
                onDismissed: (_) => setState(
                  () => _potions.removeWhere((p) => p.id == med.id),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        palette.paper.withValues(alpha: 0.96),
                        Color.lerp(
                          palette.paper,
                          tint,
                          palette.isHalloween ? 0.16 : 0.10,
                        )!,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: tint.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 46,
                        height: 46,
                        child: CustomPaint(
                          painter: _OnboardingPillPainter(
                            isCapsule: isCapsule,
                            color: tint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          med.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                      ),
                      SpringTap(
                        onTap: () => _pickPotionTime(med),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: tint.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: palette.ink,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                med.timeLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: palette.ink,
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
            );
          }),

          const SizedBox(height: 6),

          // ── 1-Tap Quick Suggested Supplements ──────────────────────────
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions
                .where((s) => !_potions.any((p) => p.name == s.name))
                .map((s) {
                  return SpringTap(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _potions.add(
                          PotionMed(
                            id: 'med_${s.name}_${DateTime.now().millisecondsSinceEpoch}',
                            name: s.name,
                            timeLabel: s.time,
                          ),
                        );
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: palette.paper.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        '+ ${s.name}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.inkSoft,
                        ),
                      ),
                    ),
                  );
                })
                .toList(),
          ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(AppPalette palette, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: palette.inkSoft.withValues(alpha: 0.65)),
      filled: true,
      fillColor: palette.paperRaised,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}

class _StepProgressPills extends StatelessWidget {
  const _StepProgressPills({
    required this.currentStep,
    required this.totalSteps,
    required this.palette,
  });

  final int currentStep;
  final int totalSteps;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: palette.paper.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(totalSteps, (i) {
          final isActive = i == currentStep;
          final isDone = i < currentStep;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            margin: EdgeInsets.only(right: i < totalSteps - 1 ? 6 : 0),
            width: isActive ? 24 : 8,
            height: 7,
            decoration: BoxDecoration(
              color: isActive
                  ? palette.accent
                  : (isDone
                      ? palette.accent.withValues(alpha: 0.45)
                      : palette.inkSoft.withValues(alpha: 0.22)),
              borderRadius: BorderRadius.circular(100),
            ),
          );
        }),
      ),
    );
  }
}

class _StepCircleButton extends StatelessWidget {
  const _StepCircleButton({
    required this.palette,
    required this.icon,
    required this.onTap,
  });

  final AppPalette palette;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: palette.paperRaised,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null
              ? palette.accent
              : palette.inkSoft.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

class _HeaderPillButton extends StatelessWidget {
  const _HeaderPillButton({
    required this.palette,
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  final AppPalette palette;
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: palette.paper.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: iconColor ?? palette.ink),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.palette, required this.child});

  final AppPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.paper.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: palette.isHalloween
            ? Border.all(
                color: const Color(0xFFFFA85C).withValues(alpha: 0.36),
                width: 1.2,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: palette.isHalloween ? 0.22 : 0.05,
            ),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Stack(
          children: [
            if (palette.isHalloween) ...[
              const Positioned(
                bottom: 0,
                left: 0,
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: CustomPaint(
                    painter: SpiderWebCornerPainter(topLeft: false),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 12,
                child: MiniBatBadge(
                  size: 18,
                  color: const Color(0xFFFFB469).withValues(alpha: 0.65),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.palette, required this.text});

  final AppPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: palette.ink,
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.palette,
    required this.selected,
    required this.isExpecting,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final bool isExpecting;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpringTap(
      pressedScale: 0.96,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              selected
                  ? palette.paper
                  : palette.paper.withValues(alpha: 0.68),
              selected
                  ? Color.lerp(
                      palette.paper,
                      tint,
                      palette.isHalloween ? 0.22 : 0.14,
                    )!
                  : palette.paper.withValues(alpha: 0.52),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? tint.withValues(alpha: 0.6)
                : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: tint.withValues(
                      alpha: palette.isHalloween ? 0.22 : 0.14,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(21),
          child: Stack(
            children: [
              if (palette.isHalloween) ...[
                Positioned(
                  top: isExpecting ? 0 : null,
                  bottom: isExpecting ? null : 0,
                  left: 0,
                  child: SizedBox(
                    width: isExpecting ? 44 : 32,
                    height: isExpecting ? 44 : 32,
                    child: CustomPaint(
                      painter: SpiderWebCornerPainter(topLeft: isExpecting),
                    ),
                  ),
                ),
                if (isExpecting)
                  const Positioned(
                    bottom: 8,
                    right: 10,
                    child: CornerMiniPumpkin(size: 22),
                  )
                else
                  Positioned(
                    top: 10,
                    right: 10,
                    child: MiniBatBadge(
                      size: 20,
                      color: const Color(0xFFFFB469).withValues(alpha: 0.72),
                    ),
                  ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: CustomPaint(
                        painter: palette.isHalloween
                            ? (isExpecting
                                  ? HeartPumpkinPainter(selected: selected)
                                  : StarryGhostPainter(selected: selected))
                            : _StageVectorPainter(
                                isExpecting: isExpecting,
                                color: selected
                                    ? tint
                                    : palette.inkSoft.withValues(alpha: 0.5),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: selected ? palette.ink : palette.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: palette.inkSoft.withValues(
                          alpha: selected ? 0.9 : 0.68,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? tint : Colors.transparent,
                        border: Border.all(
                          color: selected
                              ? tint
                              : palette.inkSoft.withValues(alpha: 0.3),
                          width: 1.8,
                        ),
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoftRugPainter extends CustomPainter {
  const _SoftRugPainter({required this.isHalloween, required this.color});

  final bool isHalloween;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 6, size.width, size.height - 8);
    // Outer soft oval rug
    canvas.drawOval(
      rect,
      Paint()..color = color.withValues(alpha: isHalloween ? 0.85 : 0.92),
    );
    // Inner stitched highlight ring
    canvas.drawOval(
      rect.deflate(10),
      Paint()
        ..color = (isHalloween ? Colors.white : const Color(0xFF9C8870))
            .withValues(alpha: isHalloween ? 0.08 : 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_SoftRugPainter oldDelegate) =>
      oldDelegate.isHalloween != isHalloween || oldDelegate.color != color;
}

class _StageVectorPainter extends CustomPainter {
  const _StageVectorPainter({required this.isExpecting, required this.color});

  final bool isExpecting;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final fill = Paint()..color = color.withValues(alpha: 0.85);
    final soft = Paint()..color = color.withValues(alpha: 0.28);

    if (isExpecting) {
      // Soft glowing heart + tiny sparkle
      canvas.drawCircle(c, 21, soft);
      const r = 11.5;
      final heart = Path()
        ..moveTo(c.dx, c.dy + r * 0.78)
        ..cubicTo(
          c.dx - r * 1.38,
          c.dy - r * 0.15,
          c.dx - r * 0.65,
          c.dy - r * 1.12,
          c.dx,
          c.dy - r * 0.3,
        )
        ..cubicTo(
          c.dx + r * 0.65,
          c.dy - r * 1.12,
          c.dx + r * 1.38,
          c.dy - r * 0.15,
          c.dx,
          c.dy + r * 0.78,
        );
      canvas.drawPath(heart, fill);
      canvas.drawCircle(
        c.translate(-4, -4),
        2.2,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    } else {
      // Soft baby star + orbiting sparkle dots
      canvas.drawCircle(c, 21, soft);
      final star = Path()
        ..moveTo(c.dx, c.dy - 13)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + 13, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + 13)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - 13, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - 13)
        ..close();
      canvas.drawPath(star, fill);
      canvas.drawCircle(c.translate(11, -10), 2.5, fill);
      canvas.drawCircle(c.translate(-11, 10), 2.0, soft);
    }
  }

  @override
  bool shouldRepaint(_StageVectorPainter oldDelegate) =>
      oldDelegate.isExpecting != isExpecting || oldDelegate.color != color;
}

/// Interactive curved monster-smile / arch number wheel inspired by playful
/// rounded-tooth dial pickers. Swipe horizontally to select week or months.
class _CurvedTimelinePicker extends StatefulWidget {
  const _CurvedTimelinePicker({
    required this.palette,
    required this.minVal,
    required this.maxVal,
    required this.initialVal,
    required this.unitLabel,
    required this.headerTitle,
    required this.onChanged,
  });

  final AppPalette palette;
  final int minVal;
  final int maxVal;
  final int initialVal;
  final String unitLabel;
  final String headerTitle;
  final ValueChanged<int> onChanged;

  @override
  State<_CurvedTimelinePicker> createState() => _CurvedTimelinePickerState();
}

class _CurvedTimelinePickerState extends State<_CurvedTimelinePicker> {
  late PageController _controller;
  late double _page;

  int get _count => widget.maxVal - widget.minVal + 1;

  @override
  void initState() {
    super.initState();
    final initialIndex = (widget.initialVal - widget.minVal).clamp(0, _count - 1);
    _page = initialIndex.toDouble();
    _controller = PageController(
      initialPage: initialIndex,
      viewportFraction: 0.22,
    );
    _controller.addListener(() {
      if (mounted) setState(() => _page = _controller.page ?? _page);
    });
  }

  @override
  void didUpdateWidget(covariant _CurvedTimelinePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.minVal != widget.minVal || oldWidget.maxVal != widget.maxVal) {
      final idx = (widget.initialVal - widget.minVal).clamp(0, _count - 1);
      _page = idx.toDouble();
      _controller.jumpToPage(idx);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final isHalloween = palette.isHalloween;

    // Halloween = Pumpkin Smile Face; Everyday = Soft Pastel Rainbow Arch
    final faceTop = isHalloween
        ? const Color(0xFFFF8F4D)
        : const Color(0xFFFFE6DC);
    final faceBottom = isHalloween
        ? const Color(0xFFE05E26)
        : const Color(0xFFFCD2C4);
    final mouthTop = isHalloween
        ? const Color(0xFF28123D)
        : const Color(0xFFF2AFA0);
    final mouthBottom = isHalloween
        ? const Color(0xFF3E1C5E)
        : const Color(0xFFF7C3B6);
    final lipColor = isHalloween
        ? const Color(0xFFEB6B30)
        : const Color(0xFFFCDAD0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [faceTop, faceBottom],
          ),
          boxShadow: [
            BoxShadow(
              color: faceBottom.withValues(alpha: 0.34),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. Deep Mouth / Arch Cavity Layer
            Positioned.fill(
              child: CustomPaint(
                painter: _MouthCavityPainter(
                  mouthTop: mouthTop,
                  mouthBottom: mouthBottom,
                  lowerLipColor: lipColor,
                ),
              ),
            ),

            // 2. Curved Horizontal Teeth / Pill Wheel (no glass circle overlay!)
            Positioned(
              top: 66,
              left: 0,
              right: 0,
              height: 98,
              child: PageView.builder(
                controller: _controller,
                itemCount: _count,
                onPageChanged: (idx) {
                  HapticFeedback.selectionClick();
                  widget.onChanged(widget.minVal + idx);
                },
                itemBuilder: (_, idx) {
                  final value = widget.minVal + idx;
                  final signedDist = idx - _page;
                  final dist = signedDist.abs();
                  final isCenter = dist < 0.5;
                  final scale = (1.12 - dist * 0.14).clamp(0.76, 1.12);
                  final yOffset = -(dist * dist * 6.5).clamp(0.0, 26.0);
                  final tilt = (signedDist * 0.06).clamp(-0.22, 0.22);

                  return Transform.translate(
                    offset: Offset(0, yOffset),
                    child: Transform.rotate(
                      angle: tilt,
                      child: Transform.scale(
                        scale: scale,
                        child: GestureDetector(
                          onTap: () => _controller.animateToPage(
                            idx,
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          ),
                          child: Center(
                            child: Container(
                              width: 54,
                              height: isCenter ? 74 : 62,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    isCenter
                                        ? const Color(0xFFF3EFF8)
                                        : const Color(0xFFE3DCEB),
                                    Colors.white,
                                  ],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                  bottom: Radius.circular(24),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isCenter ? 0.22 : 0.12,
                                    ),
                                    blurRadius: isCenter ? 10 : 5,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Align(
                                alignment: const Alignment(0, 0.28),
                                child: Text(
                                  '$value',
                                  style: TextStyle(
                                    fontSize: isCenter ? 23 : 15,
                                    fontWeight: FontWeight.w900,
                                    color: isCenter
                                        ? const Color(0xFF1D1530)
                                        : const Color(0xFF5D5370),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 3. Upper Lip Overhang + Cast Shadow (Pumpkin face in Halloween, clean arch in Everyday)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _UpperFaceOverhangPainter(
                    faceTop: faceTop,
                    lipColor: lipColor,
                    isHalloween: isHalloween,
                  ),
                ),
              ),
            ),

            // 4. Header Title
            Positioned(
              top: 16,
              child: Text(
                widget.headerTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isHalloween ? Colors.white : const Color(0xFF2D2235),
                ),
              ),
            ),

            // 5. Bottom Unit + Milestone Label
            Positioned(
              bottom: 14,
              child: Text(
                widget.unitLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: isHalloween
                      ? Colors.white.withValues(alpha: 0.92)
                      : const Color(0xFF2D2235),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MouthCavityPainter extends CustomPainter {
  const _MouthCavityPainter({
    required this.mouthTop,
    required this.mouthBottom,
    required this.lowerLipColor,
  });

  final Color mouthTop;
  final Color mouthBottom;
  final Color lowerLipColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Deep mouth interior gradient
    final cavity = Path()
      ..moveTo(0, 74)
      ..lineTo(size.width, 74)
      ..lineTo(size.width, size.height - 26)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 6,
        0,
        size.height - 26,
      )
      ..close();

    final rect = Rect.fromLTWH(0, 74, size.width, size.height - 74);
    canvas.drawPath(
      cavity,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [mouthTop, mouthBottom],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_MouthCavityPainter oldDelegate) =>
      oldDelegate.mouthTop != mouthTop ||
      oldDelegate.mouthBottom != mouthBottom;
}

class _UpperFaceOverhangPainter extends CustomPainter {
  const _UpperFaceOverhangPainter({
    required this.faceTop,
    required this.lipColor,
    required this.isHalloween,
  });

  final Color faceTop;
  final Color lipColor;
  final bool isHalloween;

  @override
  void paint(Canvas canvas, Size size) {
    final lipPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 74)
      ..quadraticBezierTo(size.width / 2, 102, 0, 74)
      ..close();

    // Soft cast shadow onto the top of the teeth
    canvas.drawShadow(lipPath, Colors.black.withValues(alpha: 0.55), 8, false);

    // Upper face / lip fill
    canvas.drawPath(
      lipPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [faceTop, lipColor],
        ).createShader(Rect.fromLTWH(0, 0, size.width, 102)),
    );

    // Pumpkin eyes only in Halloween mode; clean minimal arch in Everyday mode
    if (isHalloween) {
      _drawGlossyEye(canvas, Offset(size.width * 0.35, 54));
      _drawGlossyEye(canvas, Offset(size.width * 0.65, 54));
    }
  }

  void _drawGlossyEye(Canvas canvas, Offset c) {
    canvas.drawCircle(c, 7.5, Paint()..color = Colors.black.withValues(alpha: 0.18));
    canvas.drawCircle(c, 5.8, Paint()..color = const Color(0xFF1F162B));
    canvas.drawCircle(
      c + const Offset(-1.8, -1.8),
      2.0,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_UpperFaceOverhangPainter oldDelegate) =>
      oldDelegate.faceTop != faceTop ||
      oldDelegate.lipColor != lipColor ||
      oldDelegate.isHalloween != isHalloween;
}

/// Animated floating & bobbing vector Pumpkin for the Nickname card.
class _AnimatedPumpkinBadge extends StatefulWidget {
  const _AnimatedPumpkinBadge({required this.color});

  final Color color;

  @override
  State<_AnimatedPumpkinBadge> createState() => _AnimatedPumpkinBadgeState();
}

class _AnimatedPumpkinBadgeState extends State<_AnimatedPumpkinBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final t = Curves.easeInOutSine.transform(_controller.value);
        return Transform.translate(
          offset: Offset(0, -3.0 * t),
          child: Transform.scale(
            scale: 1.0 + 0.06 * t,
            child: SizedBox(
              width: 30,
              height: 30,
              child: CustomPaint(
                painter: _MiniPumpkinPainter(color: widget.color),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniPumpkinPainter extends CustomPainter {
  const _MiniPumpkinPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 2);
    canvas.drawOval(
      Rect.fromCenter(center: c + const Offset(-5, 0), width: 13, height: 18),
      Paint()..color = color.withValues(alpha: 0.72),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c + const Offset(5, 0), width: 13, height: 18),
      Paint()..color = color.withValues(alpha: 0.72),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c, width: 13, height: 19),
      Paint()..color = color,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c + const Offset(0, -10), width: 4, height: 6),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF6E9A5B),
    );
  }

  @override
  bool shouldRepaint(_MiniPumpkinPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _RealWaterGlassPainter extends CustomPainter {
  const _RealWaterGlassPainter({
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
    final topY = size.height - 6 - (size.height - 16) * fill;
    final wavePath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y = topY + math.sin((x / size.width) * 2 * math.pi + phase) * 2.8;
      wavePath.lineTo(x, y);
    }
    wavePath
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(
      wavePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            waterColor.withValues(alpha: 0.78),
            waterColor.withValues(alpha: 0.96),
          ],
        ).createShader(Rect.fromLTWH(0, topY, size.width, size.height - topY)),
    );

    final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
    final b1Y = size.height - 14 - ((phase / (2 * math.pi)) * 22);
    if (b1Y > topY + 6) {
      canvas.drawCircle(Offset(size.width * 0.36, b1Y), 2.4, bubblePaint);
    }
    final b2Y = size.height - 20 - (((phase + 2) / (2 * math.pi)) * 18);
    if (b2Y > topY + 8) {
      canvas.drawCircle(Offset(size.width * 0.64, b2Y), 1.8, bubblePaint);
    }
    canvas.restore();

    // Specular vertical highlight inside glass
    canvas.drawLine(
      Offset(14, 14),
      Offset(18, size.height - 16),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      glassPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(_RealWaterGlassPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.phase != phase;
}

class _OnboardingPillPainter extends CustomPainter {
  const _OnboardingPillPainter({
    required this.isCapsule,
    required this.color,
  });

  final bool isCapsule;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final fill = Paint()..color = color;
    if (isCapsule) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-15, -7.5, 30, 15),
          const Radius.circular(7.5),
        ),
        fill,
      );
      canvas.drawLine(
        const Offset(-7, -3),
        const Offset(4, -3),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    } else {
      canvas.drawCircle(c, 13, fill);
      canvas.drawLine(
        Offset(c.dx - 6, c.dy),
        Offset(c.dx + 6, c.dy),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_OnboardingPillPainter oldDelegate) =>
      oldDelegate.isCapsule != isCapsule || oldDelegate.color != color;
}

class _BubblyNicknamePill extends StatelessWidget {
  const _BubblyNicknamePill({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tint = palette.isHalloween
        ? palette.accent
        : const Color(0xFFF0758A);

    return SpringTap(
      pressedScale: 0.92,
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? tint.withValues(alpha: 0.2)
                : palette.paperRaised,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: selected ? tint : Colors.transparent,
              width: 1.8,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: tint.withValues(alpha: 0.22),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
