import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/api_constants.dart';
import '../engine/game_engine.dart';
import '../models/duo_case.dart';
import '../models/evidence_item.dart';
import '../models/suspect_response.dart';
import '../services/gemini_service.dart';
import '../services/mock_gemini_service.dart';

bool get _useMockService =>
    ApiConstants.geminiApiKey == 'BURAYA_ANAHTAR_GELECEK';

class DuoGameState {
  // Active room: 0 = suspect1, 1 = suspect2, 2 = witness
  final int activeRoom;

  // ── Suspect 1 ──
  final List<SuspectResponse> s1Messages;
  final List<String> s1UserMessages;
  final int s1Stress;
  final List<bool> s1LieFlags;
  final Set<int> s1CheckedIndices;
  final List<String> s1UsedEvidence;
  final String? s1Expression;

  // ── Suspect 2 ──
  final List<SuspectResponse> s2Messages;
  final List<String> s2UserMessages;
  final int s2Stress;
  final List<bool> s2LieFlags;
  final Set<int> s2CheckedIndices;
  final List<String> s2UsedEvidence;
  final String? s2Expression;

  // ── Witness ──
  final List<String> wMessages;
  final List<String> wUserMessages;
  final int wQuestionsUsed;
  final int wMaxQuestions;

  // ── Shared ──
  final bool isLoading;
  final int turnsUsed;
  final int maxTurns;
  final bool isGameOver;
  final int hintCount;
  final bool isHintLoading;
  final String? lastHintMessage;
  final String languageCode;
  final String? duoCaseId;
  final String? accusedSuspectId;
  final bool isAccusationMade;
  final bool isAccusationCorrect;
  final int totalLiesCaught;
  final int totalWrongAccusations;
  final int totalEvidencePresented;
  final bool stressFlash;
  final String? lastLieResult;
  final String? lastPresentedEvidenceName;

  const DuoGameState({
    this.activeRoom = 0,
    this.s1Messages = const [],
    this.s1UserMessages = const [],
    this.s1Stress = 0,
    this.s1LieFlags = const [],
    this.s1CheckedIndices = const {},
    this.s1UsedEvidence = const [],
    this.s1Expression,
    this.s2Messages = const [],
    this.s2UserMessages = const [],
    this.s2Stress = 0,
    this.s2LieFlags = const [],
    this.s2CheckedIndices = const {},
    this.s2UsedEvidence = const [],
    this.s2Expression,
    this.wMessages = const [],
    this.wUserMessages = const [],
    this.wQuestionsUsed = 0,
    this.wMaxQuestions = 5,
    this.isLoading = false,
    this.turnsUsed = 0,
    this.maxTurns = 40,
    this.isGameOver = false,
    this.hintCount = 1,
    this.isHintLoading = false,
    this.lastHintMessage,
    this.languageCode = 'tr',
    this.duoCaseId,
    this.accusedSuspectId,
    this.isAccusationMade = false,
    this.isAccusationCorrect = false,
    this.totalLiesCaught = 0,
    this.totalWrongAccusations = 0,
    this.totalEvidencePresented = 0,
    this.stressFlash = false,
    this.lastLieResult,
    this.lastPresentedEvidenceName,
  });

  DuoGameState copyWith({
    int? activeRoom,
    List<SuspectResponse>? s1Messages,
    List<String>? s1UserMessages,
    int? s1Stress,
    List<bool>? s1LieFlags,
    Set<int>? s1CheckedIndices,
    List<String>? s1UsedEvidence,
    String? s1Expression,
    List<SuspectResponse>? s2Messages,
    List<String>? s2UserMessages,
    int? s2Stress,
    List<bool>? s2LieFlags,
    Set<int>? s2CheckedIndices,
    List<String>? s2UsedEvidence,
    String? s2Expression,
    List<String>? wMessages,
    List<String>? wUserMessages,
    int? wQuestionsUsed,
    int? wMaxQuestions,
    bool? isLoading,
    int? turnsUsed,
    int? maxTurns,
    bool? isGameOver,
    int? hintCount,
    bool? isHintLoading,
    String? lastHintMessage,
    String? languageCode,
    String? duoCaseId,
    String? accusedSuspectId,
    bool? isAccusationMade,
    bool? isAccusationCorrect,
    int? totalLiesCaught,
    int? totalWrongAccusations,
    int? totalEvidencePresented,
    bool? stressFlash,
    String? lastLieResult,
    String? lastPresentedEvidenceName,
    bool clearLastHintMessage = false,
    bool clearLastLieResult = false,
    bool clearLastPresentedEvidenceName = false,
  }) {
    return DuoGameState(
      activeRoom: activeRoom ?? this.activeRoom,
      s1Messages: s1Messages ?? this.s1Messages,
      s1UserMessages: s1UserMessages ?? this.s1UserMessages,
      s1Stress: s1Stress ?? this.s1Stress,
      s1LieFlags: s1LieFlags ?? this.s1LieFlags,
      s1CheckedIndices: s1CheckedIndices ?? this.s1CheckedIndices,
      s1UsedEvidence: s1UsedEvidence ?? this.s1UsedEvidence,
      s1Expression: s1Expression ?? this.s1Expression,
      s2Messages: s2Messages ?? this.s2Messages,
      s2UserMessages: s2UserMessages ?? this.s2UserMessages,
      s2Stress: s2Stress ?? this.s2Stress,
      s2LieFlags: s2LieFlags ?? this.s2LieFlags,
      s2CheckedIndices: s2CheckedIndices ?? this.s2CheckedIndices,
      s2UsedEvidence: s2UsedEvidence ?? this.s2UsedEvidence,
      s2Expression: s2Expression ?? this.s2Expression,
      wMessages: wMessages ?? this.wMessages,
      wUserMessages: wUserMessages ?? this.wUserMessages,
      wQuestionsUsed: wQuestionsUsed ?? this.wQuestionsUsed,
      wMaxQuestions: wMaxQuestions ?? this.wMaxQuestions,
      isLoading: isLoading ?? this.isLoading,
      turnsUsed: turnsUsed ?? this.turnsUsed,
      maxTurns: maxTurns ?? this.maxTurns,
      isGameOver: isGameOver ?? this.isGameOver,
      hintCount: hintCount ?? this.hintCount,
      isHintLoading: isHintLoading ?? this.isHintLoading,
      lastHintMessage:
          clearLastHintMessage ? null : (lastHintMessage ?? this.lastHintMessage),
      languageCode: languageCode ?? this.languageCode,
      duoCaseId: duoCaseId ?? this.duoCaseId,
      accusedSuspectId: accusedSuspectId ?? this.accusedSuspectId,
      isAccusationMade: isAccusationMade ?? this.isAccusationMade,
      isAccusationCorrect: isAccusationCorrect ?? this.isAccusationCorrect,
      totalLiesCaught: totalLiesCaught ?? this.totalLiesCaught,
      totalWrongAccusations:
          totalWrongAccusations ?? this.totalWrongAccusations,
      totalEvidencePresented:
          totalEvidencePresented ?? this.totalEvidencePresented,
      stressFlash: stressFlash ?? this.stressFlash,
      lastLieResult:
          clearLastLieResult ? null : (lastLieResult ?? this.lastLieResult),
      lastPresentedEvidenceName: clearLastPresentedEvidenceName
          ? null
          : (lastPresentedEvidenceName ?? this.lastPresentedEvidenceName),
    );
  }

  // ── Active room helpers ──

  List<SuspectResponse> get activeMessages =>
      activeRoom == 0 ? s1Messages : s2Messages;
  List<String> get activeUserMessages =>
      activeRoom == 0 ? s1UserMessages : s2UserMessages;
  int get activeStress => activeRoom == 0 ? s1Stress : s2Stress;
  List<bool> get activeLieFlags =>
      activeRoom == 0 ? s1LieFlags : s2LieFlags;
  Set<int> get activeCheckedIndices =>
      activeRoom == 0 ? s1CheckedIndices : s2CheckedIndices;
  String? get activeExpression =>
      activeRoom == 0 ? s1Expression : s2Expression;
  bool get isWitnessRoom => activeRoom == 2;
}

class DuoGameNotifier extends Notifier<DuoGameState> {
  GeminiService? _s1Service;
  GeminiService? _s2Service;
  GeminiService? _witnessService;
  MockGeminiService? _s1MockService;
  MockGeminiService? _s2MockService;
  GameEngine? _s1Engine;
  GameEngine? _s2Engine;
  DuoCase? _activeCase;
  bool _isMockMode = false;

  @override
  DuoGameState build() => const DuoGameState();

  DuoCase? get activeCase => _activeCase;

  GeminiService? get s1Service => _s1Service;
  GeminiService? get s2Service => _s2Service;
  GeminiService? get witnessService => _witnessService;
  GameEngine? get s1Engine => _s1Engine;
  GameEngine? get s2Engine => _s2Engine;

  void restoreGame({
    required DuoCase duoCase,
    required DuoGameState savedState,
    required List<Map<String, String>> s1ChatHistory,
    required List<Map<String, String>> s2ChatHistory,
    required List<Map<String, String>> wChatHistory,
    required int s1EngineMessageCount,
    required int s2EngineMessageCount,
  }) {
    _activeCase = duoCase;
    _isMockMode = _useMockService;

    if (_isMockMode) {
      _s1MockService = MockGeminiService(
        characterId: duoCase.suspect1.id,
        languageCode: savedState.languageCode,
      );
      _s2MockService = MockGeminiService(
        characterId: duoCase.suspect2.id,
        languageCode: savedState.languageCode,
      );
    } else {
      _s1Service = GeminiService(
        systemPrompt: duoCase.suspect1.systemPrompt,
        languageCode: savedState.languageCode,
      );
      _s1Service!.restoreHistory(s1ChatHistory);

      _s2Service = GeminiService(
        systemPrompt: duoCase.suspect2.systemPrompt,
        languageCode: savedState.languageCode,
      );
      _s2Service!.restoreHistory(s2ChatHistory);

      _witnessService = GeminiService(
        systemPrompt: duoCase.witness.systemPrompt,
        languageCode: savedState.languageCode,
      );
      _witnessService!.restoreHistory(wChatHistory);
    }

    _s1Engine = GameEngine(profile: duoCase.suspect1.profile);
    _s1Engine!.restoreMessageCount(s1EngineMessageCount);
    _s2Engine = GameEngine(profile: duoCase.suspect2.profile);
    _s2Engine!.restoreMessageCount(s2EngineMessageCount);

    state = savedState;
  }

  void startDuoGame(DuoCase duoCase, {String languageCode = 'tr'}) {
    _activeCase = duoCase;
    _isMockMode = _useMockService;

    if (_isMockMode) {
      _s1MockService = MockGeminiService(
        characterId: duoCase.suspect1.id,
        languageCode: languageCode,
      );
      _s2MockService = MockGeminiService(
        characterId: duoCase.suspect2.id,
        languageCode: languageCode,
      );
    } else {
      _s1Service = GeminiService(
        systemPrompt: duoCase.suspect1.systemPrompt,
        languageCode: languageCode,
      );
      _s2Service = GeminiService(
        systemPrompt: duoCase.suspect2.systemPrompt,
        languageCode: languageCode,
      );
      _witnessService = GeminiService(
        systemPrompt: duoCase.witness.systemPrompt,
        languageCode: languageCode,
      );
    }

    _s1Engine = GameEngine(profile: duoCase.suspect1.profile);
    _s2Engine = GameEngine(profile: duoCase.suspect2.profile);

    final maxTurns = switch (duoCase.difficultyLevel) {
      1 => 45,
      2 => 40,
      3 => 35,
      4 => 30,
      _ => 28,
    };

    state = DuoGameState(
      duoCaseId: duoCase.id,
      languageCode: languageCode,
      s1Stress: duoCase.suspect1.profile.baseStress,
      s2Stress: duoCase.suspect2.profile.baseStress,
      maxTurns: maxTurns,
      wMaxQuestions: duoCase.witness.maxQuestions,
    );
  }

  void switchRoom(int room) {
    if (state.isLoading) return;
    if (room == state.activeRoom) return;
    state = state.copyWith(
      activeRoom: room,
      stressFlash: false,
      clearLastLieResult: true,
      clearLastPresentedEvidenceName: true,
    );
  }

  // ── Send Message (suspect rooms) ──

  Future<void> sendMessage(String userMessage) async {
    if (state.isLoading) return;
    if (state.isAccusationMade || state.isGameOver) return;
    if (userMessage.trim().isEmpty) return;

    if (state.isWitnessRoom) {
      return _sendWitnessMessage(userMessage);
    }

    return _sendSuspectMessage(userMessage);
  }

  Future<void> _sendSuspectMessage(String userMessage) async {
    final room = state.activeRoom;
    final isRoom1 = room == 0;

    state = state.copyWith(
      isLoading: true,
      stressFlash: false,
      clearLastLieResult: true,
      clearLastPresentedEvidenceName: true,
      s1UserMessages:
          isRoom1 ? [...state.s1UserMessages, userMessage] : null,
      s2UserMessages:
          !isRoom1 ? [...state.s2UserMessages, userMessage] : null,
    );

    try {
      final Map<String, dynamic> jsonResponse;
      if (_isMockMode) {
        final service = isRoom1 ? _s1MockService! : _s2MockService!;
        jsonResponse = await service.sendMessage(userMessage);
      } else {
        final service = isRoom1 ? _s1Service! : _s2Service!;
        jsonResponse = await service.sendMessage(userMessage);
      }

      if (jsonResponse['isError'] == true) {
        _appendErrorToRoom(room, jsonResponse);
        return;
      }

      final response = SuspectResponse.fromJson(jsonResponse);
      final engine = isRoom1 ? _s1Engine! : _s2Engine!;
      final currentStress = isRoom1 ? state.s1Stress : state.s2Stress;

      final isLie = engine.determineIsLie(response.topic);
      final newStress = engine.calculateStress(
        currentStress: currentStress,
        topic: response.topic,
        confidence: response.confidence,
      );

      final newTurns = state.turnsUsed + 1;
      final gameOver = newTurns >= state.maxTurns;

      if (isRoom1) {
        state = state.copyWith(
          s1Messages: [...state.s1Messages, response],
          s1LieFlags: [...state.s1LieFlags, isLie],
          s1Stress: newStress,
          s1Expression: response.expression,
          isLoading: false,
          turnsUsed: newTurns,
          isGameOver: gameOver,
        );
      } else {
        state = state.copyWith(
          s2Messages: [...state.s2Messages, response],
          s2LieFlags: [...state.s2LieFlags, isLie],
          s2Stress: newStress,
          s2Expression: response.expression,
          isLoading: false,
          turnsUsed: newTurns,
          isGameOver: gameOver,
        );
      }
    } catch (_) {
      _appendErrorToRoom(room, null);
    }
  }

  Future<void> _sendWitnessMessage(String userMessage) async {
    if (state.wQuestionsUsed >= state.wMaxQuestions) return;

    state = state.copyWith(
      isLoading: true,
      wUserMessages: [...state.wUserMessages, userMessage],
    );

    try {
      final String responseText;

      if (_isMockMode) {
        responseText = state.languageCode == 'tr'
            ? 'Tanığın cevabı: Bilgim dahilinde cevaplıyorum.'
            : 'Witness response: I\'m answering to the best of my knowledge.';
      } else {
        final jsonResponse = await _witnessService!.sendMessage(userMessage);
        if (jsonResponse['isError'] == true) {
          responseText =
              jsonResponse['message'] as String? ?? 'Error occurred.';
        } else {
          responseText = jsonResponse['message'] as String? ?? '...';
        }
      }

      final newTurns = state.turnsUsed + 1;
      final gameOver = newTurns >= state.maxTurns;

      state = state.copyWith(
        wMessages: [...state.wMessages, responseText],
        wQuestionsUsed: state.wQuestionsUsed + 1,
        isLoading: false,
        turnsUsed: newTurns,
        isGameOver: gameOver,
      );
    } catch (_) {
      final errorMsg = state.languageCode == 'tr'
          ? 'Bağlantı hatası. Tekrar dene.'
          : 'Connection error. Try again.';
      state = state.copyWith(
        wMessages: [...state.wMessages, errorMsg],
        isLoading: false,
      );
    }
  }

  void _appendErrorToRoom(int room, Map<String, dynamic>? json) {
    final fallback = state.languageCode == 'tr'
        ? 'Bir hata oluştu.'
        : 'An error occurred.';
    final msg = json?['message'] as String? ?? fallback;
    final errorResponse = SuspectResponse(
      message: msg,
      expression: 'calm',
      topic: 'general',
      confidence: 0.5,
    );
    if (room == 0) {
      state = state.copyWith(
        s1Messages: [...state.s1Messages, errorResponse],
        s1LieFlags: [...state.s1LieFlags, false],
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        s2Messages: [...state.s2Messages, errorResponse],
        s2LieFlags: [...state.s2LieFlags, false],
        isLoading: false,
      );
    }
  }

  // ── Present Evidence ──

  Future<void> presentEvidence(EvidenceItem evidence) async {
    if (state.isLoading) return;
    if (state.isWitnessRoom) return;
    if (state.isAccusationMade || state.isGameOver) return;

    final room = state.activeRoom;
    final isRoom1 = room == 0;
    final usedList = isRoom1 ? state.s1UsedEvidence : state.s2UsedEvidence;
    if (usedList.contains(evidence.id)) return;

    final userMessage = state.languageCode == 'tr'
        ? '📎 Kanıt sunuldu: ${evidence.name}'
        : '📎 Evidence presented: ${evidence.name}';

    state = state.copyWith(
      isLoading: true,
      stressFlash: false,
      clearLastLieResult: true,
      s1UserMessages:
          isRoom1 ? [...state.s1UserMessages, userMessage] : null,
      s2UserMessages:
          !isRoom1 ? [...state.s2UserMessages, userMessage] : null,
    );

    final evidencePrompt = state.languageCode == 'tr'
        ? 'Bunu nasıl açıklarsın? İşte kanıt: ${evidence.name}'
        : 'How do you explain this? Here is the evidence: ${evidence.name}';

    try {
      final Map<String, dynamic> jsonResponse;
      if (_isMockMode) {
        final service = isRoom1 ? _s1MockService! : _s2MockService!;
        jsonResponse = await service.sendMessage(evidencePrompt, evidence: evidence);
      } else {
        final service = isRoom1 ? _s1Service! : _s2Service!;
        jsonResponse = await service.sendMessage(evidencePrompt, evidence: evidence);
      }

      if (jsonResponse['isError'] == true) {
        _appendErrorToRoom(room, jsonResponse);
        return;
      }

      final response = SuspectResponse.fromJson(jsonResponse);
      final engine = isRoom1 ? _s1Engine! : _s2Engine!;
      final currentStress = isRoom1 ? state.s1Stress : state.s2Stress;

      final isLie = engine.determineIsLie(response.topic);
      final newStress = engine.calculateStress(
        currentStress: currentStress,
        topic: response.topic,
        confidence: response.confidence,
        evidence: evidence,
      );

      final newTurns = state.turnsUsed + 1;
      final gameOver = newTurns >= state.maxTurns;

      if (isRoom1) {
        state = state.copyWith(
          s1Messages: [...state.s1Messages, response],
          s1LieFlags: [...state.s1LieFlags, isLie],
          s1Stress: newStress,
          s1Expression: response.expression,
          s1UsedEvidence: [...state.s1UsedEvidence, evidence.id],
          lastPresentedEvidenceName: evidence.name,
          isLoading: false,
          turnsUsed: newTurns,
          isGameOver: gameOver,
          totalEvidencePresented: state.totalEvidencePresented + 1,
        );
      } else {
        state = state.copyWith(
          s2Messages: [...state.s2Messages, response],
          s2LieFlags: [...state.s2LieFlags, isLie],
          s2Stress: newStress,
          s2Expression: response.expression,
          s2UsedEvidence: [...state.s2UsedEvidence, evidence.id],
          lastPresentedEvidenceName: evidence.name,
          isLoading: false,
          turnsUsed: newTurns,
          isGameOver: gameOver,
          totalEvidencePresented: state.totalEvidencePresented + 1,
        );
      }
    } catch (_) {
      _appendErrorToRoom(room, null);
    }
  }

  // ── Check Lie ──

  Future<void> checkLie(int messageIndex) async {
    if (state.isWitnessRoom) return;
    if (state.isAccusationMade || state.isGameOver) return;
    if (state.isLoading) return;

    final room = state.activeRoom;
    final isRoom1 = room == 0;
    final messages = isRoom1 ? state.s1Messages : state.s2Messages;
    final lieFlags = isRoom1 ? state.s1LieFlags : state.s2LieFlags;
    final checked = isRoom1 ? state.s1CheckedIndices : state.s2CheckedIndices;
    final engine = isRoom1 ? _s1Engine : _s2Engine;

    if (messageIndex < 0 || messageIndex >= messages.length) return;
    if (messageIndex >= lieFlags.length) return;
    if (checked.contains(messageIndex)) return;
    if (engine == null) return;

    final isLie = lieFlags[messageIndex];
    final updatedChecked = {...checked, messageIndex};
    final currentStress = isRoom1 ? state.s1Stress : state.s2Stress;

    if (isLie) {
      final newStress = engine.onLieCaught(currentStress);
      if (isRoom1) {
        state = state.copyWith(
          s1CheckedIndices: updatedChecked,
          s1Stress: newStress,
          stressFlash: true,
          lastLieResult: 'caught',
          totalLiesCaught: state.totalLiesCaught + 1,
        );
      } else {
        state = state.copyWith(
          s2CheckedIndices: updatedChecked,
          s2Stress: newStress,
          stressFlash: true,
          lastLieResult: 'caught',
          totalLiesCaught: state.totalLiesCaught + 1,
        );
      }

      final hint = state.languageCode == 'tr'
          ? '[LIE_CAUGHT] Yalanın yakalandı! Çok paniklemiş durumdasın.'
          : '[LIE_CAUGHT] Your lie was caught! You are panicking badly.';
      try {
        if (_isMockMode) {
          if (isRoom1) {
            await _s1MockService?.sendSystemHint(hint);
          } else {
            await _s2MockService?.sendSystemHint(hint);
          }
        } else {
          if (isRoom1) {
            await _s1Service?.sendSystemHint(hint);
          } else {
            await _s2Service?.sendSystemHint(hint);
          }
        }
      } catch (_) {}
    } else {
      final newStress = engine.onWrongAccusation(currentStress);
      if (isRoom1) {
        state = state.copyWith(
          s1CheckedIndices: updatedChecked,
          s1Stress: newStress,
          stressFlash: false,
          lastLieResult: 'wrong',
          totalWrongAccusations: state.totalWrongAccusations + 1,
        );
      } else {
        state = state.copyWith(
          s2CheckedIndices: updatedChecked,
          s2Stress: newStress,
          stressFlash: false,
          lastLieResult: 'wrong',
          totalWrongAccusations: state.totalWrongAccusations + 1,
        );
      }
    }
  }

  bool isMessageChecked(int messageIndex) {
    if (state.isWitnessRoom) return false;
    return state.activeCheckedIndices.contains(messageIndex);
  }

  // ── Accusation ──

  void makeAccusation(String suspectId) {
    if (_activeCase == null) return;
    if (state.isAccusationMade) return;

    final correct = suspectId == _activeCase!.guiltyId;
    state = state.copyWith(
      accusedSuspectId: suspectId,
      isAccusationMade: true,
      isAccusationCorrect: correct,
    );
  }

  // ── Hint ──

  void addHintFromAd() {
    state = state.copyWith(hintCount: state.hintCount + 1);
  }

  Future<void> useHint() async {
    if (state.hintCount <= 0) return;
    if (state.isAccusationMade || state.isGameOver) return;
    if (state.isHintLoading) return;

    state = state.copyWith(isHintLoading: true, clearLastHintMessage: true);

    try {
      final String hintMessage;

      if (_isMockMode) {
        hintMessage = state.languageCode == 'tr'
            ? 'İpucu: Şüphelilerin mali durumlarını karşılaştır.'
            : 'Hint: Compare the financial situations of the suspects.';
      } else {
        final hintPrompt = state.languageCode == 'tr'
            ? '[SİSTEM: Oyuncu ipucu kullandı. '
                'Bu ikili sorguda hangi şüphelinin daha tutarsız davrandığını veya '
                'hangi kanıtın kilit önemde olduğunu kısa ve net bir şekilde fısılda. '
                'Cevabını JSON formatında ver: {"message": "ipucu metni"}]'
            : '[SYSTEM: The player used a hint. '
                'Whisper which suspect is more inconsistent or which evidence is key. '
                'Give your answer in JSON format: {"message": "hint text"}]';

        final service = state.activeRoom == 0
            ? _s1Service
            : (state.activeRoom == 1 ? _s2Service : _witnessService);
        if (service == null) {
          state = state.copyWith(isHintLoading: false);
          return;
        }

        final jsonResponse = await service.sendMessage(hintPrompt);
        if (jsonResponse['isError'] == true) {
          state = state.copyWith(
            isHintLoading: false,
            lastHintMessage: jsonResponse['message'] as String?,
          );
          return;
        }
        hintMessage = jsonResponse['message'] as String? ?? '...';
      }

      state = state.copyWith(
        hintCount: state.hintCount - 1,
        isHintLoading: false,
        lastHintMessage: hintMessage,
      );
    } catch (_) {
      state = state.copyWith(
        isHintLoading: false,
        lastHintMessage: state.languageCode == 'tr'
            ? 'İpucu alınamadı, tekrar dene.'
            : 'Could not get hint, try again.',
      );
    }
  }

  // ── Utilities ──

  void clearStressFlash() {
    state = state.copyWith(stressFlash: false, clearLastLieResult: true);
  }

  void clearHintMessage() {
    state = state.copyWith(clearLastHintMessage: true);
  }

  void clearEvidenceEffect() {
    state = state.copyWith(clearLastPresentedEvidenceName: true);
  }

  void resetGame() {
    _s1Service = null;
    _s2Service = null;
    _witnessService = null;
    _s1MockService = null;
    _s2MockService = null;
    _s1Engine?.reset();
    _s2Engine?.reset();
    _s1Engine = null;
    _s2Engine = null;
    _activeCase = null;
    _isMockMode = false;
    state = const DuoGameState();
  }
}

final duoGameNotifierProvider =
    NotifierProvider<DuoGameNotifier, DuoGameState>(DuoGameNotifier.new);
