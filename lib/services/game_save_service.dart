import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/duo_case.dart';
import '../models/evidence_item.dart';
import '../models/suspect_character.dart';
import '../models/suspect_profile.dart';
import '../models/suspect_response.dart';
import '../models/witness_character.dart';
import '../providers/duo_game_provider.dart';
import '../providers/game_provider.dart';

class GameSaveService {
  GameSaveService._();
  static final GameSaveService instance = GameSaveService._();

  static const _soloKey = 'saved_solo_game';
  static const _duoKey = 'saved_duo_game';

  // ══════════════════════════════════════════
  //  HAS SAVED GAME
  // ══════════════════════════════════════════

  Future<bool> hasSavedSoloGame() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_soloKey);
  }

  Future<bool> hasSavedDuoGame() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_duoKey);
  }

  // ══════════════════════════════════════════
  //  DELETE
  // ══════════════════════════════════════════

  Future<void> deleteSoloGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_soloKey);
  }

  Future<void> deleteDuoGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_duoKey);
  }

  // ══════════════════════════════════════════
  //  SOLO — SAVE
  // ══════════════════════════════════════════

  Future<void> saveSoloGame({
    required SuspectCharacter character,
    required GameState gameState,
    required List<Map<String, String>> chatHistory,
    required int engineMessageCount,
  }) async {
    final data = {
      'mode': 'solo',
      'savedAt': DateTime.now().millisecondsSinceEpoch,
      'character': _characterToJson(character),
      'chatHistory': chatHistory,
      'engineMessageCount': engineMessageCount,
      'state': {
        'messages': gameState.messages.map((m) => m.toJson()).toList(),
        'userMessages': gameState.userMessages,
        'currentStressLevel': gameState.currentStressLevel,
        'selectedCharacterId': gameState.selectedCharacterId,
        'lastExpression': gameState.lastExpression,
        'messageLieFlags': gameState.messageLieFlags,
        'checkedMessageIndices': gameState.checkedMessageIndices.toList(),
        'usedEvidenceIds': gameState.usedEvidenceIds,
        'hintCount': gameState.hintCount,
        'languageCode': gameState.languageCode,
        'totalLiesCaught': gameState.totalLiesCaught,
        'totalWrongAccusations': gameState.totalWrongAccusations,
        'totalEvidencePresented': gameState.totalEvidencePresented,
        'turnsUsed': gameState.turnsUsed,
        'maxTurns': gameState.maxTurns,
      },
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_soloKey, jsonEncode(data));
  }

  // ══════════════════════════════════════════
  //  SOLO — LOAD
  // ══════════════════════════════════════════

  Future<SavedSoloGame?> loadSoloGame() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_soloKey);
    if (raw == null) return null;

    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final charJson = data['character'] as Map<String, dynamic>;
      final stateJson = data['state'] as Map<String, dynamic>;
      final historyRaw = data['chatHistory'] as List<dynamic>;
      final engineMsgCount = data['engineMessageCount'] as int? ?? 0;

      final character = _characterFromJson(charJson);
      final chatHistory = historyRaw
          .map((e) => Map<String, String>.from(e as Map))
          .toList();

      final messages = (stateJson['messages'] as List<dynamic>)
          .map((e) =>
              SuspectResponse.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final userMessages = List<String>.from(
          stateJson['userMessages'] as List<dynamic>? ?? []);
      final messageLieFlags = List<bool>.from(
          stateJson['messageLieFlags'] as List<dynamic>? ?? []);
      final checkedIndices = (stateJson['checkedMessageIndices']
                  as List<dynamic>? ??
              [])
          .map((e) => e as int)
          .toSet();
      final usedEvidenceIds = List<String>.from(
          stateJson['usedEvidenceIds'] as List<dynamic>? ?? []);

      final gameState = GameState(
        messages: messages,
        userMessages: userMessages,
        currentStressLevel: stateJson['currentStressLevel'] as int? ?? 0,
        selectedCharacterId: stateJson['selectedCharacterId'] as String?,
        lastExpression: stateJson['lastExpression'] as String?,
        messageLieFlags: messageLieFlags,
        checkedMessageIndices: checkedIndices,
        usedEvidenceIds: usedEvidenceIds,
        hintCount: stateJson['hintCount'] as int? ?? 1,
        languageCode: stateJson['languageCode'] as String? ?? 'tr',
        totalLiesCaught: stateJson['totalLiesCaught'] as int? ?? 0,
        totalWrongAccusations:
            stateJson['totalWrongAccusations'] as int? ?? 0,
        totalEvidencePresented:
            stateJson['totalEvidencePresented'] as int? ?? 0,
        turnsUsed: stateJson['turnsUsed'] as int? ?? 0,
        maxTurns: stateJson['maxTurns'] as int? ?? 25,
      );

      return SavedSoloGame(
        character: character,
        gameState: gameState,
        chatHistory: chatHistory,
        engineMessageCount: engineMsgCount,
        savedAt: DateTime.fromMillisecondsSinceEpoch(
            data['savedAt'] as int? ?? 0),
      );
    } catch (_) {
      await deleteSoloGame();
      return null;
    }
  }

  // ══════════════════════════════════════════
  //  DUO — SAVE
  // ══════════════════════════════════════════

  Future<void> saveDuoGame({
    required DuoCase duoCase,
    required DuoGameState gameState,
    required List<Map<String, String>> s1ChatHistory,
    required List<Map<String, String>> s2ChatHistory,
    required List<Map<String, String>> wChatHistory,
    required int s1EngineMessageCount,
    required int s2EngineMessageCount,
  }) async {
    final data = {
      'mode': 'duo',
      'savedAt': DateTime.now().millisecondsSinceEpoch,
      'duoCase': _duoCaseToJson(duoCase),
      's1ChatHistory': s1ChatHistory,
      's2ChatHistory': s2ChatHistory,
      'wChatHistory': wChatHistory,
      's1EngineMessageCount': s1EngineMessageCount,
      's2EngineMessageCount': s2EngineMessageCount,
      'state': _duoStateToJson(gameState),
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_duoKey, jsonEncode(data));
  }

  // ══════════════════════════════════════════
  //  DUO — LOAD
  // ══════════════════════════════════════════

  Future<SavedDuoGame?> loadDuoGame() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_duoKey);
    if (raw == null) return null;

    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final caseJson = data['duoCase'] as Map<String, dynamic>;
      final stateJson = data['state'] as Map<String, dynamic>;

      final duoCase = _duoCaseFromJson(caseJson);
      final gameState = _duoStateFromJson(stateJson);

      final s1Hist = (data['s1ChatHistory'] as List<dynamic>)
          .map((e) => Map<String, String>.from(e as Map))
          .toList();
      final s2Hist = (data['s2ChatHistory'] as List<dynamic>)
          .map((e) => Map<String, String>.from(e as Map))
          .toList();
      final wHist = (data['wChatHistory'] as List<dynamic>)
          .map((e) => Map<String, String>.from(e as Map))
          .toList();

      return SavedDuoGame(
        duoCase: duoCase,
        gameState: gameState,
        s1ChatHistory: s1Hist,
        s2ChatHistory: s2Hist,
        wChatHistory: wHist,
        s1EngineMessageCount: data['s1EngineMessageCount'] as int? ?? 0,
        s2EngineMessageCount: data['s2EngineMessageCount'] as int? ?? 0,
        savedAt: DateTime.fromMillisecondsSinceEpoch(
            data['savedAt'] as int? ?? 0),
      );
    } catch (_) {
      await deleteDuoGame();
      return null;
    }
  }

  // ══════════════════════════════════════════
  //  SERIALIZATION HELPERS
  // ══════════════════════════════════════════

  static Map<String, dynamic> _characterToJson(SuspectCharacter c) => {
        'id': c.id,
        'name': c.name,
        'storyTitle': c.storyTitle,
        'storySummary': c.storySummary,
        'systemPrompt': c.systemPrompt,
        'emoji': c.emoji,
        'difficultyLevel': c.difficultyLevel,
        'secretTruth': c.secretTruth,
        'caseFile': _caseFileToJson(c.caseFile),
        'profile': _profileToJson(c.profile),
        'evidence': c.availableEvidence.map(_evidenceToJson).toList(),
      };

  static SuspectCharacter _characterFromJson(Map<String, dynamic> j) =>
      SuspectCharacter(
        id: j['id'] as String,
        name: j['name'] as String,
        storyTitle: j['storyTitle'] as String,
        storySummary: j['storySummary'] as String,
        systemPrompt: j['systemPrompt'] as String,
        emoji: j['emoji'] as String,
        difficultyLevel: j['difficultyLevel'] as int,
        secretTruth: j['secretTruth'] as String?,
        caseFile: _caseFileFromJson(
            Map<String, dynamic>.from(j['caseFile'] as Map)),
        profile: _profileFromJson(
            Map<String, dynamic>.from(j['profile'] as Map)),
        availableEvidence: (j['evidence'] as List<dynamic>? ?? [])
            .map((e) =>
                _evidenceFromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  static Map<String, dynamic> _caseFileToJson(CaseFile cf) => {
        'incidentDate': cf.incidentDate,
        'location': cf.location,
        'investigationSummary': cf.investigationSummary,
        'keyEvidenceNotes': cf.keyEvidenceNotes,
        'victimName': cf.victimName,
      };

  static CaseFile _caseFileFromJson(Map<String, dynamic> j) => CaseFile(
        incidentDate: j['incidentDate'] as String? ?? '-',
        location: j['location'] as String? ?? '-',
        investigationSummary: j['investigationSummary'] as String? ?? '-',
        keyEvidenceNotes:
            List<String>.from(j['keyEvidenceNotes'] as List? ?? []),
        victimName: j['victimName'] as String? ?? '-',
      );

  static Map<String, dynamic> _profileToJson(SuspectProfile p) => {
        'topicLieMap': p.topicLieMap,
        'weakTopics': p.weakTopics,
        'baseStress': p.baseStress,
        'confessionThreshold': p.confessionThreshold,
        'evidenceStressMap': p.evidenceStressMap,
        'lieCaughtStressDelta': p.lieCaughtStressDelta,
        'wrongAccusationStressDelta': p.wrongAccusationStressDelta,
        'naturalStressPerMessage': p.naturalStressPerMessage,
        'passiveStressCap': p.passiveStressCap,
      };

  static SuspectProfile _profileFromJson(Map<String, dynamic> j) =>
      SuspectProfile(
        topicLieMap: Map<String, bool>.from(j['topicLieMap'] as Map),
        weakTopics: List<String>.from(j['weakTopics'] as List),
        baseStress: j['baseStress'] as int? ?? 10,
        confessionThreshold: j['confessionThreshold'] as int? ?? 100,
        evidenceStressMap:
            Map<String, int>.from(j['evidenceStressMap'] as Map? ?? {}),
        lieCaughtStressDelta: j['lieCaughtStressDelta'] as int? ?? 20,
        wrongAccusationStressDelta:
            j['wrongAccusationStressDelta'] as int? ?? -10,
        naturalStressPerMessage:
            j['naturalStressPerMessage'] as int? ?? 2,
        passiveStressCap: j['passiveStressCap'] as int? ?? 55,
      );

  static Map<String, dynamic> _evidenceToJson(EvidenceItem e) => {
        'id': e.id,
        'name': e.name,
        'description': e.description,
        'emoji': e.emoji,
        'isKeyEvidence': e.isKeyEvidence,
      };

  static EvidenceItem _evidenceFromJson(Map<String, dynamic> j) =>
      EvidenceItem(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String? ?? '',
        emoji: j['emoji'] as String? ?? '📎',
        isKeyEvidence: j['isKeyEvidence'] as bool? ?? false,
      );

  static Map<String, dynamic> _witnessToJson(WitnessCharacter w) => {
        'id': w.id,
        'name': w.name,
        'emoji': w.emoji,
        'role': w.role,
        'systemPrompt': w.systemPrompt,
        'maxQuestions': w.maxQuestions,
      };

  static WitnessCharacter _witnessFromJson(Map<String, dynamic> j) =>
      WitnessCharacter(
        id: j['id'] as String,
        name: j['name'] as String,
        emoji: j['emoji'] as String? ?? '👤',
        role: j['role'] as String? ?? '',
        systemPrompt: j['systemPrompt'] as String,
        maxQuestions: j['maxQuestions'] as int? ?? 5,
      );

  static Map<String, dynamic> _duoCaseToJson(DuoCase c) => {
        'id': c.id,
        'title': c.title,
        'summary': c.summary,
        'difficultyLevel': c.difficultyLevel,
        'guiltyId': c.guiltyId,
        'caseFile': _caseFileToJson(c.caseFile),
        'suspect1': _characterToJson(c.suspect1),
        'suspect2': _characterToJson(c.suspect2),
        'witness': _witnessToJson(c.witness),
        'sharedEvidence': c.sharedEvidence.map(_evidenceToJson).toList(),
      };

  static DuoCase _duoCaseFromJson(Map<String, dynamic> j) => DuoCase(
        id: j['id'] as String,
        title: j['title'] as String,
        summary: j['summary'] as String? ?? '',
        difficultyLevel: j['difficultyLevel'] as int? ?? 3,
        guiltyId: j['guiltyId'] as String,
        caseFile: _caseFileFromJson(
            Map<String, dynamic>.from(j['caseFile'] as Map)),
        suspect1: _characterFromJson(
            Map<String, dynamic>.from(j['suspect1'] as Map)),
        suspect2: _characterFromJson(
            Map<String, dynamic>.from(j['suspect2'] as Map)),
        witness: _witnessFromJson(
            Map<String, dynamic>.from(j['witness'] as Map)),
        sharedEvidence: (j['sharedEvidence'] as List<dynamic>)
            .map((e) =>
                _evidenceFromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  static Map<String, dynamic> _duoStateToJson(DuoGameState s) => {
        'activeRoom': s.activeRoom,
        's1Messages': s.s1Messages.map((m) => m.toJson()).toList(),
        's1UserMessages': s.s1UserMessages,
        's1Stress': s.s1Stress,
        's1LieFlags': s.s1LieFlags,
        's1CheckedIndices': s.s1CheckedIndices.toList(),
        's1UsedEvidence': s.s1UsedEvidence,
        's2Messages': s.s2Messages.map((m) => m.toJson()).toList(),
        's2UserMessages': s.s2UserMessages,
        's2Stress': s.s2Stress,
        's2LieFlags': s.s2LieFlags,
        's2CheckedIndices': s.s2CheckedIndices.toList(),
        's2UsedEvidence': s.s2UsedEvidence,
        'wMessages': s.wMessages,
        'wUserMessages': s.wUserMessages,
        'wQuestionsUsed': s.wQuestionsUsed,
        'wMaxQuestions': s.wMaxQuestions,
        'turnsUsed': s.turnsUsed,
        'maxTurns': s.maxTurns,
        'hintCount': s.hintCount,
        'languageCode': s.languageCode,
        'duoCaseId': s.duoCaseId,
        'totalLiesCaught': s.totalLiesCaught,
        'totalWrongAccusations': s.totalWrongAccusations,
        'totalEvidencePresented': s.totalEvidencePresented,
      };

  static DuoGameState _duoStateFromJson(Map<String, dynamic> j) {
    final s1Msgs = (j['s1Messages'] as List<dynamic>? ?? [])
        .map((e) =>
            SuspectResponse.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final s2Msgs = (j['s2Messages'] as List<dynamic>? ?? [])
        .map((e) =>
            SuspectResponse.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return DuoGameState(
      activeRoom: j['activeRoom'] as int? ?? 0,
      s1Messages: s1Msgs,
      s1UserMessages:
          List<String>.from(j['s1UserMessages'] as List? ?? []),
      s1Stress: j['s1Stress'] as int? ?? 0,
      s1LieFlags: List<bool>.from(j['s1LieFlags'] as List? ?? []),
      s1CheckedIndices:
          (j['s1CheckedIndices'] as List? ?? []).map((e) => e as int).toSet(),
      s1UsedEvidence:
          List<String>.from(j['s1UsedEvidence'] as List? ?? []),
      s2Messages: s2Msgs,
      s2UserMessages:
          List<String>.from(j['s2UserMessages'] as List? ?? []),
      s2Stress: j['s2Stress'] as int? ?? 0,
      s2LieFlags: List<bool>.from(j['s2LieFlags'] as List? ?? []),
      s2CheckedIndices:
          (j['s2CheckedIndices'] as List? ?? []).map((e) => e as int).toSet(),
      s2UsedEvidence:
          List<String>.from(j['s2UsedEvidence'] as List? ?? []),
      wMessages: List<String>.from(j['wMessages'] as List? ?? []),
      wUserMessages:
          List<String>.from(j['wUserMessages'] as List? ?? []),
      wQuestionsUsed: j['wQuestionsUsed'] as int? ?? 0,
      wMaxQuestions: j['wMaxQuestions'] as int? ?? 5,
      turnsUsed: j['turnsUsed'] as int? ?? 0,
      maxTurns: j['maxTurns'] as int? ?? 40,
      hintCount: j['hintCount'] as int? ?? 1,
      languageCode: j['languageCode'] as String? ?? 'tr',
      duoCaseId: j['duoCaseId'] as String?,
      totalLiesCaught: j['totalLiesCaught'] as int? ?? 0,
      totalWrongAccusations: j['totalWrongAccusations'] as int? ?? 0,
      totalEvidencePresented: j['totalEvidencePresented'] as int? ?? 0,
    );
  }
}

class SavedSoloGame {
  final SuspectCharacter character;
  final GameState gameState;
  final List<Map<String, String>> chatHistory;
  final int engineMessageCount;
  final DateTime savedAt;

  const SavedSoloGame({
    required this.character,
    required this.gameState,
    required this.chatHistory,
    required this.engineMessageCount,
    required this.savedAt,
  });
}

class SavedDuoGame {
  final DuoCase duoCase;
  final DuoGameState gameState;
  final List<Map<String, String>> s1ChatHistory;
  final List<Map<String, String>> s2ChatHistory;
  final List<Map<String, String>> wChatHistory;
  final int s1EngineMessageCount;
  final int s2EngineMessageCount;
  final DateTime savedAt;

  const SavedDuoGame({
    required this.duoCase,
    required this.gameState,
    required this.s1ChatHistory,
    required this.s2ChatHistory,
    required this.wChatHistory,
    required this.s1EngineMessageCount,
    required this.s2EngineMessageCount,
    required this.savedAt,
  });
}
