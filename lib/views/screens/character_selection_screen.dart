import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/duo_case.dart';
import '../../models/suspect_character.dart';
import '../../providers/game_provider.dart';
import '../../providers/duo_game_provider.dart';
import '../../services/game_progress_service.dart';
import '../../services/game_save_service.dart';
import '../../services/duo_scenario_generator_service.dart';
import '../../services/scenario_generator_service.dart';
import '../../services/ad_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/no_internet_banner.dart';
import '../widgets/tutorial_sheet.dart';
import 'case_file_screen.dart';
import 'duo_case_file_screen.dart';
import 'duo_interrogation_screen.dart';
import 'interrogation_screen.dart';
import 'settings_screen.dart';

class CharacterSelectionScreen extends ConsumerStatefulWidget {
  const CharacterSelectionScreen({super.key});

  @override
  ConsumerState<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState
    extends ConsumerState<CharacterSelectionScreen> {
  bool _isGenerating = false;
  bool _isGeneratingDuo = false;
  bool _isNavigating = false;
  String? _generateError;
  String? _generateDuoError;
  Set<String> _completedIds = {};
  bool _hasSavedSolo = false;
  bool _hasSavedDuo = false;

  bool get _hasApiKey =>
      ApiConstants.geminiApiKey != 'BURAYA_ANAHTAR_GELECEK';

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      _completedIds = GameProgressService.instance.completedCharacterIds;
    } catch (_) {}

    try {
      final solo = await GameSaveService.instance.hasSavedSoloGame();
      final duo = await GameSaveService.instance.hasSavedDuoGame();
      if (mounted) {
        setState(() {
          _hasSavedSolo = solo;
          _hasSavedDuo = duo;
        });
      }
    } catch (_) {}
  }

  Future<void> _resumeSoloGame() async {
    if (_isNavigating) return;
    final saved = await GameSaveService.instance.loadSoloGame();
    if (saved == null || !mounted) return;

    _isNavigating = true;

    ref.read(gameNotifierProvider.notifier).restoreGame(
          character: saved.character,
          savedState: saved.gameState,
          chatHistory: saved.chatHistory,
          engineMessageCount: saved.engineMessageCount,
        );

    Navigator.of(context)
        .push(
          MaterialPageRoute(builder: (_) => const InterrogationScreen()),
        )
        .then((_) {
      _isNavigating = false;
      if (mounted) _loadProgress();
    });
  }

  Future<void> _resumeDuoGame() async {
    if (_isNavigating) return;
    final saved = await GameSaveService.instance.loadDuoGame();
    if (saved == null || !mounted) return;

    _isNavigating = true;

    ref.read(duoGameNotifierProvider.notifier).restoreGame(
          duoCase: saved.duoCase,
          savedState: saved.gameState,
          s1ChatHistory: saved.s1ChatHistory,
          s2ChatHistory: saved.s2ChatHistory,
          wChatHistory: saved.wChatHistory,
          s1EngineMessageCount: saved.s1EngineMessageCount,
          s2EngineMessageCount: saved.s2EngineMessageCount,
        );

    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) =>
                DuoInterrogationScreen(duoCase: saved.duoCase),
          ),
        )
        .then((_) {
      _isNavigating = false;
      if (mounted) _loadProgress();
    });
  }

  void _showTutorial() {
    TutorialSheet.show(context);
  }

  /// Oyun hakkı kontrolü. Hak varsa true döner ve krediyi düşer.
  /// Hak yoksa reklam dialog'u gösterir.
  Future<bool> _checkAndConsumeCredit() async {
    final gps = GameProgressService.instance;

    if (gps.hasPlayCredit) {
      await gps.consumePlayCredit();
      return true;
    }

    return await _showWatchAdDialog();
  }

  Future<bool> _showWatchAdDialog() async {
    final l10n = AppLocalizations.of(context);
    final gps = GameProgressService.instance;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.play_circle_outline_rounded,
                color: AppTheme.policeBlue, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(l10n.watchAdToPlay,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        content: Text(
          l10n.watchAdToPlayBody,
          style: TextStyle(color: Colors.grey.shade400, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.watchAdLater,
                style: TextStyle(color: Colors.grey.shade500)),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.ondemand_video_rounded, size: 18),
            label: Text(l10n.watchAdButton),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.policeBlue,
            ),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return false;

    final completer = Completer<bool>();

    await AdService.instance.showRewardedAd(
      onUserEarnedReward: (_) async {
        await gps.earnCreditFromAd();
        await gps.consumePlayCredit();
        if (mounted) {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.creditEarned),
              backgroundColor: AppTheme.successGreen,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        completer.complete(true);
      },
      onAdNotReady: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.adNotReady),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        completer.complete(false);
      },
    );

    return completer.future;
  }

  Future<void> _generateNewCase() async {
    if (_isGenerating || !_hasApiKey) return;
    if (!await _checkAndConsumeCredit()) return;
    if (!mounted) return;

    final languageCode = Localizations.localeOf(context).languageCode;

    setState(() {
      _isGenerating = true;
      _generateError = null;
    });

    try {
      final character = await ScenarioGeneratorService.instance
          .generateScenario(languageCode: languageCode);

      if (!mounted) return;

      _startGeneratedGame(character);
    } catch (e) {
      if (mounted) {
        setState(() {
          _generateError = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  void _startGeneratedGame(SuspectCharacter character) {
    if (_isNavigating) return;
    _isNavigating = true;
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => _GeneratedCaseFileScreen(character: character),
          ),
        )
        .then((_) {
      _isNavigating = false;
      if (mounted) _loadProgress();
    });
  }

  Future<void> _generateDuoCase() async {
    if (_isGeneratingDuo || !_hasApiKey) return;
    if (!await _checkAndConsumeCredit()) return;
    if (!mounted) return;

    final languageCode = Localizations.localeOf(context).languageCode;

    setState(() {
      _isGeneratingDuo = true;
      _generateDuoError = null;
    });

    try {
      final duoCase = await DuoScenarioGeneratorService.instance
          .generateScenario(languageCode: languageCode);

      if (!mounted) return;
      _startDuoCase(duoCase);
    } catch (e) {
      if (mounted) {
        setState(() => _generateDuoError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingDuo = false);
      }
    }
  }

  void _startDuoCase(DuoCase duoCase) {
    if (_isNavigating) return;
    _isNavigating = true;
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => DuoCaseFileScreen(duoCase: duoCase),
          ),
        )
        .then((_) {
      _isNavigating = false;
      if (mounted) {
        setState(() => _loadProgress());
      }
    });
  }

  Future<void> _startClassicGame(SuspectCharacter character) async {
    if (_isNavigating) return;
    if (!await _checkAndConsumeCredit()) return;
    if (!mounted) return;
    _isNavigating = true;
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => CaseFileScreen(character: character),
          ),
        )
        .then((_) {
      _isNavigating = false;
      if (mounted) {
        setState(() => _loadProgress());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),

            // Çevrimdışı uyarısı
            NoInternetBanner(onRetry: () => setState(() {})),

            // Banner reklam
            const BannerAdWidget(),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  // Kayıtlı oyun devam kartları
                  if (_hasSavedSolo)
                    _buildContinueCard(
                      l10n: l10n,
                      title: l10n.continueSoloGame,
                      subtitle: l10n.continueSoloSubtitle,
                      icon: Icons.person_search_rounded,
                      color: AppTheme.policeBlue,
                      onContinue: _resumeSoloGame,
                      onDiscard: () async {
                        await GameSaveService.instance.deleteSoloGame();
                        if (mounted) setState(() => _hasSavedSolo = false);
                      },
                    ),
                  if (_hasSavedDuo)
                    _buildContinueCard(
                      l10n: l10n,
                      title: l10n.continueDuoGame,
                      subtitle: l10n.continueDuoSubtitle,
                      icon: Icons.people_rounded,
                      color: Colors.deepPurple,
                      onContinue: _resumeDuoGame,
                      onDiscard: () async {
                        await GameSaveService.instance.deleteDuoGame();
                        if (mounted) setState(() => _hasSavedDuo = false);
                      },
                    ),
                  if (_hasSavedSolo || _hasSavedDuo)
                    const SizedBox(height: 12),

                  if (_hasApiKey) ...[
                    _buildGenerateButton(l10n),
                    const SizedBox(height: 20),
                  ],

                  // Klasik Vakalar başlığı
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Row(
                      children: [
                        Icon(Icons.folder_special_rounded,
                            size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          l10n.classicCases,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Klasik karakter listesi
                  ...SuspectCharacter.localizedCharacters(
                    Localizations.localeOf(context).languageCode,
                  ).map(
                    (character) => _CharacterCard(
                      character: character,
                      isCompleted: _completedIds.contains(character.id),
                      bestScore: GameProgressService.instance
                          .getBestScore(character.id),
                      onTap: () => _startClassicGame(character),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // İkili Sorgu başlığı
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Row(
                      children: [
                        Icon(Icons.people_rounded,
                            size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 6),
                        Text(
                          l10n.duoCases,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Duo vaka üret butonu
                  if (_hasApiKey) ...[
                    _buildGenerateDuoButton(l10n),
                    const SizedBox(height: 12),
                  ],

                  // Duo vaka listesi
                  ...DuoCase.localizedCases(
                    Localizations.localeOf(context).languageCode,
                  ).map(
                    (dc) => _DuoCaseCard(
                      duoCase: dc,
                      isCompleted: _completedIds.contains(dc.id),
                      bestScore:
                          GameProgressService.instance.getBestScore(dc.id),
                      onTap: () => _startDuoCase(dc),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateButton(AppLocalizations l10n) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isGenerating ? null : _generateNewCase,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.policeBlue.withValues(alpha: 0.15),
              AppTheme.stressOrange.withValues(alpha: 0.08),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.policeBlue.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.policeBlue.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.policeBlue, AppTheme.stressOrange],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _isGenerating
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.auto_awesome_rounded,
                          color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.generateNewCase,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isGenerating
                            ? l10n.generatingCase
                            : l10n.aiDrivenMystery,
                        style: TextStyle(
                          fontSize: 13,
                          color: _isGenerating
                              ? AppTheme.stressOrange
                              : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_isGenerating)
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: Colors.grey.shade600),
              ],
            ),
            if (_generateError != null) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.warningRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        size: 16, color: AppTheme.warningRed),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _generateError?.replaceFirst('Exception: ', '') ??
                            l10n.generateCaseError,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.warningRed),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: _generateNewCase,
                      child: Text(l10n.tryAgain,
                          style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildContinueCard({
    required AppLocalizations l10n,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onContinue,
    required VoidCallback onDiscard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onContinue,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.2),
                  AppTheme.successGreen.withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.successGreen.withValues(alpha: 0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, AppTheme.successGreen],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onDiscard,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  color: AppTheme.warningRed.withValues(alpha: 0.7),
                  tooltip: l10n.exitAbandon,
                ),
                Icon(Icons.play_arrow_rounded,
                    color: AppTheme.successGreen, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenerateDuoButton(AppLocalizations l10n) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isGeneratingDuo ? null : _generateDuoCase,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepPurple.withValues(alpha: 0.15),
                AppTheme.stressOrange.withValues(alpha: 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.deepPurple.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withValues(alpha: 0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.deepPurple, AppTheme.stressOrange],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: _isGeneratingDuo
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome_rounded,
                            color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.generateDuoCase,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isGeneratingDuo
                              ? l10n.generatingDuoCase
                              : l10n.aiDrivenDuoMystery,
                          style: TextStyle(
                            fontSize: 13,
                            color: _isGeneratingDuo
                                ? AppTheme.stressOrange
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!_isGeneratingDuo)
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 16, color: Colors.grey.shade600),
                ],
              ),
              if (_generateDuoError != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.warningRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          size: 16, color: AppTheme.warningRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _generateDuoError!.replaceFirst('Exception: ', ''),
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.warningRed),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: _generateDuoCase,
                        child: Text(l10n.tryAgain,
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.policeBlue, AppTheme.policeBlueDark],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.policeBlue.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.search, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).appTitle,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context).selectSuspect,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8B949E),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _showTutorial,
                icon: const Icon(Icons.help_outline_rounded, size: 22),
                color: Colors.grey.shade500,
                tooltip: AppLocalizations.of(context).tutorialTitle,
              ),
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
                icon: const Icon(Icons.settings_rounded, size: 22),
                color: Colors.grey.shade500,
                tooltip: AppLocalizations.of(context).settingsTitle,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.policeBlue.withValues(alpha: 0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dinamik üretilen senaryo için CaseFile ekranı.
/// Klasik CaseFileScreen'den farkı: startGame yerine startGameWithCharacter kullanır.
class _GeneratedCaseFileScreen extends ConsumerWidget {
  final SuspectCharacter character;

  const _GeneratedCaseFileScreen({required this.character});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CaseFileScreen(
      character: character,
      onStartGame: () {
        final languageCode = Localizations.localeOf(context).languageCode;
        ref.read(gameNotifierProvider.notifier).startGameWithCharacter(
              character,
              languageCode: languageCode,
            );

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const InterrogationScreen(),
          ),
        );
      },
    );
  }
}

// ─── Karakter Kartı Widget'ı ───

class _CharacterCard extends StatelessWidget {
  final SuspectCharacter character;
  final VoidCallback onTap;
  final bool isCompleted;
  final int bestScore;

  const _CharacterCard({
    required this.character,
    required this.onTap,
    this.isCompleted = false,
    this.bestScore = 0,
  });

  Color _difficultyColor(int level) {
    return switch (level) {
      1 => AppTheme.successGreen,
      2 => const Color(0xFF81C784),
      3 => AppTheme.stressOrange,
      4 => const Color(0xFFEF5350),
      _ => AppTheme.warningRed,
    };
  }

  String _difficultyLabel(BuildContext context, int level) {
    final l10n = AppLocalizations.of(context);
    return switch (level) {
      1 => l10n.difficultyEasy,
      2 => l10n.difficultyEasyMedium,
      3 => l10n.difficultyMedium,
      4 => l10n.difficultyHard,
      _ => l10n.difficultyVeryHard,
    };
  }

  @override
  Widget build(BuildContext context) {
    final diffColor = _difficultyColor(character.difficultyLevel);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF161B22), Color(0xFF1C2333)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF2D333B),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        diffColor.withValues(alpha: 0.15),
                        diffColor.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: diffColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      character.emoji,
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        character.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        character.storyTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.policeBlue.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        character.storySummary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ...List.generate(5, (i) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 2),
                              child: Icon(
                                i < character.difficultyLevel
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 16,
                                color: i < character.difficultyLevel
                                    ? diffColor
                                    : Colors.grey.shade700,
                              ),
                            );
                          }),
                          const SizedBox(width: 6),
                          Text(
                            _difficultyLabel(context, character.difficultyLevel),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: diffColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    if (isCompleted)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.successGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check,
                            size: 14, color: Colors.white),
                      )
                    else
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: Colors.grey.shade700,
                      ),
                    if (isCompleted && bestScore > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '$bestScore',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.successGreen.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DuoCaseCard extends StatelessWidget {
  final DuoCase duoCase;
  final VoidCallback onTap;
  final bool isCompleted;
  final int bestScore;

  const _DuoCaseCard({
    required this.duoCase,
    required this.onTap,
    this.isCompleted = false,
    this.bestScore = 0,
  });

  Color _difficultyColor(int level) {
    return switch (level) {
      1 => AppTheme.successGreen,
      2 => const Color(0xFF81C784),
      3 => AppTheme.stressOrange,
      4 => const Color(0xFFEF5350),
      _ => AppTheme.warningRed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final diffColor = _difficultyColor(duoCase.difficultyLevel);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF161B22),
                  AppTheme.policeBlue.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.policeBlue.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.policeBlue.withValues(alpha: 0.2),
                            AppTheme.stressOrange.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.people_rounded,
                          color: AppTheme.policeBlue, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            duoCase.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.duoModeTag,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.policeBlue.withValues(alpha: 0.8),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isCompleted)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.successGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check,
                            size: 14, color: Colors.white),
                      )
                    else
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: Colors.grey.shade700),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  duoCase.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('${duoCase.suspect1.emoji} ${duoCase.suspect2.emoji}',
                        style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text('+ ${duoCase.witness.emoji} ${l10n.duoWitness}',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600)),
                    const Spacer(),
                    ...List.generate(5, (i) {
                      return Icon(
                        i < duoCase.difficultyLevel
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 14,
                        color: i < duoCase.difficultyLevel
                            ? diffColor
                            : Colors.grey.shade700,
                      );
                    }),
                    if (isCompleted && bestScore > 0) ...[
                      const SizedBox(width: 8),
                      Text('$bestScore',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.successGreen
                                  .withValues(alpha: 0.8))),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
