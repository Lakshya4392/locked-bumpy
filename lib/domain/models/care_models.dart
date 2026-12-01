import 'dart:convert';

/// Mom's current stage selected in onboarding.
enum MomStage {
  expecting,
  newMom;

  String get id => name;

  static MomStage fromId(String? raw) {
    return raw == 'newMom' ? MomStage.newMom : MomStage.expecting;
  }
}

/// Visual character state for the baby on the Home Hub.
enum BabyCharacterState {
  waiting,
  happy,
  sleepy,
  playful,
}

/// Quick mood / craving check-in options (2x3 visual grid).
enum BabyMood {
  happy(id: 'happy', emoji: '✨', label: 'Happy'),
  tired(id: 'tired', emoji: '😴', label: 'Tired'),
  nauseous(id: 'nauseous', emoji: '🍃', label: 'Nauseous'),
  backache(id: 'backache', emoji: '⚡', label: 'Backache'),
  hungry(id: 'hungry', emoji: '🥣', label: 'Hungry'),
  emotional(id: 'emotional', emoji: '💛', label: 'Emotional');

  final String id;
  final String emoji;
  final String label;

  const BabyMood({
    required this.id,
    required this.emoji,
    required this.label,
  });

  static BabyMood? fromId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final m in values) {
      if (m.id == id) return m;
    }
    return null;
  }
}

/// A daily medicine or vitamin "Magic Potion" entry.
class PotionMed {
  final String id;
  final String name;
  final String timeLabel;
  final bool takenToday;

  const PotionMed({
    required this.id,
    required this.name,
    required this.timeLabel,
    this.takenToday = false,
  });

  PotionMed copyWith({
    String? id,
    String? name,
    String? timeLabel,
    bool? takenToday,
  }) {
    return PotionMed(
      id: id ?? this.id,
      name: name ?? this.name,
      timeLabel: timeLabel ?? this.timeLabel,
      takenToday: takenToday ?? this.takenToday,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'timeLabel': timeLabel,
    'takenToday': takenToday,
  };

  factory PotionMed.fromJson(Map<String, dynamic> json) {
    return PotionMed(
      id: json['id'] as String? ?? 'med',
      name: json['name'] as String? ?? 'Prenatal Vitamin',
      timeLabel: json['timeLabel'] as String? ?? '9:00 AM',
      takenToday: json['takenToday'] as bool? ?? false,
    );
  }

  static List<PotionMed> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => PotionMed.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String encodeList(List<PotionMed> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<PotionMed> defaultsFor(MomStage stage) {
    if (stage == MomStage.newMom) {
      return const [
        PotionMed(
          id: 'postnatal_vit',
          name: 'Postnatal Vitamin',
          timeLabel: '9:00 AM',
        ),
        PotionMed(
          id: 'iron_boost',
          name: 'Iron & Recovery',
          timeLabel: '2:00 PM',
        ),
      ];
    }
    return const [
      PotionMed(
        id: 'prenatal_vit',
        name: 'Prenatal Vitamin',
        timeLabel: '9:00 AM',
      ),
      PotionMed(
        id: 'folic_shield',
        name: 'Folic Acid / Iron',
        timeLabel: '2:00 PM',
      ),
    ];
  }
}

/// Weekly cozy-spooky growth comparison and mom tips.
class SpookyGrowth {
  final int minWeek;
  final int maxWeek;
  final String title;
  final String emoji;
  final String sizeLabel;
  final String babyNote;
  final String momTip;

  const SpookyGrowth({
    required this.minWeek,
    required this.maxWeek,
    required this.title,
    required this.emoji,
    required this.sizeLabel,
    required this.babyNote,
    required this.momTip,
  });

  static const List<SpookyGrowth> milestones = [
    SpookyGrowth(
      minWeek: 1,
      maxWeek: 7,
      title: 'Tiny Star Seed',
      emoji: '✨',
      sizeLabel: 'Poppy Seed',
      babyNote: "I'm just getting cozy in here, Mom!",
      momTip: 'Sip water gently and take your prenatal shield.',
    ),
    SpookyGrowth(
      minWeek: 8,
      maxWeek: 11,
      title: 'Candy Corn',
      emoji: '🍬',
      sizeLabel: '1.6 cm',
      babyNote: 'Tiny fingers and toes are starting to form!',
      momTip: 'Small snacks help keep queasy waves calm.',
    ),
    SpookyGrowth(
      minWeek: 12,
      maxWeek: 15,
      title: "Witch's Plum",
      emoji: '🫐',
      sizeLabel: '5.4 cm',
      babyNote: 'I can wiggle and stretch inside my cozy den.',
      momTip: 'A gentle stretch and fresh air feel great now.',
    ),
    SpookyGrowth(
      minWeek: 16,
      maxWeek: 23,
      title: 'Mini Pumpkin',
      emoji: '🎃',
      sizeLabel: '11.6 cm',
      babyNote: 'I hear your voice — keep talking to me, Mom!',
      momTip: 'Stay hydrated and prop your feet up when tired.',
    ),
    SpookyGrowth(
      minWeek: 24,
      maxWeek: 31,
      title: 'Friendly Fruit Bat',
      emoji: '🦇',
      sizeLabel: '30 cm',
      babyNote: 'Practicing little stretches and cozy naps!',
      momTip: 'Side-sleeping with a pillow keeps both of us comfy.',
    ),
    SpookyGrowth(
      minWeek: 32,
      maxWeek: 42,
      title: 'Haunted Coconut',
      emoji: '🥥',
      sizeLabel: '42 cm',
      babyNote: "Getting plump and ready to meet you soon!",
      momTip: 'Rest often and keep your water bottle close by.',
    ),
  ];

  static SpookyGrowth forWeek(int week) {
    for (final m in milestones) {
      if (week >= m.minWeek && week <= m.maxWeek) return m;
    }
    return milestones.last;
  }

  static SpookyGrowth forNewMom(int months) {
    return SpookyGrowth(
      minWeek: 0,
      maxWeek: 24,
      title: months <= 3
          ? 'Snuggly Moonbeam'
          : months <= 8
          ? 'Giggling Pumpkin'
          : 'Little Explorer',
      emoji: months <= 3 ? '🌙' : '🎃',
      sizeLabel: '$months ${months == 1 ? 'Month' : 'Months'} Old',
      babyNote: 'Growing stronger every day with your love, Mom!',
      momTip: 'Your recovery matters too — sip water & rest when you can.',
    );
  }
}
