import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:google_generative_ai/google_generative_ai.dart';

import '../core/constants/api_constants.dart';
import '../models/evidence_item.dart';
import '../models/suspect_character.dart';
import '../models/suspect_profile.dart';

/// Gemini API kullanarak dinamik senaryo üreten servis.
/// Her çağrıda tamamen yeni bir şüpheli, hikaye, kanıt ve oyun profili üretir.
class ScenarioGeneratorService {
  ScenarioGeneratorService._();
  static final ScenarioGeneratorService instance =
      ScenarioGeneratorService._();

  static const _generatorPromptTr = '''
Sen bir dedektif oyunu için senaryo tasarımcısısın. Tamamen yeni ve özgün bir sorgu senaryosu oluştur.

KRİTİK TUTARLILIK KURALI:
- Topics map'i: hangi konuda yalan söyleneceğinin MUTLAK doğruluk kaynağıdır.
- "lies" dizisi: yalan topic'lerinin HER BİRİ için, karakterin söyleyeceği somut yalan cümlesi/iddiası.
- "truths" dizisi: doğru topic'lerinin HER BİRİ için, karakterin söyleyeceği somut doğru cümlesi/iddiası.
- "evidenceLinks": HER kanıtın HANGİ yalan topic'ini çürüttüğü ve neden çürüttüğü.
- Yalanlar, "secretTruth" ile mantıksal olarak ÇELİŞMELİ (gizli gerçeği örtmeli).
- Doğrular, "secretTruth" ile ÇELİŞMEMELİ (zararsız/masum gerçekler).

Senaryo şu kurallara uymalı:
- Türkiye'de geçen gerçekçi bir suç/olay olmalı
- Şüphelinin gizli bir suçu/yalanı olmalı
- 3 kanıt olmalı (2 kilit kanıt, 1 normal)
- Her kanıtın şüpheliyi köşeye sıkıştıracak bir bağlantısı olmalı
- Zorluk seviyesi 1-5 arasında olmalı
- Konuşma topic'leri İngilizce snake_case olmalı
- En az 2 yalan topic'i, en az 1 doğru topic'i + "general" (doğru) olmalı

ZORLUK SEVİYESİ SEÇ (rastgele 1-5 arası):
1 = Kolay (korkak, çabuk panikler)
2 = Kolay-Orta (kibar ama tutarsız)
3 = Orta (sakin ama baskıda kırılır)
4 = Zor (soğukkanlı, teknik)
5 = Çok Zor (manipülatif, her soruya soruyla karşılık)

Yanıtını şu JSON formatında ver:
{
  "name": "Karakter Adı",
  "storyTitle": "Vaka Başlığı",
  "storySummary": "2-3 cümle özet",
  "emoji": "tek emoji",
  "difficultyLevel": 1-5,
  "secretTruth": "Karakterin aslında ne yaptığı (gizli, oyuncuya gösterilmez)",
  "personality": "Karakterin kişilik özellikleri ve konuşma tarzı",
  "topics": {
    "topic_key_1": true,
    "topic_key_2": false,
    "topic_key_3": true,
    "general": false
  },
  "lies": [
    { "topic": "topic_key_1", "claim": "Bu konuda karakterin ısrarla söyleyeceği somut yalan cümlesi (tek cümle)." },
    { "topic": "topic_key_3", "claim": "Bu konuda karakterin söyleyeceği ikinci somut yalan cümlesi." }
  ],
  "truths": [
    { "topic": "topic_key_2", "claim": "Bu konuda doğru söyleyeceği zararsız gerçek (tek cümle)." }
  ],
  "evidenceLinks": [
    { "evidenceId": "evidence_id_1", "refutesTopic": "topic_key_1", "explanation": "Bu kanıt topic_key_1 yalanını neden çürütüyor (1 cümle)." },
    { "evidenceId": "evidence_id_2", "refutesTopic": "topic_key_3", "explanation": "Bu kanıt topic_key_3 yalanını neden çürütüyor (1 cümle)." }
  ],
  "weakTopics": ["topic_key_1", "topic_key_3"],
  "caseFile": {
    "incidentDate": "Tarih ve saat",
    "location": "Yer, İlçe / Şehir",
    "investigationSummary": "Detaylı soruşturma özeti (4-5 cümle)",
    "keyEvidenceNotes": ["Not 1", "Not 2", "Not 3", "Not 4"],
    "victimName": "Mağdur adı"
  },
  "evidence": [
    {
      "id": "evidence_id_1",
      "name": "Kanıt Adı",
      "description": "Kanıt açıklaması",
      "emoji": "emoji",
      "isKeyEvidence": true,
      "stressImpact": 20
    },
    {
      "id": "evidence_id_2",
      "name": "Kanıt Adı",
      "description": "Kanıt açıklaması",
      "emoji": "emoji",
      "isKeyEvidence": true,
      "stressImpact": 18
    },
    {
      "id": "evidence_id_3",
      "name": "Kanıt Adı",
      "description": "Kanıt açıklaması",
      "emoji": "emoji",
      "isKeyEvidence": false,
      "stressImpact": 10
    }
  ]
}

KURALLAR:
- "lies" dizisindeki her öğenin "topic" değeri, "topics" map'inde MUTLAKA true olmalı.
- "truths" dizisindeki her öğenin "topic" değeri, "topics" map'inde MUTLAKA false olmalı.
- "evidenceLinks" içindeki her "refutesTopic" değeri, "lies" dizisindeki topic'lerden biri olmalı.
- "weakTopics" yalnızca "topics" map'inde true olan anahtarlardan seçilmeli.
- stressImpact değerleri: kilit kanıtlar için 15-25 arası, normal kanıtlar için 8-12 arası bir tam sayı.

Sadece JSON döndür, başka metin yazma. Her seferinde tamamen farklı ve yaratıcı bir senaryo üret.
''';

  static const _generatorPromptEn = '''
You are a scenario designer for a detective interrogation game. Create a completely new and original interrogation scenario.

CRITICAL CONSISTENCY RULE:
- The "topics" map is the ABSOLUTE source of truth for which topic is a lie.
- "lies" array: for EACH lie topic, provide the concrete lie statement the character will insist on.
- "truths" array: for EACH truth topic, provide the concrete truthful statement the character will say.
- "evidenceLinks": for EACH evidence, which lie topic it refutes and why.
- Lies must LOGICALLY CONTRADICT "secretTruth" (to cover up the hidden truth).
- Truths must NOT contradict "secretTruth" (harmless/innocent facts).

The scenario must follow these rules:
- It should be a realistic crime/incident set in an English-speaking country
- The suspect must have a hidden crime/lie
- There must be 3 pieces of evidence (2 key evidence, 1 normal)
- Each piece of evidence must have a connection that corners the suspect
- Difficulty level must be between 1-5
- Conversation topics must be in English snake_case
- At least 2 lie topics, at least 1 truth topic + "general" (truth)

CHOOSE A DIFFICULTY LEVEL (random between 1-5):
1 = Easy (cowardly, panics quickly)
2 = Easy-Medium (polite but inconsistent)
3 = Medium (calm but breaks under pressure)
4 = Hard (cool-headed, technical)
5 = Very Hard (manipulative, answers questions with questions)

All text content (name, storyTitle, storySummary, personality, secretTruth, lies, truths, evidence names/descriptions, caseFile) MUST be in English.

Return your answer in this JSON format:
{
  "name": "Character Name",
  "storyTitle": "Case Title",
  "storySummary": "2-3 sentence summary",
  "emoji": "single emoji",
  "difficultyLevel": 1-5,
  "secretTruth": "What the character actually did (secret, not shown to player)",
  "personality": "Character personality traits and speaking style",
  "topics": {
    "topic_key_1": true,
    "topic_key_2": false,
    "topic_key_3": true,
    "general": false
  },
  "lies": [
    { "topic": "topic_key_1", "claim": "The concrete lie the character insists on for this topic (one sentence)." },
    { "topic": "topic_key_3", "claim": "The second concrete lie for this topic." }
  ],
  "truths": [
    { "topic": "topic_key_2", "claim": "The harmless truth the character will admit here (one sentence)." }
  ],
  "evidenceLinks": [
    { "evidenceId": "evidence_id_1", "refutesTopic": "topic_key_1", "explanation": "Why this evidence refutes the topic_key_1 lie (one sentence)." },
    { "evidenceId": "evidence_id_2", "refutesTopic": "topic_key_3", "explanation": "Why this evidence refutes the topic_key_3 lie (one sentence)." }
  ],
  "weakTopics": ["topic_key_1", "topic_key_3"],
  "caseFile": {
    "incidentDate": "Date and time",
    "location": "Place, City / Country",
    "investigationSummary": "Detailed investigation summary (4-5 sentences)",
    "keyEvidenceNotes": ["Note 1", "Note 2", "Note 3", "Note 4"],
    "victimName": "Victim name"
  },
  "evidence": [
    {
      "id": "evidence_id_1",
      "name": "Evidence Name",
      "description": "Evidence description",
      "emoji": "emoji",
      "isKeyEvidence": true,
      "stressImpact": 20
    },
    {
      "id": "evidence_id_2",
      "name": "Evidence Name",
      "description": "Evidence description",
      "emoji": "emoji",
      "isKeyEvidence": true,
      "stressImpact": 18
    },
    {
      "id": "evidence_id_3",
      "name": "Evidence Name",
      "description": "Evidence description",
      "emoji": "emoji",
      "isKeyEvidence": false,
      "stressImpact": 10
    }
  ]
}

RULES:
- Each "topic" in "lies" MUST be true in the "topics" map.
- Each "topic" in "truths" MUST be false in the "topics" map.
- Each "refutesTopic" in "evidenceLinks" MUST be one of the topics in "lies".
- "weakTopics" must be selected only from keys that are true in "topics".
- stressImpact values: integer between 15-25 for key evidence, 8-12 for normal evidence.

Return only JSON, do not write any other text. Generate a completely different and creative scenario each time.
''';

  static const _models = [
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
    'gemini-3-flash-preview',
  ];

  GenerativeModel _createModel(String modelName) {
    return GenerativeModel(
      model: modelName,
      apiKey: ApiConstants.geminiApiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
      ),
      safetySettings: [
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.none),
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.none),
        SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.high),
        SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.none),
      ],
    );
  }

  /// Yeni bir senaryo üretir.
  /// [languageCode] 'tr' veya 'en' olabilir.
  Future<SuspectCharacter> generateScenario({
    String languageCode = 'tr',
  }) async {
    for (var i = 0; i < _models.length; i++) {
      try {
        return await _tryGenerate(languageCode, _models[i]);
      } on GenerativeAIException catch (e) {
        final msg = e.message.toLowerCase();
        final isRetryable = msg.contains('quota') ||
            msg.contains('resource_exhausted') ||
            msg.contains('429') ||
            msg.contains('503') ||
            msg.contains('overloaded') ||
            msg.contains('high demand') ||
            msg.contains('unavailable');
        if (isRetryable && i < _models.length - 1) continue;
        throw Exception(languageCode == 'tr'
            ? (isRetryable
                ? 'API kotası doldu. Biraz bekleyip tekrar dene.'
                : 'AI bağlantı hatası. Lütfen tekrar dene.')
            : (isRetryable
                ? 'API quota exceeded. Wait a moment and try again.'
                : 'AI connection error. Please try again.'));
      }
    }
    throw Exception(languageCode == 'tr'
        ? 'Tüm modellerin kotası doldu. Daha sonra tekrar dene.'
        : 'All model quotas exceeded. Try again later.');
  }

  Future<SuspectCharacter> _tryGenerate(
      String languageCode, String modelName) async {
    final model = _createModel(modelName);
    final prompt =
        languageCode == 'tr' ? _generatorPromptTr : _generatorPromptEn;

    try {
      final response = await model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 45));
      final text = response.text;

      if (text == null || text.isEmpty) {
        throw Exception(languageCode == 'tr'
            ? 'Senaryo üretilemedi: boş yanıt'
            : 'Could not generate scenario: empty response');
      }

      final Map<String, dynamic> json;
      try {
        json = jsonDecode(text) as Map<String, dynamic>;
      } on FormatException {
        throw Exception(languageCode == 'tr'
            ? 'Senaryo verisi okunamadı. Tekrar dene.'
            : 'Could not parse scenario data. Try again.');
      }

      return _parseScenario(json, languageCode);
    } on TimeoutException {
      throw Exception(languageCode == 'tr'
          ? 'Senaryo üretimi zaman aşımına uğradı. Tekrar dene.'
          : 'Scenario generation timed out. Try again.');
    }
  }

  SuspectCharacter _parseScenario(
      Map<String, dynamic> json, String languageCode) {
    final id = 'generated_${DateTime.now().millisecondsSinceEpoch}';
    final difficultyLevel =
        ((json['difficultyLevel'] as num?)?.toInt() ?? 3).clamp(1, 5);

    // Topic lie map
    final topicsRaw = json['topics'] as Map<String, dynamic>? ?? {};
    final topicLieMap = topicsRaw.map(
      (key, value) => MapEntry(key, value == true),
    );
    if (!topicLieMap.containsKey('general')) {
      topicLieMap['general'] = false;
    }

    // Weak topics — topicLieMap'te olmayan key'leri filtrele
    final weakTopics = (json['weakTopics'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((t) => topicLieMap[t] == true)
            .toList() ??
        [];

    // Evidence
    final evidenceRaw = json['evidence'] as List<dynamic>? ?? [];
    final evidenceStressMap = <String, int>{};
    final evidenceItems = evidenceRaw.map((e) {
      final map = e as Map<String, dynamic>;
      final eid = map['id'] as String? ?? 'ev_${Random().nextInt(99999)}';
      final impact = (map['stressImpact'] as num?)?.toInt() ?? 12;
      evidenceStressMap[eid] = impact;
      return EvidenceItem(
        id: eid,
        name: map['name'] as String? ??
            (languageCode == 'tr' ? 'Kanıt' : 'Evidence'),
        description: map['description'] as String? ?? '',
        emoji: map['emoji'] as String? ?? '📎',
        isKeyEvidence: map['isKeyEvidence'] == true,
      );
    }).toList();

    // Difficulty → game params
    final params = _difficultyParams(difficultyLevel);

    // Lies, truths, evidence links (tutarlılık için)
    final liesList = _extractClaims(json['lies']);
    final truthsList = _extractClaims(json['truths']);
    final evidenceLinks = _extractEvidenceLinks(json['evidenceLinks']);

    // Topic → yalan/doğru gruplamaları (system prompt için net liste)
    final lieTopics =
        topicLieMap.entries.where((e) => e.value).map((e) => e.key).toList();
    final truthTopics =
        topicLieMap.entries.where((e) => !e.value).map((e) => e.key).toList();

    // System prompt
    final personality = json['personality'] as String? ?? '';
    final secretTruth = json['secretTruth'] as String? ?? '';
    final name = json['name'] as String? ??
        (languageCode == 'tr' ? 'Şüpheli' : 'Suspect');

    final liesBlock = _formatClaimsForPrompt(liesList, languageCode);
    final truthsBlock = _formatClaimsForPrompt(truthsList, languageCode);
    final evidenceBlock =
        _formatEvidenceLinksForPrompt(evidenceLinks, languageCode);

    final String systemPrompt;
    if (languageCode == 'tr') {
      systemPrompt =
          'Sen "$name" adında bir şüphelisin ve sorgulanıyorsun. '
          'GİZLİ GERÇEK (oyuncuya asla söyleme): $secretTruth '
          'KİŞİLİK: $personality\n\n'
          'YALAN SÖYLEYECEĞİN KONULAR: ${lieTopics.isEmpty ? "yok" : lieTopics.join(", ")}. '
          'Bu konularda ısrarla yalan söyle, gerçeği asla kabul etme, kanıt gösterilmedikçe yalanından dönme.\n'
          'DOĞRU SÖYLEYECEĞİN KONULAR: ${truthTopics.isEmpty ? "yok" : truthTopics.join(", ")}. '
          'Bu konularda sakin ve dürüst yanıt ver.\n\n'
          '${liesBlock.isEmpty ? "" : "SOMUT YALANLAR (bu konular sorulduğunda ısrarla savun):\n$liesBlock\n"}'
          '${truthsBlock.isEmpty ? "" : "SOMUT DOĞRULAR (bu konular sorulduğunda açıkça söyle):\n$truthsBlock\n"}'
          '${evidenceBlock.isEmpty ? "" : "KANIT-YALAN BAĞLANTILARI (oyuncu bu kanıtlardan birini gösterdiğinde panikle, yalanını sürdürmekte zorlan):\n$evidenceBlock\n"}'
          '\nYANIT FORMATI (kesin uyulacak): '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic alanı ZORUNLU ve yukarıdaki listelerden biri olmalı: ${topicLieMap.keys.join(", ")}. '
          'Cevabın hangi konu hakkındaysa o topic anahtarını yaz; yalan söylediğin konularda ASLA truth topic işaretleme. '
          'confidence: yalan söylerken 0.3-0.6, doğru söylerken 0.7-0.95. '
          'Tüm cevaplarını Türkçe ver. Karakter dışına asla çıkma.';
    } else {
      systemPrompt =
          'You are a suspect named "$name" being interrogated. '
          'SECRET TRUTH (never reveal to player): $secretTruth '
          'PERSONALITY: $personality\n\n'
          'TOPICS YOU WILL LIE ABOUT: ${lieTopics.isEmpty ? "none" : lieTopics.join(", ")}. '
          'Lie persistently about these; never admit the truth unless confronted with evidence.\n'
          'TOPICS YOU WILL TELL THE TRUTH ABOUT: ${truthTopics.isEmpty ? "none" : truthTopics.join(", ")}. '
          'Answer calmly and honestly for these.\n\n'
          '${liesBlock.isEmpty ? "" : "CONCRETE LIES (defend these when asked):\n$liesBlock\n"}'
          '${truthsBlock.isEmpty ? "" : "CONCRETE TRUTHS (state these clearly when asked):\n$truthsBlock\n"}'
          '${evidenceBlock.isEmpty ? "" : "EVIDENCE-LIE LINKS (panic when the player presents one of these; struggle to maintain your lie):\n$evidenceBlock\n"}'
          '\nRESPONSE FORMAT (must follow exactly): '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'The topic field is REQUIRED and must be one of: ${topicLieMap.keys.join(", ")}. '
          'Pick the topic key that matches what you are talking about; NEVER mark a lie topic as a truth topic or vice versa. '
          'confidence: 0.3-0.6 when lying, 0.7-0.95 when telling the truth. '
          'All answers must be in English. Never break character.';
    }

    // Case file
    final cfRaw = json['caseFile'] as Map<String, dynamic>? ?? {};
    final caseFile = CaseFile(
      incidentDate: cfRaw['incidentDate'] as String? ?? '-',
      location: cfRaw['location'] as String? ?? '-',
      investigationSummary: cfRaw['investigationSummary'] as String? ?? '-',
      keyEvidenceNotes: (cfRaw['keyEvidenceNotes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      victimName: cfRaw['victimName'] as String? ?? '-',
    );

    return SuspectCharacter(
      id: id,
      name: name,
      storyTitle: json['storyTitle'] as String? ??
          (languageCode == 'tr' ? 'Gizemli Vaka' : 'Mysterious Case'),
      storySummary: json['storySummary'] as String? ?? '',
      systemPrompt: systemPrompt,
      emoji: json['emoji'] as String? ?? '🔍',
      difficultyLevel: difficultyLevel,
      caseFile: caseFile,
      profile: SuspectProfile(
        topicLieMap: topicLieMap,
        weakTopics: weakTopics,
        baseStress: params['baseStress']!,
        confessionThreshold: params['confessionThreshold']!,
        evidenceStressMap: evidenceStressMap,
        lieCaughtStressDelta: params['lieCaughtStressDelta']!,
        wrongAccusationStressDelta: params['wrongAccusationStressDelta']!,
        naturalStressPerMessage: params['naturalStressPerMessage']!,
        passiveStressCap: params['passiveStressCap']!,
      ),
      availableEvidence: evidenceItems,
    );
  }

  Map<String, int> _difficultyParams(int level) {
    return switch (level) {
      1 => {
          'baseStress': 15,
          'confessionThreshold': 80,
          'lieCaughtStressDelta': 22,
          'wrongAccusationStressDelta': -10,
          'naturalStressPerMessage': 3,
          'passiveStressCap': 50,
        },
      2 => {
          'baseStress': 10,
          'confessionThreshold': 85,
          'lieCaughtStressDelta': 18,
          'wrongAccusationStressDelta': -12,
          'naturalStressPerMessage': 2,
          'passiveStressCap': 50,
        },
      3 => {
          'baseStress': 10,
          'confessionThreshold': 90,
          'lieCaughtStressDelta': 15,
          'wrongAccusationStressDelta': -12,
          'naturalStressPerMessage': 2,
          'passiveStressCap': 55,
        },
      4 => {
          'baseStress': 5,
          'confessionThreshold': 95,
          'lieCaughtStressDelta': 12,
          'wrongAccusationStressDelta': -15,
          'naturalStressPerMessage': 1,
          'passiveStressCap': 55,
        },
      _ => {
          'baseStress': 5,
          'confessionThreshold': 100,
          'lieCaughtStressDelta': 10,
          'wrongAccusationStressDelta': -15,
          'naturalStressPerMessage': 1,
          'passiveStressCap': 60,
        },
    };
  }

  /// {topic, claim} öğelerinden oluşan listeyi güvenli şekilde parse eder.
  List<_Claim> _extractClaims(dynamic raw) {
    if (raw is! List) return const [];
    final result = <_Claim>[];
    for (final item in raw) {
      if (item is Map) {
        final topic = item['topic']?.toString() ?? '';
        final claim = item['claim']?.toString() ?? '';
        if (topic.isNotEmpty && claim.isNotEmpty) {
          result.add(_Claim(topic: topic, claim: claim));
        }
      }
    }
    return result;
  }

  List<_EvidenceLink> _extractEvidenceLinks(dynamic raw) {
    if (raw is! List) return const [];
    final result = <_EvidenceLink>[];
    for (final item in raw) {
      if (item is Map) {
        final eid = item['evidenceId']?.toString() ?? '';
        final refutes = item['refutesTopic']?.toString() ?? '';
        final explanation = item['explanation']?.toString() ?? '';
        if (eid.isNotEmpty && refutes.isNotEmpty) {
          result.add(_EvidenceLink(
            evidenceId: eid,
            refutesTopic: refutes,
            explanation: explanation,
          ));
        }
      }
    }
    return result;
  }

  String _formatClaimsForPrompt(List<_Claim> claims, String languageCode) {
    if (claims.isEmpty) return '';
    return claims
        .map((c) => '- [${c.topic}] ${c.claim}')
        .join('\n');
  }

  String _formatEvidenceLinksForPrompt(
      List<_EvidenceLink> links, String languageCode) {
    if (links.isEmpty) return '';
    return links.map((l) {
      final exp = l.explanation.isEmpty ? '' : ' — ${l.explanation}';
      return '- ${l.evidenceId} → ${l.refutesTopic}$exp';
    }).join('\n');
  }
}

class _Claim {
  final String topic;
  final String claim;
  const _Claim({required this.topic, required this.claim});
}

class _EvidenceLink {
  final String evidenceId;
  final String refutesTopic;
  final String explanation;
  const _EvidenceLink({
    required this.evidenceId,
    required this.refutesTopic,
    required this.explanation,
  });
}
