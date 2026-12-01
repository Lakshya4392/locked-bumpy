import 'dart:convert';
import 'dart:io';

/// Optional on-demand NVIDIA NIM client for personalized baby thought bubbles.
/// Only makes a network request when the user explicitly provides their own
/// NVIDIA API key (`nvapi-...`); otherwise the app stays 100% offline.
class AiThoughtService {
  AiThoughtService._();

  static const _endpoint =
      'https://integrate.api.nvidia.com/v1/chat/completions';
  static const _model = 'meta/llama-3.1-8b-instruct';

  static Future<String?> generateBabyThought({
    required String apiKey,
    required String momName,
    required String babyName,
    required bool isNewMom,
    required int week,
    required int ageMonths,
    required int waterCount,
    required int waterGoal,
    required int kickCount,
    required int medsTaken,
    required int medsTotal,
    required String? moodLabel,
    required String craving,
    required bool isHalloween,
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) return null;

    final stageText = isNewMom
        ? 'Newborn baby ($ageMonths months old)'
        : 'Pregnancy week $week of 40';
    final themeTone = isHalloween
        ? 'cozy-cute pastel Halloween nursery vibe'
        : 'warm gentle sunny nursery vibe';

    final prompt = '''
You are $babyName speaking warmly to your mom ($momName) in 1 short sentence (max 16 words, no emojis, no quotes).
Context:
- Stage: $stageText
- Water today: $waterCount/$waterGoal glasses
- Baby kicks/boops today: $kickCount
- Vitamins/potions taken: $medsTaken/$medsTotal
- Mom mood: ${moodLabel ?? 'calm'}${craving.isNotEmpty ? ', craving: $craving' : ''}
- Tone: $themeTone, encouraging and loving.
Reply with ONLY the single short sentence.
''';

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.postUrl(Uri.parse(_endpoint));
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $trimmedKey');
      req.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      req.add(
        utf8.encode(
          jsonEncode({
            'model': _model,
            'messages': [
              {'role': 'user', 'content': prompt},
            ],
            'max_tokens': 48,
            'temperature': 0.7,
          }),
        ),
      );
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List<dynamic>?;
      if (choices == null || choices.isEmpty) return null;
      final msg = choices.first['message'] as Map<String, dynamic>?;
      final content = (msg?['content'] as String? ?? '').trim();
      if (content.isEmpty) return null;
      return content.replaceAll('"', '').trim();
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
