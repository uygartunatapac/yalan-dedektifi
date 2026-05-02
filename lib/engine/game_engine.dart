import '../models/evidence_item.dart';
import '../models/suspect_profile.dart';

/// Oyunun deterministik kurallarını yöneten motor.
class GameEngine {
  final SuspectProfile profile;
  int _messageCount = 0;

  GameEngine({required this.profile});

  bool determineIsLie(String topic) {
    return profile.isTopicLie(topic);
  }

  /// Yeni bir mesaj sonrası stres seviyesini hesaplar.
  /// S6 FIX: Kanıt veya yalan yakalama olmadan stres passiveStressCap'i aşamaz.
  int calculateStress({
    required int currentStress,
    required String topic,
    required double confidence,
    EvidenceItem? evidence,
  }) {
    _messageCount++;
    int delta = 0;

    delta += profile.naturalStressPerMessage;

    if (_messageCount % 4 == 0) {
      delta += 2;
    }

    // S4 FIX: weakTopics kullan
    if (profile.isWeakTopic(topic)) {
      delta += 5;
    }

    final clampedConfidence = confidence.clamp(0.0, 1.0);
    if (clampedConfidence < 0.4) {
      delta += 3;
    }

    // Kanıt sunulduysa — aktif hamle, passiveStressCap uygulanmaz
    if (evidence != null) {
      final evidenceStress = profile.evidenceStressMap[evidence.id];
      if (evidenceStress != null) {
        delta += evidenceStress;
      } else if (evidence.isKeyEvidence) {
        delta += 20;
      } else {
        delta += 10;
      }
      return (currentStress + delta).clamp(0, 100);
    }

    // S6 FIX: Kanıt yoksa pasif stres tavanını uygula
    final newStress = (currentStress + delta).clamp(0, 100);
    return newStress > profile.passiveStressCap
        ? (currentStress < profile.passiveStressCap
            ? profile.passiveStressCap
            : currentStress)
        : newStress;
  }

  /// Aktif hamle — passiveStressCap uygulanmaz
  int onLieCaught(int currentStress) {
    return (currentStress + profile.lieCaughtStressDelta).clamp(0, 100);
  }

  int onWrongAccusation(int currentStress) {
    return (currentStress + profile.wrongAccusationStressDelta)
        .clamp(profile.baseStress, 100);
  }

  bool shouldConfess(int stressLevel) {
    return stressLevel >= profile.confessionThreshold;
  }

  void restoreMessageCount(int count) => _messageCount = count;

  int get messageCount => _messageCount;

  void reset() {
    _messageCount = 0;
  }
}
