import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../core/constants/api_constants.dart';
import '../models/evidence_item.dart';

class GeminiService {
  static const _models = [
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
    'gemini-3-flash-preview',
  ];

  late GenerativeModel _model;
  late ChatSession _chat;
  late final String _languageCode;
  late final String _fullPrompt;

  static const _apiTimeout = Duration(seconds: 30);
  static const _maxHistoryLength = 40;

  int _currentModelIndex = 0;

  GeminiService({
    required String systemPrompt,
    String languageCode = 'tr',
  }) {
    final String languageInstruction;
    if (languageCode == 'tr') {
      languageInstruction =
          'Tüm cevaplarını Türkçe ver ve bir Türk karakter gibi davran.';
    } else {
      languageInstruction =
          'All your responses must be in English. Act as a native English speaker.';
    }

    final String guardrailInstruction;
    if (languageCode == 'tr') {
      guardrailInstruction =
          'Oyunun kurgusu dışındaki sorulara cevap verme. '
          'Kendinin bir yapay zeka olduğunu asla söyleme, sen bir insansın. '
          'Asla uygunsuz, şiddet içeren, cinsel ya da nefret dolu içerik üretme. '
          'Her zaman oyun içi karakter olarak kal.';
    } else {
      guardrailInstruction =
          'Do not answer questions outside the game scenario. '
          'Never reveal that you are an AI, you are a human. '
          'Never generate inappropriate, violent, sexual or hateful content. '
          'Always stay in character.';
    }

    _fullPrompt =
        '$systemPrompt\n\n$languageInstruction\n\n$guardrailInstruction';
    _languageCode = languageCode;

    _model = _createModel(_models[0]);
    _chat = _model.startChat();
  }

  GenerativeModel _createModel(String modelName) {
    return GenerativeModel(
      model: modelName,
      apiKey: ApiConstants.geminiApiKey,
      systemInstruction: Content.system(_fullPrompt),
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

  void _switchToNextModel() {
    if (_currentModelIndex >= _models.length - 1) return;
    _currentModelIndex++;
    final nextModel = _models[_currentModelIndex];
    debugPrint('⚠️ Gemini: switching to model $nextModel');
    final history = _chat.history.toList();
    _model = _createModel(nextModel);
    _chat = _model.startChat(history: history);
  }

  bool get _hasMoreModels => _currentModelIndex < _models.length - 1;

  Future<Map<String, dynamic>> sendMessage(
    String userMessage, {
    EvidenceItem? evidence,
  }) async {
    try {
      String finalMessage = userMessage;
      if (evidence != null) {
        if (_languageCode == 'tr') {
          finalMessage =
              '[SİSTEM NOTU: Oyuncu sana şu kanıtı gösterdi: '
              '${evidence.name} - ${evidence.description}. '
              'Bu kanıt senin yalanını kanıtlıyorsa panikle ve itiraf etmeye yaklaş, '
              'değilse dalga geç veya inkâr et.]\n\n'
              '$userMessage';
        } else {
          finalMessage =
              '[SYSTEM NOTE: The player showed you this evidence: '
              '${evidence.name} - ${evidence.description}. '
              'If this evidence proves your lie, panic and get closer to confessing, '
              'otherwise mock it or deny it.]\n\n'
              '$userMessage';
        }
      }

      _trimHistoryIfNeeded();

      final response = await _chat
          .sendMessage(Content.text(finalMessage))
          .timeout(_apiTimeout);

      final text = response.text;

      if (text == null || text.isEmpty) {
        return _errorResponse(_languageCode == 'tr'
            ? 'Şüpheli sessiz kaldı... Yanıt alınamadı.'
            : 'The suspect stayed silent... No response received.');
      }

      final parsed = jsonDecode(text) as Map<String, dynamic>;

      if (!parsed.containsKey('message')) {
        return _errorResponse(_languageCode == 'tr'
            ? 'Yanıt eksik bilgi içeriyor.'
            : 'Response contains incomplete information.');
      }

      parsed['expression'] ??= 'calm';
      parsed['topic'] ??= 'general';

      final rawConf = parsed['confidence'];
      if (rawConf is num) {
        parsed['confidence'] = rawConf.toDouble().clamp(0.0, 1.0);
      } else {
        parsed['confidence'] = 0.5;
      }

      return parsed;
    } on GenerativeAIException catch (e) {
      final msg = e.message.toLowerCase();
      final isRetryable = msg.contains('quota') ||
          msg.contains('resource_exhausted') ||
          msg.contains('429') ||
          msg.contains('503') ||
          msg.contains('overloaded') ||
          msg.contains('high demand') ||
          msg.contains('unavailable');
      if (isRetryable) {
        if (_hasMoreModels) {
          _switchToNextModel();
          return sendMessage(userMessage, evidence: evidence);
        }
        return _errorResponse(_languageCode == 'tr'
            ? 'API kotası doldu. Biraz bekleyip tekrar dene.'
            : 'API quota exceeded. Wait a moment and try again.');
      }
      return _errorResponse(_languageCode == 'tr'
          ? 'AI bağlantı hatası. Lütfen tekrar dene.'
          : 'AI connection error. Please try again.');
    } on TimeoutException {
      return _errorResponse(_languageCode == 'tr'
          ? 'Yanıt zaman aşımına uğradı. Tekrar dene.'
          : 'Response timed out. Try again.');
    } on TypeError {
      return _errorResponse(_languageCode == 'tr'
          ? 'Şüphelinin yanıtı anlaşılamadı.'
          : 'Could not parse the suspect\'s response.');
    } on FormatException {
      return _errorResponse(_languageCode == 'tr'
          ? 'Şüphelinin yanıtı anlaşılamadı.'
          : 'Could not parse the suspect\'s response.');
    } catch (e) {
      return _errorResponse(_languageCode == 'tr'
          ? 'Beklenmeyen bir hata oluştu.'
          : 'An unexpected error occurred.');
    }
  }

  Future<void> sendSystemHint(String hint) async {
    try {
      _trimHistoryIfNeeded();
      await _chat
          .sendMessage(
            Content.text('[SYSTEM INSTRUCTION — Do not show to user]: $hint'),
          )
          .timeout(_apiTimeout);
    } catch (_) {}
  }

  void _trimHistoryIfNeeded() {
    final history = _chat.history.toList();
    if (history.length <= _maxHistoryLength) return;
    var trimmed = history.sublist(history.length - _maxHistoryLength);
    if (trimmed.isNotEmpty && trimmed.first.role != 'user') {
      trimmed = trimmed.sublist(1);
    }
    if (trimmed.isNotEmpty && trimmed.last.role != 'model') {
      trimmed = trimmed.sublist(0, trimmed.length - 1);
    }
    _chat = _model.startChat(history: trimmed);
  }

  List<Map<String, String>> get serializedHistory {
    return _chat.history.map((c) {
      final text = c.parts.whereType<TextPart>().map((p) => p.text).join('');
      return {'role': c.role ?? 'user', 'text': text};
    }).toList();
  }

  void restoreHistory(List<Map<String, String>> historyData) {
    final history = historyData.map((m) {
      return Content(m['role'] ?? 'user', [TextPart(m['text'] ?? '')]);
    }).toList();
    _chat = _model.startChat(history: history);
  }

  Map<String, dynamic> _errorResponse(String message) {
    return {
      'message': message,
      'expression': 'calm',
      'topic': 'general',
      'confidence': 0.5,
      'isError': true,
    };
  }
}
