import 'package:flutter/foundation.dart';

import '../core/constants/api_constants.dart';
import 'ad_service.dart';
import 'connectivity_service.dart';
import 'game_progress_service.dart';
import 'sound_service.dart';

/// Başlatma mesajlarını dil bazlı aktarmak için kullanılır.
class InitMessages {
  final String initSound;
  final String initAds;
  final String initGemini;
  final String initGeminiConnected;
  final String initDemoMode;
  final String initReady;

  const InitMessages({
    required this.initSound,
    required this.initAds,
    required this.initGemini,
    required this.initGeminiConnected,
    required this.initDemoMode,
    required this.initReady,
  });
}

/// Uygulama başlatma servisi.
/// Tüm gerekli servisleri sırasıyla başlatır ve durumu raporlar.
class InitializationService {
  InitializationService._();

  /// Tüm servisleri başlatır. Splash screen'den çağrılır.
  /// Her adımın durumunu [onProgress] callback'i ile bildirir.
  /// [messages] parametresi ile dil bazlı mesajlar alır.
  static Future<void> initialize({
    required void Function(String message, double progress) onProgress,
    required InitMessages messages,
  }) async {
    // 0. SharedPreferences & Connectivity
    await GameProgressService.instance.init();
    await ConnectivityService.instance.init();

    // 1. Ses servisi
    onProgress(messages.initSound, 0.2);
    await SoundService.instance.init();
    await Future.delayed(const Duration(milliseconds: 300));

    // 2. Reklam servisi (AdMob)
    onProgress(messages.initAds, 0.4);
    try {
      await AdService.instance.initialize();
    } catch (e) {
      debugPrint('⚠️ AdMob başlatılamadı: $e');
    }
    await Future.delayed(const Duration(milliseconds: 300));

    // 3. Gemini API kontrolü
    onProgress(messages.initGemini, 0.7);
    final isRealApi = ApiConstants.geminiApiKey != 'BURAYA_ANAHTAR_GELECEK';
    if (isRealApi) {
      onProgress(messages.initGeminiConnected, 0.85);
    } else {
      onProgress(messages.initDemoMode, 0.85);
    }
    await Future.delayed(const Duration(milliseconds: 400));

    // 4. Tamamlandı
    onProgress(messages.initReady, 1.0);
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
