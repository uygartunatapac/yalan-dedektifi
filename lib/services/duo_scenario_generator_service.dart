import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../core/constants/api_constants.dart';
import '../models/duo_case.dart';
import '../models/evidence_item.dart';
import '../models/suspect_character.dart';
import '../models/suspect_profile.dart';
import '../models/witness_character.dart';

class DuoScenarioGeneratorService {
  DuoScenarioGeneratorService._();
  static final DuoScenarioGeneratorService instance =
      DuoScenarioGeneratorService._();

  static const _promptTr = '''
Sen bir dedektif oyunu için İKİLİ SORGU senaryosu tasarımcısısın.
2 şüpheli + 1 tanık içeren tamamen yeni ve özgün bir soruşturma senaryosu oluştur.

KRİTİK TUTARLILIK KURALI (oyunun adaletli çalışması için zorunlu):
- Her şüpheli için "topics" map'i hangi konuda yalan söyleyeceğinin MUTLAK doğruluk kaynağıdır.
- "lieClaims": topics'te true olan HER topic için, o şüphelinin söyleyeceği somut yalan cümlesi.
- "truthClaims": topics'te false olan HER topic için, o şüphelinin söyleyeceği somut doğru cümlesi.
- "evidenceLinks": her kanıtın, HANGİ şüphelinin HANGİ yalan topic'ini çürüttüğü.
- Suçlunun yalanları "secretTruth" ile çelişmeli (suçunu örtmeli).
- Masumun yalanları sadece küçük özel sırları için olmalı (suçla ilgisiz).

KURALLAR:
- Türkiye'de geçen gerçekçi bir suç/olay
- 2 şüpheli olacak — biri SUÇLU, diğeri MASUM
- 1 tanık olacak — olaya tanıklık etmiş ama suçlu değil
- 4 kanıt olacak (3 kilit, 1 normal)
- Her kanıtın suçluyu ve masumu farklı şekilde etkilemesi lazım
- Masum şüphelinin de gizlediği küçük bir şeyi olmalı (ama suçla ilgisi yok)
- Zorluk seviyesi 2-4 arası olacak
- Topic key'leri İngilizce snake_case olmalı
- Her şüphelinin en az 2 yalan topic'i + en az 1 doğru topic'i + "general" (doğru) olmalı

Yanıtını şu JSON formatında ver:
{
  "title": "Vaka Başlığı",
  "summary": "3-4 cümle vaka özeti",
  "difficultyLevel": 2-4,
  "caseFile": {
    "incidentDate": "Tarih",
    "location": "Yer, İlçe / Şehir",
    "investigationSummary": "Detaylı soruşturma özeti (5-6 cümle)",
    "keyEvidenceNotes": ["Not 1", "Not 2", "Not 3", "Not 4", "Not 5"],
    "victimName": "Mağdur adı"
  },
  "suspect1": {
    "name": "İsim ve Meslek",
    "storyTitle": "Kısa rol açıklaması",
    "storySummary": "2 cümle açıklama",
    "emoji": "tek emoji",
    "isGuilty": false,
    "secretTruth": "Bu kişi aslında ne yapıyor / gizliyor",
    "personality": "Kişilik ve konuşma tarzı detayları",
    "lies": "Özet: hangi konularda yalan söylüyor ve neden",
    "truths": "Özet: hangi konularda doğruyu söylüyor",
    "deflection": "Suçu diğerine nasıl yönlendiriyor (somut cümle)",
    "lieClaims": [
      { "topic": "topic_1", "claim": "Bu konuda ısrarla savunacağı somut yalan cümlesi." }
    ],
    "truthClaims": [
      { "topic": "topic_2", "claim": "Bu konuda söyleyeceği zararsız gerçek." }
    ],
    "topics": { "topic_1": true, "topic_2": false, "general": false },
    "weakTopics": ["topic_1"]
  },
  "suspect2": {
    "name": "İsim ve Meslek",
    "storyTitle": "Kısa rol açıklaması",
    "storySummary": "2 cümle açıklama",
    "emoji": "tek emoji",
    "isGuilty": true,
    "secretTruth": "Bu kişi aslında ne yaptı (detaylı suç anlatımı)",
    "personality": "Kişilik ve konuşma tarzı detayları",
    "lies": "Özet: hangi konularda yalan söylüyor ve neden",
    "truths": "Özet: hangi konularda doğruyu söylüyor",
    "deflection": "Suçu diğerine nasıl yönlendiriyor (somut cümle)",
    "lieClaims": [
      { "topic": "topic_1", "claim": "Bu konuda ısrarla savunacağı somut yalan cümlesi." }
    ],
    "truthClaims": [
      { "topic": "topic_2", "claim": "Bu konuda söyleyeceği zararsız gerçek." }
    ],
    "topics": { "topic_1": true, "topic_2": false, "general": false },
    "weakTopics": ["topic_1"]
  },
  "witness": {
    "name": "İsim",
    "emoji": "tek emoji",
    "role": "Meslek/rol",
    "observations": "Tanığın bildiği ve gördüğü her şey madde madde (en az 5 madde)"
  },
  "evidence": [
    {
      "id": "evidence_id",
      "name": "Kanıt Adı",
      "description": "Kanıt açıklaması",
      "emoji": "emoji",
      "isKeyEvidence": true,
      "s1StressImpact": 8,
      "s2StressImpact": 22
    }
  ],
  "evidenceLinks": [
    { "evidenceId": "evidence_id", "suspectId": "suspect2", "refutesTopic": "topic_1", "explanation": "Bu kanıt şüpheli 2'nin topic_1 yalanını neden çürütüyor (1 cümle)." }
  ]
}

ÖNEMLİ:
- s1StressImpact: Kanıtın şüpheli 1 üzerindeki stres etkisi
- s2StressImpact: Kanıtın şüpheli 2 üzerindeki stres etkisi
- Suçlu şüphelide kilit kanıtlar 18-25 stres, masumda 5-10 stres vermelidir
- "lieClaims" içindeki her topic, ilgili şüphelinin "topics" map'inde MUTLAKA true olmalı.
- "truthClaims" içindeki her topic, ilgili şüphelinin "topics" map'inde MUTLAKA false olmalı.
- "evidenceLinks" içindeki "suspectId" "suspect1" veya "suspect2" olmalı; "refutesTopic" da o şüphelinin "lieClaims"'deki bir topic'i olmalı.
- Sadece JSON döndür, başka metin yazma
''';

  static const _promptEn = '''
You are a scenario designer for a detective game DUO INTERROGATION mode.
Create a completely new and original investigation scenario with 2 suspects + 1 witness.

CRITICAL CONSISTENCY RULE (required for fair gameplay):
- For each suspect, the "topics" map is the ABSOLUTE source of truth for lie/truth assignment.
- "lieClaims": for EACH topic=true, provide the concrete lie sentence the suspect will insist on.
- "truthClaims": for EACH topic=false, provide the concrete truthful sentence the suspect will say.
- "evidenceLinks": for EACH evidence, specify which suspect's lie topic it refutes.
- The guilty suspect's lies must CONTRADICT "secretTruth" (covering the crime).
- The innocent suspect's lies must only hide minor personal secrets (unrelated to the crime).

RULES:
- Realistic crime/incident in an English-speaking setting
- 2 suspects — one GUILTY, one INNOCENT
- 1 witness — observed the incident but is not a suspect
- 4 pieces of evidence (3 key, 1 normal)
- Each piece affects guilty and innocent suspects differently
- Innocent suspect should also have a minor secret (unrelated to the crime)
- Difficulty level between 2-4
- Topic keys must be English snake_case
- Each suspect must have at least 2 lie topics + at least 1 truth topic + "general" (truth)

Return your answer in this JSON format:
{
  "title": "Case Title",
  "summary": "3-4 sentence case summary",
  "difficultyLevel": 2-4,
  "caseFile": {
    "incidentDate": "Date",
    "location": "Place, City / Country",
    "investigationSummary": "Detailed investigation summary (5-6 sentences)",
    "keyEvidenceNotes": ["Note 1", "Note 2", "Note 3", "Note 4", "Note 5"],
    "victimName": "Victim name"
  },
  "suspect1": {
    "name": "Name and Profession",
    "storyTitle": "Short role description",
    "storySummary": "2 sentence description",
    "emoji": "single emoji",
    "isGuilty": false,
    "secretTruth": "What this person is actually hiding",
    "personality": "Personality and speaking style details",
    "lies": "Summary of which topics they lie about and why",
    "truths": "Summary of which topics they are truthful about",
    "deflection": "How they try to blame the other suspect (one concrete sentence)",
    "lieClaims": [
      { "topic": "topic_1", "claim": "The concrete lie this suspect will insist on for this topic." }
    ],
    "truthClaims": [
      { "topic": "topic_2", "claim": "The harmless truth this suspect will state." }
    ],
    "topics": { "topic_1": true, "topic_2": false, "general": false },
    "weakTopics": ["topic_1"]
  },
  "suspect2": {
    "name": "Name and Profession",
    "storyTitle": "Short role description",
    "storySummary": "2 sentence description",
    "emoji": "single emoji",
    "isGuilty": true,
    "secretTruth": "What this person actually did (detailed crime description)",
    "personality": "Personality and speaking style details",
    "lies": "Summary of which topics they lie about and why",
    "truths": "Summary of which topics they are truthful about",
    "deflection": "How they try to blame the other suspect (one concrete sentence)",
    "lieClaims": [
      { "topic": "topic_1", "claim": "The concrete lie this suspect will insist on for this topic." }
    ],
    "truthClaims": [
      { "topic": "topic_2", "claim": "The harmless truth this suspect will state." }
    ],
    "topics": { "topic_1": true, "topic_2": false, "general": false },
    "weakTopics": ["topic_1"]
  },
  "witness": {
    "name": "Name",
    "emoji": "single emoji",
    "role": "Profession/role",
    "observations": "Everything the witness knows and saw, at least 5 bullet points"
  },
  "evidence": [
    {
      "id": "evidence_id",
      "name": "Evidence Name",
      "description": "Evidence description",
      "emoji": "emoji",
      "isKeyEvidence": true,
      "s1StressImpact": 8,
      "s2StressImpact": 22
    }
  ],
  "evidenceLinks": [
    { "evidenceId": "evidence_id", "suspectId": "suspect2", "refutesTopic": "topic_1", "explanation": "Why this evidence refutes suspect2's topic_1 lie (one sentence)." }
  ]
}

IMPORTANT:
- s1StressImpact: stress impact of evidence on suspect 1
- s2StressImpact: stress impact of evidence on suspect 2
- Key evidence should cause 18-25 stress on guilty suspect, 5-10 on innocent
- Every topic in "lieClaims" MUST be true in that suspect's "topics" map.
- Every topic in "truthClaims" MUST be false in that suspect's "topics" map.
- "evidenceLinks" "suspectId" must be "suspect1" or "suspect2"; "refutesTopic" must be one of that suspect's lie topics.
- Return ONLY JSON, no other text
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
        SafetySetting(
            HarmCategory.sexuallyExplicit, HarmBlockThreshold.high),
        SafetySetting(
            HarmCategory.dangerousContent, HarmBlockThreshold.none),
      ],
    );
  }

  Future<DuoCase> generateScenario({String languageCode = 'tr'}) async {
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
        if (isRetryable && i < _models.length - 1) {
          debugPrint(
              '⚠️ DuoGen: ${_models[i]} unavailable, trying ${_models[i + 1]}');
          continue;
        }
        debugPrint('⚠️ DuoGen error: ${e.message}');
        throw Exception(languageCode == 'tr'
            ? (isRetryable
                ? 'AI şu an yoğun. Biraz bekleyip tekrar dene.'
                : 'AI bağlantı hatası. Lütfen tekrar dene.')
            : (isRetryable
                ? 'AI is busy right now. Wait a moment and try again.'
                : 'AI connection error. Please try again.'));
      } on TimeoutException {
        throw Exception(languageCode == 'tr'
            ? 'Senaryo üretimi zaman aşımına uğradı. Tekrar dene.'
            : 'Scenario generation timed out. Try again.');
      } on Exception {
        rethrow;
      } catch (e) {
        debugPrint('⚠️ DuoGen unexpected: $e');
        throw Exception(languageCode == 'tr'
            ? 'Beklenmeyen bir hata oluştu. Tekrar dene.'
            : 'An unexpected error occurred. Try again.');
      }
    }
    throw Exception(languageCode == 'tr'
        ? 'Tüm modellerin kotası doldu. Daha sonra tekrar dene.'
        : 'All model quotas exceeded. Try again later.');
  }

  Future<DuoCase> _tryGenerate(String languageCode, String modelName) async {
    final model = _createModel(modelName);
    final prompt = languageCode == 'tr' ? _promptTr : _promptEn;

    final response = await model
        .generateContent([Content.text(prompt)])
        .timeout(const Duration(seconds: 90));
    final text = response.text;

    if (text == null || text.isEmpty) {
      throw Exception(languageCode == 'tr'
          ? 'Senaryo üretilemedi: boş yanıt'
          : 'Could not generate scenario: empty response');
    }

    debugPrint('✅ DuoGen response received (${text.length} chars)');

    final Map<String, dynamic> json;
    try {
      json = jsonDecode(text) as Map<String, dynamic>;
    } on FormatException catch (e) {
      debugPrint('⚠️ DuoGen JSON parse error: $e');
      throw Exception(languageCode == 'tr'
          ? 'Senaryo verisi okunamadı. Tekrar dene.'
          : 'Could not parse scenario data. Try again.');
    }

    try {
      return _parseScenario(json, languageCode);
    } catch (e) {
      debugPrint('⚠️ DuoGen parse error: $e');
      throw Exception(languageCode == 'tr'
          ? 'Senaryo verisi işlenemedi. Tekrar dene.'
          : 'Could not process scenario data. Try again.');
    }
  }

  DuoCase _parseScenario(Map<String, dynamic> json, String lang) {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final diffLevel =
        ((json['difficultyLevel'] as num?)?.toInt() ?? 3).clamp(2, 4);

    // ── Case File ──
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

    // ── Evidence ──
    final evRaw = json['evidence'] as List<dynamic>? ?? [];
    final s1StressMap = <String, int>{};
    final s2StressMap = <String, int>{};
    final evidenceItems = evRaw.map((e) {
      final m = e as Map<String, dynamic>;
      final eid = m['id'] as String? ?? 'ev_${Random().nextInt(99999)}';
      s1StressMap[eid] = (m['s1StressImpact'] as num?)?.toInt() ?? 10;
      s2StressMap[eid] = (m['s2StressImpact'] as num?)?.toInt() ?? 10;
      return EvidenceItem(
        id: eid,
        name: m['name'] as String? ?? (lang == 'tr' ? 'Kanıt' : 'Evidence'),
        description: m['description'] as String? ?? '',
        emoji: m['emoji'] as String? ?? '📎',
        isKeyEvidence: m['isKeyEvidence'] == true,
      );
    }).toList();

    // ── Parse suspects ──
    final s1Raw = json['suspect1'] as Map<String, dynamic>? ?? {};
    final s2Raw = json['suspect2'] as Map<String, dynamic>? ?? {};

    // evidenceLinks: her şüpheli için filtrele
    final allLinks = _extractEvidenceLinks(json['evidenceLinks']);
    final s1Links = allLinks
        .where((l) => l.suspectId == 'suspect1' || l.suspectId == 's1')
        .toList();
    final s2Links = allLinks
        .where((l) => l.suspectId == 'suspect2' || l.suspectId == 's2')
        .toList();

    final s1 = _parseSuspect(
        s1Raw, 'duo_gen_s1_$ts', diffLevel, s1StressMap, lang, s1Links);
    final s2 = _parseSuspect(
        s2Raw, 'duo_gen_s2_$ts', diffLevel, s2StressMap, lang, s2Links);

    final guiltyId =
        (s2Raw['isGuilty'] == true) ? s2.id : s1.id;

    // ── Witness ──
    final wRaw = json['witness'] as Map<String, dynamic>? ?? {};
    final witnessName =
        wRaw['name'] as String? ?? (lang == 'tr' ? 'Tanık' : 'Witness');
    final rawObs = wRaw['observations'];
    final String witnessObs;
    if (rawObs is List) {
      witnessObs = rawObs.map((e) => '- $e').join('\n');
    } else {
      witnessObs = rawObs as String? ?? '';
    }

    final String witnessSysPrompt;
    if (lang == 'tr') {
      witnessSysPrompt =
          'Sen "$witnessName" adında bir tanıksın. Dedektif sana olay hakkında '
          'sorular soruyor. Bildiğin şeyler:\n$witnessObs\n'
          'Doğruyu söyle. Gözlemlerini paylaş ama suçlama yapma. '
          'Cevaplarını şu JSON formatında ver: {"message": "..."}. '
          'Kısa ve öz cevap ver. Karakter dışına çıkma.';
    } else {
      witnessSysPrompt =
          'You are "$witnessName", a witness. A detective is asking you about the incident. '
          'What you know:\n$witnessObs\n'
          'Tell the truth. Share observations but don\'t make accusations. '
          'Give answers in this JSON format: {"message": "..."}. '
          'Keep answers concise. Never break character.';
    }

    final witness = WitnessCharacter(
      id: 'duo_gen_w_$ts',
      name: witnessName,
      emoji: wRaw['emoji'] as String? ?? '👤',
      role: wRaw['role'] as String? ?? (lang == 'tr' ? 'Tanık' : 'Witness'),
      systemPrompt: witnessSysPrompt,
      maxQuestions: 5,
    );

    return DuoCase(
      id: 'duo_gen_$ts',
      title: json['title'] as String? ??
          (lang == 'tr' ? 'Gizemli Vaka' : 'Mysterious Case'),
      summary: json['summary'] as String? ?? '',
      difficultyLevel: diffLevel,
      caseFile: caseFile,
      suspect1: s1,
      suspect2: s2,
      guiltyId: guiltyId,
      witness: witness,
      sharedEvidence: evidenceItems,
    );
  }

  SuspectCharacter _parseSuspect(
    Map<String, dynamic> raw,
    String id,
    int diffLevel,
    Map<String, int> evidenceStressMap,
    String lang,
    List<_DuoEvidenceLink> suspectLinks,
  ) {
    final name = raw['name'] as String? ??
        (lang == 'tr' ? 'Şüpheli' : 'Suspect');
    final isGuilty = raw['isGuilty'] == true;
    final secretTruth = _asString(raw['secretTruth']);
    final personality = _asString(raw['personality']);
    final lies = _asString(raw['lies']);
    final truths = _asString(raw['truths']);
    final deflection = _asString(raw['deflection']);

    // Topics
    final topicsRaw = raw['topics'] as Map<String, dynamic>? ?? {};
    final topicLieMap = topicsRaw.map(
        (k, v) => MapEntry(k, v == true));
    if (!topicLieMap.containsKey('general')) {
      topicLieMap['general'] = false;
    }

    final weakTopics = (raw['weakTopics'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((t) => topicLieMap.containsKey(t))
            .toList() ??
        [];

    // Topic key grupları
    final lieTopics =
        topicLieMap.entries.where((e) => e.value).map((e) => e.key).toList();
    final truthTopics =
        topicLieMap.entries.where((e) => !e.value).map((e) => e.key).toList();

    // lieClaims / truthClaims (yeni yapı; eski "lies"/"truths" string'leri fallback)
    final lieClaims = _extractClaims(raw['lieClaims']);
    final truthClaims = _extractClaims(raw['truthClaims']);
    final liesBlock = _formatClaimsForPrompt(lieClaims);
    final truthsBlock = _formatClaimsForPrompt(truthClaims);
    final evidenceBlock = _formatEvidenceLinksForPrompt(suspectLinks);

    // System prompt
    final String systemPrompt;
    if (lang == 'tr') {
      systemPrompt =
          'Sen "$name" adında bir şüphelisin ve sorgulanıyorsun. '
          '${isGuilty ? "SEN SUÇLUSUN." : "SEN SUÇSUZSUN."} '
          'GİZLİ GERÇEK (oyuncuya asla söyleme): $secretTruth\n'
          'KİŞİLİK: $personality\n\n'
          'YALAN SÖYLEYECEĞİN KONULAR: ${lieTopics.isEmpty ? "yok" : lieTopics.join(", ")}. '
          'Bu konularda ısrarla yalan söyle; kanıt gösterilmedikçe yalanından dönme.\n'
          'DOĞRU SÖYLEYECEĞİN KONULAR: ${truthTopics.isEmpty ? "yok" : truthTopics.join(", ")}. '
          'Bu konularda sakin ve dürüst yanıt ver.\n'
          'YALAN ÖZETİ: $lies\n'
          'DOĞRU ÖZETİ: $truths\n'
          'DİĞER ŞÜPHELİYE YÖNLENDIRME: $deflection\n\n'
          '${liesBlock.isEmpty ? "" : "SOMUT YALANLAR (bu konular sorulduğunda ısrarla savun):\n$liesBlock\n"}'
          '${truthsBlock.isEmpty ? "" : "SOMUT DOĞRULAR (bu konular sorulduğunda açıkça söyle):\n$truthsBlock\n"}'
          '${evidenceBlock.isEmpty ? "" : "KANIT-YALAN BAĞLANTILARI (oyuncu bu kanıtlardan birini gösterdiğinde panikle, savunman zayıflasın):\n$evidenceBlock\n"}'
          '\nYANIT FORMATI (kesin uyulacak): '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konu", "confidence": 0.0-1.0}. '
          'topic alanı ZORUNLU ve şu anahtarlardan biri olmalı: ${topicLieMap.keys.join(", ")}. '
          'Cevabın hangi konu hakkındaysa o topic anahtarını yaz; yalan söylediğin konuyu asla truth topic ile karıştırma. '
          'confidence: yalan söylerken 0.3-0.6, doğru söylerken 0.7-0.95. '
          'Karakter dışına asla çıkma.';
    } else {
      systemPrompt =
          'You are "$name", a suspect being interrogated. '
          '${isGuilty ? "YOU ARE GUILTY." : "YOU ARE INNOCENT."} '
          'SECRET TRUTH (never reveal to player): $secretTruth\n'
          'PERSONALITY: $personality\n\n'
          'TOPICS YOU WILL LIE ABOUT: ${lieTopics.isEmpty ? "none" : lieTopics.join(", ")}. '
          'Lie persistently about these; never admit the truth unless confronted with evidence.\n'
          'TOPICS YOU WILL TELL THE TRUTH ABOUT: ${truthTopics.isEmpty ? "none" : truthTopics.join(", ")}. '
          'Answer calmly and honestly for these.\n'
          'LIE SUMMARY: $lies\n'
          'TRUTH SUMMARY: $truths\n'
          'DEFLECTION TO OTHER SUSPECT: $deflection\n\n'
          '${liesBlock.isEmpty ? "" : "CONCRETE LIES (defend these when asked):\n$liesBlock\n"}'
          '${truthsBlock.isEmpty ? "" : "CONCRETE TRUTHS (state these clearly when asked):\n$truthsBlock\n"}'
          '${evidenceBlock.isEmpty ? "" : "EVIDENCE-LIE LINKS (panic when the player presents one of these):\n$evidenceBlock\n"}'
          '\nRESPONSE FORMAT (must follow exactly): '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "topic_key", "confidence": 0.0-1.0}. '
          'The topic field is REQUIRED and must be one of: ${topicLieMap.keys.join(", ")}. '
          'Pick the topic key that matches what you are talking about; NEVER confuse a lie topic with a truth topic. '
          'confidence: 0.3-0.6 when lying, 0.7-0.95 when telling the truth. '
          'Never break character.';
    }

    // Game params based on guilt and difficulty
    final params = isGuilty
        ? _guiltyParams(diffLevel)
        : _innocentParams(diffLevel);

    return SuspectCharacter(
      id: id,
      name: name,
      storyTitle: raw['storyTitle'] as String? ?? '',
      storySummary: raw['storySummary'] as String? ?? '',
      systemPrompt: systemPrompt,
      emoji: raw['emoji'] as String? ?? '🔍',
      difficultyLevel: diffLevel,
      caseFile: CaseFile(
        incidentDate: '-',
        location: '-',
        investigationSummary: '',
        keyEvidenceNotes: [],
        victimName: '-',
      ),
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
    );
  }

  Map<String, int> _guiltyParams(int level) {
    return switch (level) {
      2 => {
          'baseStress': 10,
          'confessionThreshold': 95,
          'lieCaughtStressDelta': 15,
          'wrongAccusationStressDelta': -10,
          'naturalStressPerMessage': 1,
          'passiveStressCap': 45,
        },
      3 => {
          'baseStress': 8,
          'confessionThreshold': 95,
          'lieCaughtStressDelta': 14,
          'wrongAccusationStressDelta': -12,
          'naturalStressPerMessage': 1,
          'passiveStressCap': 40,
        },
      _ => {
          'baseStress': 5,
          'confessionThreshold': 100,
          'lieCaughtStressDelta': 12,
          'wrongAccusationStressDelta': -14,
          'naturalStressPerMessage': 1,
          'passiveStressCap': 38,
        },
    };
  }

  Map<String, int> _innocentParams(int level) {
    return switch (level) {
      2 => {
          'baseStress': 15,
          'confessionThreshold': 90,
          'lieCaughtStressDelta': 18,
          'wrongAccusationStressDelta': -8,
          'naturalStressPerMessage': 2,
          'passiveStressCap': 50,
        },
      3 => {
          'baseStress': 12,
          'confessionThreshold': 90,
          'lieCaughtStressDelta': 16,
          'wrongAccusationStressDelta': -10,
          'naturalStressPerMessage': 2,
          'passiveStressCap': 48,
        },
      _ => {
          'baseStress': 10,
          'confessionThreshold': 90,
          'lieCaughtStressDelta': 15,
          'wrongAccusationStressDelta': -10,
          'naturalStressPerMessage': 1,
          'passiveStressCap': 45,
        },
    };
  }

  static String _asString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is List) return value.map((e) => '$e').join('\n');
    return value.toString();
  }

  List<_DuoClaim> _extractClaims(dynamic raw) {
    if (raw is! List) return const [];
    final result = <_DuoClaim>[];
    for (final item in raw) {
      if (item is Map) {
        final topic = item['topic']?.toString() ?? '';
        final claim = item['claim']?.toString() ?? '';
        if (topic.isNotEmpty && claim.isNotEmpty) {
          result.add(_DuoClaim(topic: topic, claim: claim));
        }
      }
    }
    return result;
  }

  List<_DuoEvidenceLink> _extractEvidenceLinks(dynamic raw) {
    if (raw is! List) return const [];
    final result = <_DuoEvidenceLink>[];
    for (final item in raw) {
      if (item is Map) {
        final eid = item['evidenceId']?.toString() ?? '';
        final sid = item['suspectId']?.toString() ?? '';
        final refutes = item['refutesTopic']?.toString() ?? '';
        final explanation = item['explanation']?.toString() ?? '';
        if (eid.isNotEmpty && sid.isNotEmpty && refutes.isNotEmpty) {
          result.add(_DuoEvidenceLink(
            evidenceId: eid,
            suspectId: sid,
            refutesTopic: refutes,
            explanation: explanation,
          ));
        }
      }
    }
    return result;
  }

  String _formatClaimsForPrompt(List<_DuoClaim> claims) {
    if (claims.isEmpty) return '';
    return claims.map((c) => '- [${c.topic}] ${c.claim}').join('\n');
  }

  String _formatEvidenceLinksForPrompt(List<_DuoEvidenceLink> links) {
    if (links.isEmpty) return '';
    return links.map((l) {
      final exp = l.explanation.isEmpty ? '' : ' — ${l.explanation}';
      return '- ${l.evidenceId} → ${l.refutesTopic}$exp';
    }).join('\n');
  }
}

class _DuoClaim {
  final String topic;
  final String claim;
  const _DuoClaim({required this.topic, required this.claim});
}

class _DuoEvidenceLink {
  final String evidenceId;
  final String suspectId;
  final String refutesTopic;
  final String explanation;
  const _DuoEvidenceLink({
    required this.evidenceId,
    required this.suspectId,
    required this.refutesTopic,
    required this.explanation,
  });
}
