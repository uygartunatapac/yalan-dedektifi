import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../core/constants/api_constants.dart';
import '../engine/game_engine.dart';
import '../models/evidence_item.dart';
import '../models/suspect_character.dart';
import '../models/suspect_response.dart';
import '../services/gemini_service.dart';
import '../services/mock_gemini_service.dart';

part 'game_provider.freezed.dart';

bool get _useMockService =>
    ApiConstants.geminiApiKey == 'BURAYA_ANAHTAR_GELECEK';

@freezed
class GameState with _$GameState {
  const factory GameState({
    @Default([]) List<SuspectResponse> messages,
    @Default([]) List<String> userMessages,
    @Default(0) int currentStressLevel,
    @Default(false) bool isLoading,
    @Default(false) bool isConfessed,
    @Default(false) bool stressFlash,
    String? selectedCharacterId,
    String? lastExpression,
    String? lastLieResult,
    @Default([]) List<bool> messageLieFlags,
    @Default({}) Set<int> checkedMessageIndices,
    @Default([]) List<String> usedEvidenceIds,
    String? lastPresentedEvidenceName,
    @Default(1) int hintCount,
    @Default(false) bool isHintLoading,
    String? lastHintMessage,
    @Default('tr') String languageCode,
    // U3: İstatistikler
    @Default(0) int totalLiesCaught,
    @Default(0) int totalWrongAccusations,
    @Default(0) int totalEvidencePresented,
    @Default(0) int turnsUsed,
    @Default(25) int maxTurns,
    @Default(false) bool isGameOver,
  }) = _GameState;
}

class GameNotifier extends Notifier<GameState> {
  GeminiService? _geminiService;
  MockGeminiService? _mockService;
  GameEngine? _gameEngine;
  SuspectCharacter? _activeCharacter;
  bool _isMockMode = false;

  @override
  GameState build() {
    return const GameState();
  }

  void startGame(String characterId, {String languageCode = 'tr'}) {
    final character = SuspectCharacter.getById(characterId, languageCode: languageCode);
    if (character == null) {
      assert(false, 'Unknown character ID: $characterId');
      return;
    }
    _activeCharacter = character;

    _isMockMode = _useMockService;
    if (_isMockMode) {
      _mockService = MockGeminiService(
        characterId: characterId,
        languageCode: languageCode,
      );
    } else {
      _geminiService = GeminiService(
        systemPrompt: character.systemPrompt,
        languageCode: languageCode,
      );
    }

    _gameEngine = GameEngine(profile: character.profile);

    final maxTurns = switch (character.difficultyLevel) {
      1 => 30,
      2 => 28,
      3 => 25,
      4 => 22,
      _ => 20,
    };

    state = GameState(
      selectedCharacterId: characterId,
      languageCode: languageCode,
      currentStressLevel: character.profile.baseStress,
      maxTurns: maxTurns,
    );
  }

  void startGameWithCharacter(SuspectCharacter character,
      {String languageCode = 'tr'}) {
    _activeCharacter = character;

    _isMockMode = _useMockService;
    if (_isMockMode) {
      _mockService = MockGeminiService(
        characterId: character.id,
        languageCode: languageCode,
      );
    } else {
      _geminiService = GeminiService(
        systemPrompt: character.systemPrompt,
        languageCode: languageCode,
      );
    }

    _gameEngine = GameEngine(profile: character.profile);

    final maxTurns = switch (character.difficultyLevel) {
      1 => 30,
      2 => 28,
      3 => 25,
      4 => 22,
      _ => 20,
    };

    state = GameState(
      selectedCharacterId: character.id,
      languageCode: languageCode,
      currentStressLevel: character.profile.baseStress,
      maxTurns: maxTurns,
    );
  }

  SuspectCharacter? get selectedCharacter => _activeCharacter;

  GeminiService? get geminiService => _geminiService;
  GameEngine? get gameEngine => _gameEngine;

  void restoreGame({
    required SuspectCharacter character,
    required GameState savedState,
    required List<Map<String, String>> chatHistory,
    required int engineMessageCount,
  }) {
    _activeCharacter = character;
    _isMockMode = _useMockService;

    if (_isMockMode) {
      _mockService = MockGeminiService(
        characterId: character.id,
        languageCode: savedState.languageCode,
      );
    } else {
      _geminiService = GeminiService(
        systemPrompt: character.systemPrompt,
        languageCode: savedState.languageCode,
      );
      _geminiService!.restoreHistory(chatHistory);
    }

    _gameEngine = GameEngine(profile: character.profile);
    _gameEngine!.restoreMessageCount(engineMessageCount);

    state = savedState;
  }

  // O3 FIX: Eşzamanlı mesaj gönderme koruması
  Future<void> sendMessage(String userMessage) async {
    if (state.isLoading) return;
    if (state.isConfessed || state.isGameOver) return;
    if (state.selectedCharacterId == null) return;
    if (_gameEngine == null) return;
    if (userMessage.trim().isEmpty) return;

    state = state.copyWith(
      userMessages: [...state.userMessages, userMessage],
      isLoading: true,
      stressFlash: false,
      lastLieResult: null,
      lastPresentedEvidenceName: null,
    );

    try {
      final Map<String, dynamic> jsonResponse;
      if (_isMockMode) {
        jsonResponse = await _mockService!.sendMessage(userMessage);
      } else {
        jsonResponse = await _geminiService!.sendMessage(userMessage);
      }

      if (jsonResponse['isError'] == true) {
        final fallback = state.languageCode == 'tr'
            ? 'Bir hata oluştu.'
            : 'An error occurred.';
        final errorResponse = SuspectResponse(
          message: jsonResponse['message'] as String? ?? fallback,
          expression: 'calm',
          topic: 'general',
          confidence: 0.5,
        );
        state = state.copyWith(
          messages: [...state.messages, errorResponse],
          messageLieFlags: [...state.messageLieFlags, false],
          isLoading: false,
        );
        return;
      }

      if (_gameEngine == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final suspectResponse = SuspectResponse.fromJson(jsonResponse);

      final isLie = _gameEngine!.determineIsLie(suspectResponse.topic);
      final newStress = _gameEngine!.calculateStress(
        currentStress: state.currentStressLevel,
        topic: suspectResponse.topic,
        confidence: suspectResponse.confidence,
      );
      final shouldConfess = _gameEngine!.shouldConfess(newStress);

      final newTurns = state.turnsUsed + 1;
      final gameOver = !shouldConfess && newTurns >= state.maxTurns;

      state = state.copyWith(
        messages: [...state.messages, suspectResponse],
        messageLieFlags: [...state.messageLieFlags, isLie],
        currentStressLevel: newStress,
        lastExpression: suspectResponse.expression,
        isLoading: false,
        isConfessed: shouldConfess,
        turnsUsed: newTurns,
        isGameOver: gameOver,
      );
    } catch (_) {
      final errorMsg = state.languageCode == 'tr'
          ? 'Bağlantı hatası. Tekrar dene.'
          : 'Connection error. Try again.';
      state = state.copyWith(
        messages: [
          ...state.messages,
          SuspectResponse(
            message: errorMsg,
            expression: 'calm',
            topic: 'general',
            confidence: 0.5,
          ),
        ],
        messageLieFlags: [...state.messageLieFlags, false],
        isLoading: false,
      );
    }
  }

  Future<void> presentEvidence(EvidenceItem evidence) async {
    if (state.isLoading) return;
    if (state.isConfessed || state.isGameOver) return;
    if (state.selectedCharacterId == null) return;
    if (_gameEngine == null) return;
    if (state.usedEvidenceIds.contains(evidence.id)) return;

    final String userMessage;
    if (state.languageCode == 'tr') {
      userMessage = '📎 Kanıt sunuldu: ${evidence.name}';
    } else {
      userMessage = '📎 Evidence presented: ${evidence.name}';
    }

    // Kanıtı henüz harcamıyoruz — sadece loading başlat
    state = state.copyWith(
      userMessages: [...state.userMessages, userMessage],
      isLoading: true,
      stressFlash: false,
      lastLieResult: null,
    );

    final String evidenceMessage;
    if (state.languageCode == 'tr') {
      evidenceMessage =
          'Bunu nasıl açıklarsın? İşte kanıt: ${evidence.name}';
    } else {
      evidenceMessage =
          'How do you explain this? Here is the evidence: ${evidence.name}';
    }

    try {
      final Map<String, dynamic> jsonResponse;
      if (_isMockMode) {
        jsonResponse = await _mockService!.sendMessage(
          evidenceMessage,
          evidence: evidence,
        );
      } else {
        jsonResponse = await _geminiService!.sendMessage(
          evidenceMessage,
          evidence: evidence,
        );
      }

      if (jsonResponse['isError'] == true) {
        final fallback = state.languageCode == 'tr'
            ? 'Bir hata oluştu.'
            : 'An error occurred.';
        final errorResponse = SuspectResponse(
          message: jsonResponse['message'] as String? ?? fallback,
          expression: 'calm',
          topic: 'general',
          confidence: 0.5,
        );
        state = state.copyWith(
          messages: [...state.messages, errorResponse],
          messageLieFlags: [...state.messageLieFlags, false],
          isLoading: false,
        );
        return;
      }

      if (_gameEngine == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final suspectResponse = SuspectResponse.fromJson(jsonResponse);

      final isLie = _gameEngine!.determineIsLie(suspectResponse.topic);
      final newStress = _gameEngine!.calculateStress(
        currentStress: state.currentStressLevel,
        topic: suspectResponse.topic,
        confidence: suspectResponse.confidence,
        evidence: evidence,
      );
      final shouldConfess = _gameEngine!.shouldConfess(newStress);

      // Başarılı — artık kanıtı harcanmış olarak işaretle
      final newTurns = state.turnsUsed + 1;
      final gameOver = !shouldConfess && newTurns >= state.maxTurns;

      state = state.copyWith(
        messages: [...state.messages, suspectResponse],
        messageLieFlags: [...state.messageLieFlags, isLie],
        usedEvidenceIds: [...state.usedEvidenceIds, evidence.id],
        lastPresentedEvidenceName: evidence.name,
        currentStressLevel: newStress,
        lastExpression: suspectResponse.expression,
        isLoading: false,
        isConfessed: shouldConfess,
        turnsUsed: newTurns,
        isGameOver: gameOver,
        totalEvidencePresented: state.totalEvidencePresented + 1,
      );
    } catch (_) {
      final errorMsg = state.languageCode == 'tr'
          ? 'Bağlantı hatası. Tekrar dene.'
          : 'Connection error. Try again.';
      state = state.copyWith(
        messages: [
          ...state.messages,
          SuspectResponse(
            message: errorMsg,
            expression: 'calm',
            topic: 'general',
            confidence: 0.5,
          ),
        ],
        messageLieFlags: [...state.messageLieFlags, false],
        isLoading: false,
      );
    }
  }

  void clearEvidenceEffect() {
    state = state.copyWith(lastPresentedEvidenceName: null);
  }

  void addHintFromAd() {
    state = state.copyWith(hintCount: state.hintCount + 1);
  }

  // B1+B3+K4 FIX: useHint — hak başarı sonrası düşer, null guard, isError kontrolü
  Future<void> useHint() async {
    if (state.hintCount <= 0) return;
    if (state.isConfessed || state.isGameOver) return;
    if (state.isHintLoading) return;

    state = state.copyWith(
      isHintLoading: true,
      lastHintMessage: null,
    );

    try {
      final String hintMessage;

      if (_isMockMode) {
        if (_mockService == null) {
          state = state.copyWith(isHintLoading: false);
          return;
        }
        hintMessage = _mockService!.getHint(languageCode: state.languageCode);
      } else {
        if (_geminiService == null) {
          state = state.copyWith(isHintLoading: false);
          return;
        }
        final String hintPrompt;
        if (state.languageCode == 'tr') {
          hintPrompt =
              '[SİSTEM: Oyuncu ipucu kullandı. '
              'Şüphelinin en büyük açığını veya elindeki hangi kanıtın şu an etkili olacağını '
              'kısa ve net bir şekilde oyuncuya fısılda. Cevabını normal JSON formatında ver, '
              'message alanına ipucunu yaz. Expression olarak "nervous" kullan.]';
        } else {
          hintPrompt =
              '[SYSTEM: The player used a hint. '
              'Whisper the suspect\'s biggest weakness or which evidence would be effective right now. '
              'Keep it short and clear. Give your answer in normal JSON format, '
              'write the hint in the message field. Use "nervous" as the expression.]';
        }

        final jsonResponse = await _geminiService!.sendMessage(hintPrompt);

        if (jsonResponse['isError'] == true) {
          // Hata — hakkı iade et
          state = state.copyWith(
            isHintLoading: false,
            lastHintMessage: jsonResponse['message'] as String? ??
                (state.languageCode == 'tr'
                    ? 'İpucu alınamadı, tekrar dene.'
                    : 'Could not get hint, try again.'),
          );
          return;
        } else {
          final hintResponse = SuspectResponse.fromJson(jsonResponse);
          hintMessage = hintResponse.message;
        }
      }

      // Başarılı — hakkı düşür
      state = state.copyWith(
        hintCount: state.hintCount - 1,
        isHintLoading: false,
        lastHintMessage: hintMessage,
      );
    } catch (_) {
      // Hata — hakkı iade et (düşürmüyoruz)
      state = state.copyWith(
        isHintLoading: false,
        lastHintMessage: state.languageCode == 'tr'
            ? 'İpucu alınamadı, tekrar dene.'
            : 'Could not get hint, try again.',
      );
    }
  }

  void clearHintMessage() {
    state = state.copyWith(lastHintMessage: null);
  }

  Future<void> checkLie(int messageIndex) async {
    if (messageIndex < 0 || messageIndex >= state.messages.length) return;
    if (messageIndex >= state.messageLieFlags.length) return;
    if (state.isConfessed || state.isGameOver) return;
    if (state.isLoading) return;
    if (_gameEngine == null) return;
    if (state.checkedMessageIndices.contains(messageIndex)) return;

    final isLie = state.messageLieFlags[messageIndex];
    final updatedChecked = {...state.checkedMessageIndices, messageIndex};

    if (isLie) {
      final newStress = _gameEngine!.onLieCaught(state.currentStressLevel);
      final shouldConfess = _gameEngine!.shouldConfess(newStress);

      state = state.copyWith(
        checkedMessageIndices: updatedChecked,
        currentStressLevel: newStress,
        stressFlash: true,
        lastLieResult: 'caught',
        isConfessed: shouldConfess,
        totalLiesCaught: state.totalLiesCaught + 1,
      );

      final hint = state.languageCode == 'tr'
          ? '[LIE_CAUGHT] Yalanın yakalandı! Çok paniklemiş durumdasın, kekeleyerek '
              'cevap ver ve daha çok açık ver.'
          : '[LIE_CAUGHT] Your lie was caught! You are panicking badly, stutter '
              'in your answers and reveal more weaknesses.';

      try {
        if (_isMockMode) {
          await _mockService?.sendSystemHint(hint);
        } else {
          await _geminiService?.sendSystemHint(hint);
        }
      } catch (_) {
        // Hint gönderimi kritik değil — state zaten güncellendi
      }
    } else {
      final newStress =
          _gameEngine!.onWrongAccusation(state.currentStressLevel);

      state = state.copyWith(
        checkedMessageIndices: updatedChecked,
        currentStressLevel: newStress,
        stressFlash: false,
        lastLieResult: 'wrong',
        totalWrongAccusations: state.totalWrongAccusations + 1,
      );
    }
  }

  bool isMessageChecked(int messageIndex) {
    return state.checkedMessageIndices.contains(messageIndex);
  }

  void clearStressFlash() {
    state = state.copyWith(stressFlash: false, lastLieResult: null);
  }

  void resetGame() {
    _geminiService = null;
    _mockService = null;
    _gameEngine?.reset();
    _gameEngine = null;
    _activeCharacter = null;
    _isMockMode = false;
    state = const GameState();
  }
}

final gameNotifierProvider =
    NotifierProvider<GameNotifier, GameState>(GameNotifier.new);
