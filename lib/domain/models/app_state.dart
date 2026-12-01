import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/ai_thought_service.dart';
import '../../core/services/prefs_service.dart';
import '../pregnancy.dart';
import 'care_models.dart';
import 'need.dart';
import 'need_rotation.dart';

/// Central app state. Loaded from [PrefsService] at startup.
/// All mutations persist immediately — 100% on-device.
class AppState extends ChangeNotifier {
  AppState._(this._prefs)
    : _dueDate = _prefs.dueDate,
      _momName = _prefs.momName,
      _momStage = _prefs.momStage,
      _babyAgeMonths = _prefs.babyAgeMonths,
      _isHalloween = _prefs.isHalloween,
      _roomIndex = _prefs.roomIndex,
      _isPaused = _prefs.isPaused,
      _nickname = _prefs.nickname,
      _babyTone = _prefs.babyTone,
      _completedCheckIns = _prefs.loadTodayCheckIns(),
      _waterGoal = _prefs.waterGoal,
      _waterCount = _prefs.waterCountToday,
      _potions = _prefs.loadPotions(_prefs.momStage),
      _kickCount = _prefs.kickCountToday,
      _lastKickTime = _prefs.lastKickTimeToday,
      _currentMood = _prefs.currentMoodToday,
      _cravingText = _prefs.cravingTextToday,
      _nvidiaApiKey = _prefs.nvidiaApiKey;

  final PrefsService _prefs;

  // ── Onboarding & Mom Stage ───────────────────────────────────────────────

  DateTime? _dueDate;
  DateTime? get dueDate => _dueDate;
  bool get isFirstRun => _dueDate == null;

  String _momName;
  String get momName => _momName;
  String get momDisplayName => _momName.isEmpty ? 'Mom' : _momName;

  MomStage _momStage;
  MomStage get momStage => _momStage;
  bool get isNewMom => _momStage == MomStage.newMom;

  int _babyAgeMonths;
  int get babyAgeMonths => _babyAgeMonths;

  int get currentWeek {
    if (_dueDate == null) return 18;
    return PregnancyCalculator.weekFromDueDate(
      dueDate: _dueDate!,
      currentDate: DateTime.now(),
    );
  }

  SpookyGrowth get currentGrowth => isNewMom
      ? SpookyGrowth.forNewMom(_babyAgeMonths)
      : SpookyGrowth.forWeek(currentWeek);

  Future<void> saveDueDate(DateTime date) async {
    _dueDate = date;
    notifyListeners();
    await _prefs.saveDueDate(date);
  }

  Future<void> completeOnboarding({
    required String momName,
    required MomStage stage,
    required String nickname,
    required DateTime dueDate,
    required int babyAgeMonths,
    required List<PotionMed> potions,
    required int waterGoal,
  }) async {
    _momName = momName.trim();
    _momStage = stage;
    _nickname = nickname.trim();
    _dueDate = dueDate;
    _babyAgeMonths = babyAgeMonths;
    _potions = potions;
    _waterGoal = waterGoal;
    notifyListeners();

    await _prefs.saveMomName(_momName);
    await _prefs.saveMomStage(_momStage);
    await _prefs.saveNickname(_nickname);
    await _prefs.saveBabyAgeMonths(_babyAgeMonths);
    await _prefs.savePotions(_potions);
    await _prefs.saveWaterGoal(_waterGoal);
    await _prefs.saveDueDate(dueDate);
  }

  // ── Nickname ─────────────────────────────────────────────────────────────

  String _nickname;
  String get nickname => _nickname;

  String get babyDisplayName =>
      _nickname.isEmpty ? (isNewMom ? 'Baby' : 'Little Boo') : _nickname;

  Future<void> saveNickname(String value) async {
    _nickname = value.trim();
    notifyListeners();
    await _prefs.saveNickname(_nickname);
  }

  // ── Baby Tone ────────────────────────────────────────────────────────────

  String _babyTone;
  String get babyTone => _babyTone;

  Future<void> saveBabyTone(String value) async {
    _babyTone = value;
    notifyListeners();
    await _prefs.saveBabyTone(value);
  }

  // ── Mode ─────────────────────────────────────────────────────────────────

  bool _isHalloween;
  bool get isHalloween => _isHalloween;

  MaternalNeed? _costumeOverride;
  MaternalNeed? get costumeOverride => _costumeOverride;

  void setCostumeOverride(MaternalNeed? need) {
    _costumeOverride = need;
    notifyListeners();
  }

  Future<void> toggleMode() async {
    _isHalloween = !_isHalloween;
    notifyListeners();
    await _prefs.saveIsHalloween(_isHalloween);
  }

  int _roomIndex;
  int get roomIndex => _roomIndex;

  Future<void> cycleRoom() async {
    _roomIndex = (_roomIndex + 1) % 3;
    notifyListeners();
    await _prefs.saveRoomIndex(_roomIndex);
  }

  // ── Pause ────────────────────────────────────────────────────────────────

  bool _isPaused;
  bool get isPaused => _isPaused;

  Future<void> togglePause() async {
    _isPaused = !_isPaused;
    notifyListeners();
    await _prefs.saveIsPaused(_isPaused);
  }

  // ── Tab (kept for compatibility) ─────────────────────────────────────────

  int _currentTab = 0;
  int get currentTab => _currentTab;

  void setTab(int index) {
    _currentTab = index;
    notifyListeners();
  }

  // ── Potions (Meds + Water) ───────────────────────────────────────────────

  List<PotionMed> _potions;
  List<PotionMed> get potions => List.unmodifiable(_potions);

  int get medsTakenCount => _potions.where((p) => p.takenToday).length;
  int get medsTotalCount => _potions.length;

  int _waterGoal;
  int get waterGoal => _waterGoal;

  int _waterCount;
  int get waterCount => _waterCount;

  Future<void> togglePotion(String id) async {
    _potions = _potions
        .map((p) => p.id == id ? p.copyWith(takenToday: !p.takenToday) : p)
        .toList();
    _demoAlertActive = false;
    notifyListeners();
    await _prefs.savePotions(_potions);
  }

  Future<void> addPotion(String name, String timeLabel) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _potions = [
      ..._potions,
      PotionMed(
        id: 'med_${DateTime.now().millisecondsSinceEpoch}',
        name: trimmed,
        timeLabel: timeLabel.trim().isEmpty ? 'Anytime' : timeLabel.trim(),
      ),
    ];
    notifyListeners();
    await _prefs.savePotions(_potions);
  }

  Future<void> removePotion(String id) async {
    _potions = _potions.where((p) => p.id != id).toList();
    notifyListeners();
    await _prefs.savePotions(_potions);
  }

  Future<void> addWaterGlass() async {
    _waterCount++;
    notifyListeners();
    await _prefs.saveWaterCountToday(_waterCount);
  }

  Future<void> setWaterGoal(int goal) async {
    _waterGoal = goal.clamp(4, 16);
    notifyListeners();
    await _prefs.saveWaterGoal(_waterGoal);
  }

  // ── Trick or Kick (Playful tap counter + recent log) ─────────────────────

  int _kickCount;
  int get kickCount => _kickCount;

  DateTime? _lastKickTime;
  DateTime? get lastKickTime => _lastKickTime;

  final List<DateTime> _recentKicks = [];
  List<DateTime> get recentKicks => List.unmodifiable(_recentKicks);

  Future<void> recordKick() async {
    final now = DateTime.now();
    _kickCount++;
    _lastKickTime = now;
    _recentKicks.insert(0, now);
    if (_recentKicks.length > 3) _recentKicks.removeLast();
    _demoAlertActive = false;
    notifyListeners();
    await _prefs.saveKicksToday(_kickCount, _lastKickTime);
  }

  Future<void> undoLastKick() async {
    if (_kickCount <= 0) return;
    _kickCount--;
    if (_recentKicks.isNotEmpty) _recentKicks.removeAt(0);
    _lastKickTime = _recentKicks.isNotEmpty ? _recentKicks.first : null;
    notifyListeners();
    await _prefs.saveKicksToday(_kickCount, _lastKickTime);
  }

  // ── Mood & Craving ───────────────────────────────────────────────────────

  BabyMood? _currentMood;
  BabyMood? get currentMood => _currentMood;

  String _cravingText;
  String get cravingText => _cravingText;

  Future<void> setMoodAndCraving(BabyMood? mood, String craving) async {
    _currentMood = mood;
    _cravingText = craving.trim();
    _demoAlertActive = false;
    notifyListeners();
    await _prefs.saveMoodToday(_currentMood, _cravingText);
  }

  // ── Demo Mode (Judges preview) ───────────────────────────────────────────

  bool _demoAlertActive = false;
  bool get demoAlertActive => _demoAlertActive;

  void triggerDemoAlert() {
    _demoAlertActive = true;
    notifyListeners();
  }

  void clearDemoAlert() {
    if (_demoAlertActive) {
      _demoAlertActive = false;
      notifyListeners();
    }
  }

  Future<void> demoAdvanceWeek() async {
    if (isNewMom) {
      _babyAgeMonths = (_babyAgeMonths + 2) % 25;
      notifyListeners();
      await _prefs.saveBabyAgeMonths(_babyAgeMonths);
    } else {
      final nextWeek = currentWeek >= 36 ? 8 : currentWeek + 4;
      final remainingDays = (40 - nextWeek) * 7;
      final nextDue = DateTime.now().add(Duration(days: remainingDays));
      await saveDueDate(nextDue);
    }
  }

  // ── Character State Engine (4 states) ────────────────────────────────────

  BabyCharacterState get characterState {
    if (_currentMood == BabyMood.tired ||
        _currentMood == BabyMood.nauseous ||
        _currentMood == BabyMood.emotional) {
      return BabyCharacterState.sleepy;
    }
    if (_currentMood == BabyMood.hungry || _kickCount > 0 && _currentMood == null) {
      return BabyCharacterState.playful;
    }
    if (medsTotalCount > 0 && medsTakenCount == medsTotalCount ||
        _currentMood == BabyMood.happy) {
      return BabyCharacterState.happy;
    }
    if (_demoAlertActive) {
      return BabyCharacterState.sleepy;
    }
    return BabyCharacterState.waiting;
  }

  /// Resolves the baby asset need pose based on character state & mode.
  MaternalNeed get activePoseNeed {
    if (_costumeOverride != null) return _costumeOverride!;
    return switch (characterState) {
      BabyCharacterState.sleepy => MaternalNeed.rest, // Ghost / Snuggle
      BabyCharacterState.happy => MaternalNeed.vitamin, // Witch / Clap
      BabyCharacterState.playful => MaternalNeed.iron, // Vampire / Sailor
      BabyCharacterState.waiting => todayNeed,
    };
  }

  // ── AI Baby Thoughts (Optional NVIDIA NIM) ────────────────────────────────

  String _nvidiaApiKey;
  String get nvidiaApiKey => _nvidiaApiKey;
  bool get hasNvidiaApiKey => _nvidiaApiKey.isNotEmpty;

  String? _aiThought;
  bool _aiLoading = false;
  bool get aiLoading => _aiLoading;

  Future<void> saveNvidiaApiKey(String key) async {
    _nvidiaApiKey = key.trim();
    if (_nvidiaApiKey.isEmpty) _aiThought = null;
    notifyListeners();
    await _prefs.saveNvidiaApiKey(_nvidiaApiKey);
  }

  Future<bool> refreshAiThought() async {
    if (_nvidiaApiKey.isEmpty || _aiLoading) return false;
    _aiLoading = true;
    notifyListeners();
    final result = await AiThoughtService.generateBabyThought(
      apiKey: _nvidiaApiKey,
      momName: momDisplayName,
      babyName: babyDisplayName,
      isNewMom: isNewMom,
      week: currentWeek,
      ageMonths: _babyAgeMonths,
      waterCount: _waterCount,
      waterGoal: _waterGoal,
      kickCount: _kickCount,
      medsTaken: medsTakenCount,
      medsTotal: medsTotalCount,
      moodLabel: _currentMood?.label,
      craving: _cravingText,
      isHalloween: _isHalloween,
    );
    _aiLoading = false;
    if (result != null && result.isNotEmpty) {
      _aiThought = result;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  /// Dynamic cozy-spooky speech bubble message driven by real user data
  /// (and optional NVIDIA AI thought when configured).
  String get heroSpeechBubble {
    final mom = momDisplayName;
    if (_demoAlertActive) {
      final pending = _potions.where((p) => !p.takenToday).toList();
      final medName = pending.isNotEmpty ? pending.first.name : 'Morning Shield';
      return "$mom, time for my $medName potion! Let's power up together.";
    }
    if (_aiThought != null && _aiThought!.isNotEmpty) {
      return _aiThought!;
    }
    if (_currentMood != null) {
      return switch (_currentMood!) {
        BabyMood.tired =>
          'We worked hard today, $mom. Let’s take a cozy 15-minute rest.',
        BabyMood.happy =>
          _waterCount > 0
              ? '$_waterCount/$_waterGoal sips & your smile make our nursery glow, $mom!'
              : 'Your smile makes my little nursery glow, $mom!',
        BabyMood.nauseous =>
          'Take tiny sips of water, $mom — I’m right here with you.',
        BabyMood.hungry =>
          _cravingText.isNotEmpty
              ? 'Oho! $babyDisplayName wants $_cravingText too, $mom!'
              : 'Oho! Someone is craving a yummy treat, $mom!',
        BabyMood.backache =>
          'Put your feet up, $mom — sending you a gentle cozy hug.',
        BabyMood.emotional =>
          'It’s okay to feel all the feels, $mom. I’m right here with you.',
      };
    }
    if (medsTotalCount > 0 && medsTakenCount == medsTotalCount && _waterCount >= _waterGoal) {
      return 'Yay! All $_waterGoal sips & $medsTotalCount/$medsTotalCount done — thank you, $mom!';
    }
    if (_kickCount > 0) {
      return isNewMom
          ? '$_kickCount playful boops today, $mom! Playtime with you is the best.'
          : '$_kickCount little kicks felt today, $mom! Doing a happy dance in here.';
    }
    if (_waterCount > 0 && _waterCount < _waterGoal) {
      final left = _waterGoal - _waterCount;
      return '$_waterCount/$_waterGoal sips logged, $mom — just $left more to glow!';
    }
    if (medsTotalCount > 0 && medsTakenCount < medsTotalCount) {
      final itemWord = _isHalloween ? 'potion' : 'vitamin';
      final nextMed = _potions.firstWhere((p) => !p.takenToday).name;
      return isNewMom
          ? 'Hi $mom! Ready for your $nextMed $itemWord today?'
          : 'Energy feels sleepy — grab your $nextMed $itemWord whenever you’re free, $mom.';
    }
    return isNewMom
        ? 'Hi $mom! Cozy vibes only for us today.'
        : 'Week $currentWeek with you, $mom — tap below whenever you want to check in!';
  }

  // ── Legacy check-ins (kept for compatibility) ────────────────────────────

  Set<String> _completedCheckIns;
  Set<String> get completedCheckIns => Set.unmodifiable(_completedCheckIns);

  bool isChecked(String id) => _completedCheckIns.contains(id);

  MaternalNeed get todayNeed => NeedRotation.forDate(DateTime.now());
  MaternalNeed get thirdCheckIn => NeedRotation.thirdCheckIn(todayNeed);

  bool get allChecked {
    return isChecked(AppConstants.checkInWater) &&
        isChecked(AppConstants.checkInVitamin) &&
        isChecked(AppConstants.checkInNeed);
  }

  Future<void> toggleCheckIn(String id) async {
    final next = Set<String>.from(_completedCheckIns);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    _completedCheckIns = next;
    notifyListeners();
    await _prefs.saveTodayCheckIns(_completedCheckIns);
  }

  Future<void> clearTodayCheckIns() async {
    _completedCheckIns = {};
    _waterCount = 0;
    _kickCount = 0;
    _lastKickTime = null;
    _currentMood = null;
    _cravingText = '';
    _potions = _potions.map((p) => p.copyWith(takenToday: false)).toList();
    _isPaused = false;
    _currentTab = 0;
    notifyListeners();
    await _prefs.saveTodayCheckIns({});
    await _prefs.saveWaterCountToday(0);
    await _prefs.saveKicksToday(0, null);
    await _prefs.saveMoodToday(null, '');
    await _prefs.savePotions(_potions);
    await _prefs.saveIsPaused(false);
  }

  Future<void> eraseAll() async {
    _dueDate = null;
    _momName = '';
    _momStage = MomStage.expecting;
    _babyAgeMonths = 3;
    _nickname = '';
    _babyTone = AppConstants.defaultBabyTone;
    _isHalloween = true;
    _roomIndex = 0;
    _isPaused = false;
    _costumeOverride = null;
    _currentTab = 0;
    _completedCheckIns = {};
    _potions = PotionMed.defaultsFor(MomStage.expecting);
    _waterGoal = 8;
    _waterCount = 0;
    _kickCount = 0;
    _lastKickTime = null;
    _currentMood = null;
    _cravingText = '';
    _demoAlertActive = false;
    notifyListeners();
    await _prefs.clearAll();
  }

  static Future<AppState> load() async {
    final prefs = await PrefsService.create();
    return AppState._(prefs);
  }
}
