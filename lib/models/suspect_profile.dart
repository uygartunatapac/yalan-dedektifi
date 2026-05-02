/// Her şüphelinin oyun motoru tarafından kullanılan davranış profili.
class SuspectProfile {
  /// Konu bazlı doğruluk haritası: topic → isLie
  final Map<String, bool> topicLieMap;

  /// Şüpheliyi ekstra strese sokan hassas topic anahtarları
  /// (S4 FIX: artık topic key'leriyle eşleşiyor, Türkçe kelime değil)
  final List<String> weakTopics;

  final int baseStress;
  final int confessionThreshold;
  final Map<String, int> evidenceStressMap;
  final int lieCaughtStressDelta;
  final int wrongAccusationStressDelta;
  final int naturalStressPerMessage;

  /// S6 FIX: Pasif stres tavanı — oyuncu aktif hamle yapmadan bu değerin
  /// üstüne stres çıkamaz. Yalan yakalama ve kanıt sunma ile aşılır.
  final int passiveStressCap;

  const SuspectProfile({
    required this.topicLieMap,
    required this.weakTopics,
    this.baseStress = 10,
    this.confessionThreshold = 100,
    this.evidenceStressMap = const {},
    this.lieCaughtStressDelta = 20,
    this.wrongAccusationStressDelta = -10,
    this.naturalStressPerMessage = 2,
    this.passiveStressCap = 55,
  });

  bool isTopicLie(String topic) {
    return topicLieMap[topic] ?? false;
  }

  /// S4 FIX: Topic doğrudan weakTopics listesinde var mı kontrol et
  bool isWeakTopic(String topic) {
    return weakTopics.contains(topic);
  }
}
