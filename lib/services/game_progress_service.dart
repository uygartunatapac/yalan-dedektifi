import 'package:shared_preferences/shared_preferences.dart';

class GameProgressService {
  GameProgressService._();
  static final instance = GameProgressService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p => _prefs!;

  // ─── Completed Characters ───

  Set<String> get completedCharacterIds {
    return (_p.getStringList('completedCharacters') ?? []).toSet();
  }

  Future<void> markCharacterCompleted(String characterId) async {
    final current = completedCharacterIds;
    current.add(characterId);
    await _p.setStringList('completedCharacters', current.toList());
  }

  // ─── Best Scores ───

  int getBestScore(String characterId) {
    return _p.getInt('bestScore_$characterId') ?? 0;
  }

  Future<void> saveBestScore(String characterId, int score) async {
    final current = getBestScore(characterId);
    if (score > current) {
      await _p.setInt('bestScore_$characterId', score);
    }
  }

  // ─── Stats ───

  int get totalGamesPlayed => _p.getInt('totalGamesPlayed') ?? 0;

  Future<void> incrementGamesPlayed() async {
    await _p.setInt('totalGamesPlayed', totalGamesPlayed + 1);
  }

  // ─── Sound Mute ───

  bool get isMuted => _p.getBool('isMuted') ?? false;

  Future<void> setMuted(bool value) async {
    await _p.setBool('isMuted', value);
  }

  // ─── Tutorial ───

  bool get tutorialShown => _p.getBool('tutorialShown') ?? false;

  Future<void> setTutorialShown() async {
    await _p.setBool('tutorialShown', true);
  }

  // ─── Play Credits (1 free daily + ad for more) ───

  static const int freeDaily = 1;

  String get _todayKey {
    final now = DateTime.now();
    return 'daily_v2_${now.year}_${now.month}_${now.day}';
  }

  String get _todayCreditsKey => '${_todayKey}_credits';

  int get todayGamesPlayed => _p.getInt(_todayKey) ?? 0;

  int get todayCredits => _p.getInt(_todayCreditsKey) ?? freeDaily;

  bool get hasPlayCredit => todayCredits > 0;

  bool get needsAdToPlay => todayGamesPlayed >= freeDaily && todayCredits <= 0;

  Future<void> consumePlayCredit() async {
    await _p.setInt(_todayKey, todayGamesPlayed + 1);
    final newCredits = (todayCredits - 1).clamp(0, 999);
    await _p.setInt(_todayCreditsKey, newCredits);
  }

  Future<void> earnCreditFromAd() async {
    await _p.setInt(_todayCreditsKey, todayCredits + 1);
  }

  // ─── Score Calculation ───

  static int calculateScore({
    required int difficultyLevel,
    required int liesCaught,
    required int wrongAccusations,
    required int evidenceUsed,
    required int turnsUsed,
    required bool confessed,
  }) {
    if (!confessed) return 0;

    final baseScore = difficultyLevel * 100;
    final lieBonus = liesCaught * 20;
    final wrongPenalty = wrongAccusations * 15;
    final evidenceBonus = evidenceUsed * 10;
    final turnPenalty = turnsUsed;
    final perfectBonus = wrongAccusations == 0 ? 50 : 0;

    final total =
        baseScore + lieBonus - wrongPenalty + evidenceBonus - turnPenalty + perfectBonus;
    return total.clamp(0, 9999);
  }

  static String getRank(int score) {
    if (score >= 450) return 'legend';
    if (score >= 300) return 'chief';
    if (score >= 150) return 'senior';
    if (score >= 50) return 'detective';
    return 'rookie';
  }
}
