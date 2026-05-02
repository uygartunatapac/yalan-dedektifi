import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/game_progress_service.dart';
import '../../services/review_service.dart';

class ConfessionDialog extends StatefulWidget {
  final VoidCallback onRestart;
  final VoidCallback onBackToMenu;
  final int liesCaught;
  final int wrongAccusations;
  final int evidenceUsed;
  final int turnsUsed;
  final int difficultyLevel;
  final String? secretTruth;
  final bool isGameOver;

  const ConfessionDialog({
    super.key,
    required this.onRestart,
    required this.onBackToMenu,
    this.liesCaught = 0,
    this.wrongAccusations = 0,
    this.evidenceUsed = 0,
    this.turnsUsed = 0,
    this.difficultyLevel = 1,
    this.secretTruth,
    this.isGameOver = false,
  });

  @override
  State<ConfessionDialog> createState() => _ConfessionDialogState();
}

class _ConfessionDialogState extends State<ConfessionDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    _controller.forward();
    ReviewService.instance.trackGameCompleted();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _score => GameProgressService.calculateScore(
        difficultyLevel: widget.difficultyLevel,
        liesCaught: widget.liesCaught,
        wrongAccusations: widget.wrongAccusations,
        evidenceUsed: widget.evidenceUsed,
        turnsUsed: widget.turnsUsed,
        confessed: !widget.isGameOver,
      );

  String _rankLabel(AppLocalizations l10n) {
    final rank = GameProgressService.getRank(_score);
    return switch (rank) {
      'legend' => l10n.rankLegend,
      'chief' => l10n.rankChief,
      'senior' => l10n.rankSenior,
      'detective' => l10n.rankDetective,
      _ => l10n.rankRookie,
    };
  }

  String _rankEmoji() {
    final rank = GameProgressService.getRank(_score);
    return switch (rank) {
      'legend' => '🏆',
      'chief' => '⭐',
      'senior' => '🔰',
      'detective' => '🔍',
      _ => '📋',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final isSuccess = !widget.isGameOver;
    final accentColor = isSuccess ? AppTheme.warningRed : AppTheme.stressOrange;

    return Semantics(
      label: isSuccess ? l10n.confessionTitle : l10n.gameOverTitle,
      liveRegion: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            color: Colors.black.withValues(
                alpha: reduceMotion ? 0.85 : _fadeAnimation.value * 0.85),
            child: Center(
              child: Transform.scale(
                scale: reduceMotion ? 1.0 : _scaleAnimation.value,
                child: child,
              ),
            ),
          );
        },
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            constraints: const BoxConstraints(maxHeight: 560),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: isSuccess
                            ? [AppTheme.warningRed, AppTheme.warningRedDark]
                            : [AppTheme.stressOrange, const Color(0xFFE65100)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.4),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      isSuccess ? Icons.gavel_rounded : Icons.directions_run_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(
                    isSuccess ? l10n.confessionTitle : l10n.gameOverTitle,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: accentColor,
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),

                  // Body text
                  Text(
                    isSuccess ? l10n.confessionBody : l10n.gameOverBody,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade300,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),

                  // Secret Truth (if available and success)
                  if (isSuccess && widget.secretTruth != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.policeBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.policeBlue.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.visibility_rounded,
                                  color: AppTheme.policeBlue, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                l10n.truthRevealedTitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.policeBlue,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.secretTruth!,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade300,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Stats row
                  _buildStatsRow(l10n),
                  const SizedBox(height: 14),

                  // Score + Rank
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: (isSuccess
                              ? AppTheme.successGreen
                              : Colors.grey)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isSuccess
                                ? AppTheme.successGreen
                                : Colors.grey)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text(
                              l10n.scoreLabel,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade500,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$_score',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: isSuccess
                                    ? AppTheme.successGreen
                                    : Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey.shade700,
                        ),
                        Column(
                          children: [
                            Text(
                              l10n.rankLabel,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade500,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_rankEmoji()} ${_rankLabel(l10n)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSuccess
                                    ? AppTheme.successGreen
                                    : Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Share button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _shareResult(l10n),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: Text(l10n.shareResult,
                          style: const TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.policeBlue,
                        side: const BorderSide(color: AppTheme.policeBlue),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.onBackToMenu,
                          icon: const Icon(Icons.home_rounded, size: 18),
                          label: Text(l10n.backToMenu,
                              style: const TextStyle(fontSize: 13)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.grey.shade400,
                            side: BorderSide(color: Colors.grey.shade700),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.onRestart,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(l10n.newGame,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.policeBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _shareResult(AppLocalizations l10n) {
    final isTr = l10n.localeName == 'tr';
    final rankText = _rankLabel(l10n);
    final isSuccess = !widget.isGameOver;

    final text = isTr
        ? '${isSuccess ? "Vakayı ${widget.turnsUsed} turda çözdüm!" : "Şüpheli kaçtı..."}\n'
            '${_rankEmoji()} Rütbe: $rankText | Puan: $_score\n'
            'Yakalanan yalan: ${widget.liesCaught} | Kanıt: ${widget.evidenceUsed}\n\n'
            'Yalan Dedektifi - Yapay Zeka Destekli Dedektif Oyunu'
        : '${isSuccess ? "Solved the case in ${widget.turnsUsed} turns!" : "The suspect escaped..."}\n'
            '${_rankEmoji()} Rank: $rankText | Score: $_score\n'
            'Lies caught: ${widget.liesCaught} | Evidence: ${widget.evidenceUsed}\n\n'
            'Lie Detector - AI-Powered Detective Game';

    SharePlus.instance.share(ShareParams(text: text));
  }

  Widget _buildStatsRow(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _statItem(
          icon: Icons.gps_fixed,
          color: AppTheme.successGreen,
          value: widget.liesCaught.toString(),
          label: l10n.liesCaught,
        ),
        _statItem(
          icon: Icons.gps_not_fixed,
          color: AppTheme.warningRed,
          value: widget.wrongAccusations.toString(),
          label: l10n.wrongAccusations,
        ),
        _statItem(
          icon: Icons.inventory_2_outlined,
          color: AppTheme.stressOrange,
          value: widget.evidenceUsed.toString(),
          label: l10n.evidenceUsed,
        ),
        _statItem(
          icon: Icons.chat_rounded,
          color: AppTheme.policeBlue,
          value: widget.turnsUsed.toString(),
          label: l10n.turnsLabel,
        ),
      ],
    );
  }

  Widget _statItem({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Semantics(
      label: '$label: $value',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
