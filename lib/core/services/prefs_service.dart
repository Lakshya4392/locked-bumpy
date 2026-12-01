import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../../domain/models/care_models.dart';

/// Thin wrapper around [SharedPreferences].
/// All data stays on-device — zero network calls, zero serialisation to any
/// remote destination.
class PrefsService {
  PrefsService._(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PrefsService._(prefs);
  }

  // ── Due date ─────────────────────────────────────────────────────────────

  DateTime? get dueDate {
    final raw = _prefs.getString(AppConstants.prefsDueDateKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveDueDate(DateTime date) =>
      _prefs.setString(AppConstants.prefsDueDateKey, _isoDate(date));

  // ── Mom & Stage ──────────────────────────────────────────────────────────

  String get momName => _prefs.getString(AppConstants.prefsMomNameKey) ?? '';

  Future<void> saveMomName(String value) =>
      _prefs.setString(AppConstants.prefsMomNameKey, value.trim());

  MomStage get momStage =>
      MomStage.fromId(_prefs.getString(AppConstants.prefsMomStageKey));

  Future<void> saveMomStage(MomStage stage) =>
      _prefs.setString(AppConstants.prefsMomStageKey, stage.id);

  int get babyAgeMonths =>
      _prefs.getInt(AppConstants.prefsBabyAgeMonthsKey) ?? 3;

  Future<void> saveBabyAgeMonths(int months) =>
      _prefs.setInt(AppConstants.prefsBabyAgeMonthsKey, months);

  // ── Mode & pause ─────────────────────────────────────────────────────────

  bool get isHalloween =>
      _prefs.getBool(AppConstants.prefsIsHalloweenKey) ?? true;

  Future<void> saveIsHalloween(bool value) =>
      _prefs.setBool(AppConstants.prefsIsHalloweenKey, value);

  int get roomIndex =>
      (_prefs.getInt(AppConstants.prefsRoomIndexKey) ?? 0).clamp(0, 2);

  Future<void> saveRoomIndex(int index) =>
      _prefs.setInt(AppConstants.prefsRoomIndexKey, index.clamp(0, 2));

  String get nvidiaApiKey =>
      _prefs.getString(AppConstants.prefsNvidiaApiKey) ?? '';

  Future<void> saveNvidiaApiKey(String key) =>
      _prefs.setString(AppConstants.prefsNvidiaApiKey, key.trim());

  bool get isPaused => _prefs.getBool(AppConstants.prefsIsPausedKey) ?? false;

  Future<void> saveIsPaused(bool value) =>
      _prefs.setBool(AppConstants.prefsIsPausedKey, value);

  // ── Nickname ─────────────────────────────────────────────────────────────

  String get nickname => _prefs.getString(AppConstants.prefsNicknameKey) ?? '';

  Future<void> saveNickname(String value) =>
      _prefs.setString(AppConstants.prefsNicknameKey, value.trim());

  String get babyTone =>
      _prefs.getString(AppConstants.prefsBabyToneKey) ??
      AppConstants.defaultBabyTone;

  Future<void> saveBabyTone(String value) =>
      _prefs.setString(AppConstants.prefsBabyToneKey, value);

  // ── Daily check-ins ──────────────────────────────────────────────────────

  Set<String> loadTodayCheckIns() {
    final savedDate = _prefs.getString(AppConstants.prefsCheckInDateKey);
    final today = _isoDate(DateTime.now());
    if (savedDate != today) return {};
    final raw = _prefs.getString(AppConstants.prefsCheckInIdsKey) ?? '';
    if (raw.isEmpty) return {};
    return raw.split(',').toSet();
  }

  Future<void> saveTodayCheckIns(Set<String> ids) async {
    final today = _isoDate(DateTime.now());
    await _prefs.setString(AppConstants.prefsCheckInDateKey, today);
    await _prefs.setString(AppConstants.prefsCheckInIdsKey, ids.join(','));
  }

  // ── Potions, Water, Kicks & Mood (daily reset for counts) ────────────────

  bool get _isSameCareDay {
    final saved = _prefs.getString(AppConstants.prefsCareDateKey);
    return saved == _isoDate(DateTime.now());
  }

  Future<void> _touchCareDay() async {
    final today = _isoDate(DateTime.now());
    final saved = _prefs.getString(AppConstants.prefsCareDateKey);
    if (saved != today) {
      await _prefs.setString(AppConstants.prefsCareDateKey, today);
      await _prefs.setInt(AppConstants.prefsWaterCountKey, 0);
      await _prefs.setInt(AppConstants.prefsKickCountKey, 0);
      await _prefs.setString(AppConstants.prefsLastKickIsoKey, '');
      await _prefs.setString(AppConstants.prefsMoodKey, '');
      await _prefs.setString(AppConstants.prefsCravingKey, '');
      final rawPotions = _prefs.getString(AppConstants.prefsPotionsJsonKey);
      final decoded = PotionMed.decodeList(rawPotions);
      if (decoded.isNotEmpty) {
        final reset = decoded.map((m) => m.copyWith(takenToday: false)).toList();
        await _prefs.setString(
          AppConstants.prefsPotionsJsonKey,
          PotionMed.encodeList(reset),
        );
      }
    }
  }

  int get waterGoal => _prefs.getInt(AppConstants.prefsWaterGoalKey) ?? 8;

  Future<void> saveWaterGoal(int goal) =>
      _prefs.setInt(AppConstants.prefsWaterGoalKey, goal);

  int get waterCountToday =>
      _isSameCareDay ? (_prefs.getInt(AppConstants.prefsWaterCountKey) ?? 0) : 0;

  Future<void> saveWaterCountToday(int count) async {
    await _touchCareDay();
    await _prefs.setInt(AppConstants.prefsWaterCountKey, count);
  }

  List<PotionMed> loadPotions(MomStage stage) {
    final raw = _prefs.getString(AppConstants.prefsPotionsJsonKey);
    final decoded = PotionMed.decodeList(raw);
    if (decoded.isEmpty) return PotionMed.defaultsFor(stage);
    if (!_isSameCareDay) {
      return decoded.map((m) => m.copyWith(takenToday: false)).toList();
    }
    return decoded;
  }

  Future<void> savePotions(List<PotionMed> potions) async {
    await _touchCareDay();
    await _prefs.setString(
      AppConstants.prefsPotionsJsonKey,
      PotionMed.encodeList(potions),
    );
  }

  int get kickCountToday =>
      _isSameCareDay ? (_prefs.getInt(AppConstants.prefsKickCountKey) ?? 0) : 0;

  DateTime? get lastKickTimeToday {
    if (!_isSameCareDay) return null;
    final raw = _prefs.getString(AppConstants.prefsLastKickIsoKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> saveKicksToday(int count, DateTime? lastTime) async {
    await _touchCareDay();
    await _prefs.setInt(AppConstants.prefsKickCountKey, count);
    await _prefs.setString(
      AppConstants.prefsLastKickIsoKey,
      lastTime?.toIso8601String() ?? '',
    );
  }

  BabyMood? get currentMoodToday => _isSameCareDay
      ? BabyMood.fromId(_prefs.getString(AppConstants.prefsMoodKey))
      : null;

  String get cravingTextToday => _isSameCareDay
      ? (_prefs.getString(AppConstants.prefsCravingKey) ?? '')
      : '';

  Future<void> saveMoodToday(BabyMood? mood, String craving) async {
    await _touchCareDay();
    await _prefs.setString(AppConstants.prefsMoodKey, mood?.id ?? '');
    await _prefs.setString(AppConstants.prefsCravingKey, craving.trim());
  }

  // ── Nuclear erase ────────────────────────────────────────────────────────

  Future<void> clearAll() => _prefs.clear();

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
