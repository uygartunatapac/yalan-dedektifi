import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Oyunun ses yönetim servisi.
/// Başarı/hata sesleri + stres seviyesine göre hızlanan kalp atışı.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _heartbeatPlayer = AudioPlayer();

  bool _isHeartbeatPlaying = false;
  bool _isMuted = false;
  int _lastKnownStress = 0;

  /// Ses dosyalarının varlığını kontrol et (asset yoksa crash olmasın)
  bool _assetsReady = false;

  /// Servisi başlat
  Future<void> init() async {
    try {
      // Ses seviyelerini ayarla
      await _sfxPlayer.setVolume(0.7);
      await _heartbeatPlayer.setVolume(0.3);
      await _heartbeatPlayer.setReleaseMode(ReleaseMode.loop);
      _assetsReady = true;
    } catch (_) {
      _assetsReady = false;
    }
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    if (_isMuted) {
      stopHeartbeat();
      _sfxPlayer.stop();
    } else {
      updateHeartbeatForStress(_lastKnownStress);
    }
  }

  bool get isMuted => _isMuted;

  // ─── SFX (Kısa Sesler) ───

  /// Yalan yakalandığında çalan başarı sesi
  Future<void> playLieCaught() async {
    if (_isMuted || !_assetsReady) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('sounds/lie_caught.mp3'));
    } catch (_) {
      // Ses dosyası yoksa sessizce devam et
    }
  }

  /// Yanlış suçlama sesi
  Future<void> playWrongAccusation() async {
    if (_isMuted || !_assetsReady) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('sounds/wrong_accusation.mp3'));
    } catch (_) {
      // Ses dosyası yoksa sessizce devam et
    }
  }

  /// Mesaj gönderme sesi
  Future<void> playMessageSent() async {
    if (_isMuted || !_assetsReady) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('sounds/message_sent.mp3'));
    } catch (_) {}
  }

  /// İtiraf anı sesi
  Future<void> playConfession() async {
    if (_isMuted || !_assetsReady) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('sounds/confession.mp3'));
    } catch (_) {}
  }

  // ─── Kalp Atışı (Arka Plan Müziği) ───

  Future<void> startHeartbeat() async {
    if (_isMuted || !_assetsReady || _isHeartbeatPlaying) return;
    _isHeartbeatPlaying = true;
    try {
      await _heartbeatPlayer.play(AssetSource('sounds/heartbeat.mp3'));
    } catch (_) {
      _isHeartbeatPlaying = false;
    }
  }

  /// Kalp atışını durdur
  Future<void> stopHeartbeat() async {
    if (!_isHeartbeatPlaying) return;
    _isHeartbeatPlaying = false;
    try {
      await _heartbeatPlayer.stop();
    } catch (_) {}
  }

  /// Stres seviyesine göre kalp atışı hızını ve sesini güncelle
  /// stressLevel: 0-100
  Future<void> updateHeartbeatForStress(int stressLevel) async {
    _lastKnownStress = stressLevel;
    if (_isMuted || !_assetsReady) return;

    // Stres 20'nin altında ise kalp atışı kapalı
    if (stressLevel < 20) {
      await stopHeartbeat();
      return;
    }

    // Kalp atışı henüz başlamamışsa başlat
    if (!_isHeartbeatPlaying) {
      await startHeartbeat();
    }

    // Strese göre hız: 0.8x (sakin) → 2.0x (panik)
    final playbackRate = 0.8 + (stressLevel / 100) * 1.2;
    // Strese göre ses: 0.15 (sakin) → 0.6 (panik)
    final volume = 0.15 + (stressLevel / 100) * 0.45;

    try {
      await _heartbeatPlayer.setPlaybackRate(playbackRate);
      await _heartbeatPlayer.setVolume(volume);
    } catch (_) {}
  }

  // ─── Haptic Feedback (Titreşim) ───

  /// Yalan yakalandığında güçlü titreşim
  static Future<void> hapticLieCaught() async {
    await HapticFeedback.heavyImpact();
    // İkinci titreşim — çift darbe efekti
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.mediumImpact();
  }

  /// Yanlış suçlamada hafif titreşim
  static Future<void> hapticWrongAccusation() async {
    await HapticFeedback.lightImpact();
  }

  /// İtiraf anında uzun titreşim dizisi
  static Future<void> hapticConfession() async {
    for (var i = 0; i < 3; i++) {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
    }
  }

  /// Mesaj gönderildiğinde çok hafif titreşim
  static Future<void> hapticMessageSent() async {
    await HapticFeedback.selectionClick();
  }

  // ─── Temizlik ───

  /// Tüm sesleri durdur ve kaynakları serbest bırak
  Future<void> dispose() async {
    try {
      await _sfxPlayer.dispose();
    } catch (_) {}
    try {
      await _heartbeatPlayer.dispose();
    } catch (_) {}
    _isHeartbeatPlaying = false;
  }
}
