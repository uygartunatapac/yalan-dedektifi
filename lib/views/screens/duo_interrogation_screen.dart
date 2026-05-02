import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/duo_case.dart';
import '../../providers/duo_game_provider.dart';
import '../../services/ad_service.dart';
import '../../services/game_progress_service.dart';
import '../../services/game_save_service.dart';
import '../../services/sound_service.dart';
import '../widgets/accusation_dialog.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/evidence_bar.dart';
import '../widgets/evidence_presented_overlay.dart';
import '../widgets/hint_bubble.dart';
import '../widgets/room_switcher.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/stress_bar.dart';
import '../widgets/stress_vignette.dart';

class DuoInterrogationScreen extends ConsumerStatefulWidget {
  final DuoCase duoCase;
  const DuoInterrogationScreen({super.key, required this.duoCase});

  @override
  ConsumerState<DuoInterrogationScreen> createState() =>
      _DuoInterrogationScreenState();
}

class _DuoInterrogationScreenState
    extends ConsumerState<DuoInterrogationScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _soundService = SoundService.instance;
  final _adService = AdService.instance;
  int _lastTypewriterIndex = -1;
  String? _evidenceOverlayName;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _soundService.stopHeartbeat();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    if (ref.read(duoGameNotifierProvider).isLoading) return;
    ref.read(duoGameNotifierProvider.notifier).sendMessage(text);
    _messageController.clear();
    _scrollToBottom();
    _soundService.playMessageSent();
    SoundService.hapticMessageSent();
  }

  @override
  Widget build(BuildContext context) {
    final gs = ref.watch(duoGameNotifierProvider);
    final l10n = AppLocalizations.of(context);
    final isKbVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    final dc = widget.duoCase;

    ref.listen<DuoGameState>(duoGameNotifierProvider, (prev, next) {
      if (prev?.isLoading == true && !next.isLoading) {
        _scrollToBottom();
        if (!next.isWitnessRoom && next.activeMessages.isNotEmpty) {
          setState(
              () => _lastTypewriterIndex = next.activeMessages.length - 1);
        }
      }
      if (next.lastPresentedEvidenceName != null &&
          next.lastPresentedEvidenceName != prev?.lastPresentedEvidenceName) {
        setState(() => _evidenceOverlayName = next.lastPresentedEvidenceName);
      }
      if (next.lastHintMessage != null &&
          next.lastHintMessage != prev?.lastHintMessage) {
        _showHintDialog(next.lastHintMessage!);
      }
      if (prev != null && !prev.isAccusationMade && next.isAccusationMade) {
        if (next.isAccusationCorrect) {
          _soundService.playConfession();
          SoundService.hapticConfession();
        } else {
          _soundService.stopHeartbeat();
        }
        _saveProgress(next);
        GameSaveService.instance.deleteDuoGame();
      }
      if (prev != null && !prev.isGameOver && next.isGameOver) {
        _soundService.stopHeartbeat();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            AccusationDialog.show(context,
                duoCase: dc,
                onAccuse: (id) => ref
                    .read(duoGameNotifierProvider.notifier)
                    .makeAccusation(id));
          }
        });
      }
      if (!next.isWitnessRoom && prev?.activeStress != next.activeStress) {
        _soundService.updateHeartbeatForStress(next.activeStress);
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showExitDialog();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
            onPressed: _showExitDialog,
          ),
          title: Text(dc.title, style: const TextStyle(fontSize: 16)),
          actions: [
            _buildTurnCounter(gs, l10n),
            if (!gs.isAccusationMade && !gs.isGameOver)
              IconButton(
                icon: const Icon(Icons.gavel_rounded, size: 22),
                color: AppTheme.warningRed,
                tooltip: l10n.duoAccuseButton,
                onPressed: () => AccusationDialog.show(context,
                    duoCase: dc,
                    onAccuse: (id) => ref
                        .read(duoGameNotifierProvider.notifier)
                        .makeAccusation(id)),
              ),
            _buildHintButton(gs),
          ],
        ),
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  RoomSwitcher(
                    activeIndex: gs.activeRoom,
                    onTap: (i) {
                      ref
                          .read(duoGameNotifierProvider.notifier)
                          .switchRoom(i);
                      setState(() => _lastTypewriterIndex = -1);
                      _scrollToBottom();
                    },
                    tabs: [
                      RoomTab(
                          emoji: dc.suspect1.emoji,
                          label: dc.suspect1.name,
                          stress: gs.s1Stress),
                      RoomTab(
                          emoji: dc.suspect2.emoji,
                          label: dc.suspect2.name,
                          stress: gs.s2Stress),
                      RoomTab(
                          emoji: dc.witness.emoji,
                          label: dc.witness.name),
                    ],
                  ),
                  if (!gs.isWitnessRoom)
                    StressBar(
                        stressLevel: gs.activeStress,
                        isFlashing: gs.stressFlash),
                  if (gs.isWitnessRoom) _buildWitnessInfo(gs, l10n),
                  Expanded(
                    child: gs.isWitnessRoom
                        ? _buildWitnessChat(gs, l10n)
                        : _buildSuspectChat(gs),
                  ),
                  if (!gs.isWitnessRoom &&
                      !gs.isAccusationMade &&
                      !gs.isGameOver &&
                      !isKbVisible)
                    EvidenceBar(
                      evidenceList: dc.sharedEvidence,
                      usedEvidenceIds: gs.activeRoom == 0
                          ? gs.s1UsedEvidence
                          : gs.s2UsedEvidence,
                      isLoading: gs.isLoading,
                      onEvidenceTap: (e) {
                        ref
                            .read(duoGameNotifierProvider.notifier)
                            .presentEvidence(e);
                        _scrollToBottom();
                        _soundService.playMessageSent();
                        SoundService.hapticMessageSent();
                      },
                    ),
                  if (MediaQuery.of(context).viewInsets.bottom == 0)
                    const BannerAdWidget(),
                  if (!gs.isAccusationMade && !gs.isGameOver)
                    _buildInputArea(gs, l10n),
                ],
              ),
            ),
            if (!gs.isWitnessRoom)
              Positioned.fill(
                  child: StressVignette(stressLevel: gs.activeStress)),
            if (_evidenceOverlayName != null)
              EvidencePresentedOverlay(
                key: ValueKey(_evidenceOverlayName),
                evidenceName: _evidenceOverlayName!,
                onDismissed: () {
                  if (mounted) {
                    setState(() => _evidenceOverlayName = null);
                    ref
                        .read(duoGameNotifierProvider.notifier)
                        .clearEvidenceEffect();
                  }
                },
              ),
            if (gs.isAccusationMade) _buildResultOverlay(gs, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildSuspectChat(DuoGameState gs) {
    final msgs = gs.activeMessages;
    final uMsgs = gs.activeUserMessages;
    if (msgs.isEmpty && uMsgs.isEmpty) {
      return Center(
        child: Text(AppLocalizations.of(context).startInterrogation,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
      );
    }
    final items = <_CI>[];
    for (var i = 0; i < uMsgs.length; i++) {
      items.add(_CI(uMsgs[i], true, null));
      if (i < msgs.length) items.add(_CI(msgs[i].message, false, i));
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (_, idx) {
        final it = items[idx];
        final isLast = !it.isUser && it.idx == _lastTypewriterIndex;
        String? cs;
        if (!it.isUser &&
            it.idx != null &&
            gs.activeCheckedIndices.contains(it.idx!)) {
          cs = gs.activeLieFlags[it.idx!] ? 'lie' : 'truth';
        }
        return ChatBubble(
          message: it.text,
          isUser: it.isUser,
          useTypewriter: isLast,
          checkStatus: cs,
          onTypewriterCompleted: isLast
              ? () {
                  setState(() => _lastTypewriterIndex = -1);
                  _scrollToBottom();
                }
              : null,
          onLongPress: it.isUser ? null : () => _showCatchLieDialog(it.idx!),
        );
      },
    );
  }

  Widget _buildWitnessChat(DuoGameState gs, AppLocalizations l10n) {
    if (gs.wMessages.isEmpty && gs.wUserMessages.isEmpty) {
      return Center(
        child: Text(l10n.duoWitnessPrompt,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
      );
    }
    final items = <_CI>[];
    for (var i = 0; i < gs.wUserMessages.length; i++) {
      items.add(_CI(gs.wUserMessages[i], true, null));
      if (i < gs.wMessages.length) {
        items.add(_CI(gs.wMessages[i], false, null));
      }
    }
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (_, idx) {
        final it = items[idx];
        return ChatBubble(message: it.text, isUser: it.isUser);
      },
    );
  }

  Widget _buildWitnessInfo(DuoGameState gs, AppLocalizations l10n) {
    final rem = gs.wMaxQuestions - gs.wQuestionsUsed;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(children: [
        Icon(Icons.record_voice_over_rounded,
            size: 16, color: AppTheme.policeBlue.withValues(alpha: 0.7)),
        const SizedBox(width: 8),
        Text(l10n.duoWitnessQuestionsLeft(rem),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: rem <= 1 ? AppTheme.warningRed : Colors.grey.shade500)),
      ]),
    );
  }

  void _showCatchLieDialog(int mi) {
    final gs = ref.read(duoGameNotifierProvider);
    if (gs.isAccusationMade) return;
    if (gs.activeCheckedIndices.contains(mi)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context).alreadyCheckedBody),
        backgroundColor: const Color(0xFF1C2333),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    final isLie = gs.activeLieFlags[mi];
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Icon(isLie ? Icons.gps_fixed : Icons.gps_not_fixed,
              color: isLie ? AppTheme.successGreen : AppTheme.warningRed),
          const SizedBox(width: 8),
          Expanded(child: Text(isLie ? l10n.lieCaught : l10n.wrongAccusation)),
        ]),
        content: Text(isLie ? l10n.lieCaughtBody : l10n.wrongAccusationBody),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(duoGameNotifierProvider.notifier).checkLie(mi);
              if (isLie) {
                _soundService.playLieCaught();
                SoundService.hapticLieCaught();
              } else {
                _soundService.playWrongAccusation();
                SoundService.hapticWrongAccusation();
              }
            },
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Widget _buildTurnCounter(DuoGameState gs, AppLocalizations l10n) {
    final rem = gs.maxTurns - gs.turnsUsed;
    final low = rem <= 5;
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: low
                ? AppTheme.warningRed.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: low
                    ? AppTheme.warningRed.withValues(alpha: 0.3)
                    : Colors.grey.shade800),
          ),
          child: Text(l10n.turnsRemaining(rem),
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: low ? AppTheme.warningRed : Colors.grey.shade400)),
        ),
      ),
    );
  }

  Widget _buildHintButton(DuoGameState gs) {
    final l10n = AppLocalizations.of(context);
    return Stack(children: [
      IconButton(
        icon: gs.isHintLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppTheme.stressOrange))
            : const Icon(Icons.lightbulb_rounded, size: 22),
        color:
            gs.hintCount > 0 ? AppTheme.stressOrange : Colors.grey.shade600,
        onPressed: gs.isHintLoading || gs.isAccusationMade
            ? null
            : () {
                if (gs.hintCount > 0) {
                  ref.read(duoGameNotifierProvider.notifier).useHint();
                } else {
                  _showWatchAdDialog(l10n);
                }
              },
      ),
      if (gs.hintCount > 0 && !gs.isHintLoading)
        Positioned(
          right: 4,
          top: 4,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
                color: AppTheme.stressOrange, shape: BoxShape.circle),
            child: Text('${gs.hintCount}',
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          ),
        ),
    ]);
  }

  void _showWatchAdDialog(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.hintOutTitle),
        content: Text(l10n.hintOutBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.noThanks)),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _adService.showRewardedAd(
                onUserEarnedReward: (_) =>
                    ref.read(duoGameNotifierProvider.notifier).addHintFromAd(),
                onAdNotReady: () {
                  if (mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.adNotReady)));
                  }
                },
              );
            },
            child: Text(l10n.watchAd),
          ),
        ],
      ),
    );
  }

  void _showHintDialog(String msg) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => HintBubble(
        message: msg,
        onDismiss: () {
          Navigator.of(ctx).pop();
          ref.read(duoGameNotifierProvider.notifier).clearHintMessage();
        },
      ),
    );
  }

  Widget _buildResultOverlay(DuoGameState gs, AppLocalizations l10n) {
    final correct = gs.isAccusationCorrect;
    final guilty = widget.duoCase.guiltySuspect;
    final score = correct
        ? GameProgressService.calculateScore(
            difficultyLevel: widget.duoCase.difficultyLevel,
            liesCaught: gs.totalLiesCaught,
            wrongAccusations: gs.totalWrongAccusations,
            evidenceUsed: gs.totalEvidencePresented,
            turnsUsed: gs.turnsUsed,
            confessed: true)
        : 0;
    final rank = GameProgressService.getRank(score);

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 72,
                color:
                    correct ? AppTheme.successGreen : AppTheme.warningRed),
            const SizedBox(height: 16),
            Text(
                correct
                    ? l10n.duoCorrectAccusation
                    : l10n.duoWrongAccusation,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: correct
                        ? AppTheme.successGreen
                        : AppTheme.warningRed)),
            const SizedBox(height: 12),
            Text(correct ? l10n.duoCorrectBody : l10n.duoWrongBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14, color: Colors.grey.shade400, height: 1.5)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF2D333B)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(guilty.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.duoRealCulprit,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w600)),
                      Text(guilty.name,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                    ]),
              ]),
            ),
            if (correct) ...[
              const SizedBox(height: 20),
              Text('${l10n.scoreLabel}: $score',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.stressOrange)),
              Text(
                  '${l10n.rankLabel}: ${_rn(rank, l10n)}',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade400)),
            ],
            const SizedBox(height: 24),
            _sr(l10n.liesCaught, '${gs.totalLiesCaught}'),
            _sr(l10n.wrongAccusations, '${gs.totalWrongAccusations}'),
            _sr(l10n.evidenceUsed, '${gs.totalEvidencePresented}'),
            _sr(l10n.turnsLabel, '${gs.turnsUsed}'),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(duoGameNotifierProvider.notifier).resetGame();
                  _soundService.stopHeartbeat();
                  if (context.mounted) Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.policeBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14))),
                child: Text(l10n.backToMenu,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _sr(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l,
                  style:
                      TextStyle(fontSize: 13, color: Colors.grey.shade500)),
              Text(v,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ]),
      );

  String _rn(String r, AppLocalizations l) => switch (r) {
        'legend' => l.rankLegend,
        'chief' => l.rankChief,
        'senior' => l.rankSenior,
        'detective' => l.rankDetective,
        _ => l.rankRookie,
      };

  Widget _buildInputArea(DuoGameState gs, AppLocalizations l10n) {
    final wDone =
        gs.isWitnessRoom && gs.wQuestionsUsed >= gs.wMaxQuestions;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
            top: BorderSide(
                color: AppTheme.policeBlue.withValues(alpha: 0.15))),
      ),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _messageController,
            enabled: !gs.isLoading && !wDone,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendMessage(),
            style: const TextStyle(color: Colors.white, fontSize: 15),
            cursorColor: AppTheme.policeBlue,
            decoration: InputDecoration(
              hintText: wDone
                  ? l10n.duoWitnessExhausted
                  : gs.isLoading
                      ? l10n.suspectThinking
                      : l10n.typeYourQuestion,
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: gs.isLoading
              ? Container(
                  key: const ValueKey('l'),
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      shape: BoxShape.circle),
                  child: const CircularProgressIndicator(
                      strokeWidth: 2.5, color: AppTheme.policeBlue))
              : IconButton.filled(
                  key: const ValueKey('s'),
                  onPressed: wDone ? null : _sendMessage,
                  icon: const Icon(Icons.send_rounded, size: 20),
                  style: IconButton.styleFrom(
                      backgroundColor: AppTheme.policeBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(48, 48))),
        ),
      ]),
    );
  }

  Future<void> _saveAndExitDuo() async {
    final notifier = ref.read(duoGameNotifierProvider.notifier);
    final gs = ref.read(duoGameNotifierProvider);

    if (notifier.s1Service != null &&
        notifier.s2Service != null &&
        notifier.witnessService != null &&
        notifier.s1Engine != null &&
        notifier.s2Engine != null) {
      try {
        await GameSaveService.instance.saveDuoGame(
          duoCase: widget.duoCase,
          gameState: gs,
          s1ChatHistory: notifier.s1Service!.serializedHistory,
          s2ChatHistory: notifier.s2Service!.serializedHistory,
          wChatHistory: notifier.witnessService!.serializedHistory,
          s1EngineMessageCount: notifier.s1Engine!.messageCount,
          s2EngineMessageCount: notifier.s2Engine!.messageCount,
        );
      } catch (_) {}
    }

    notifier.resetGame();
    _soundService.stopHeartbeat();
    if (mounted) Navigator.of(context).pop();
  }

  void _abandonAndExitDuo() async {
    await GameSaveService.instance.deleteDuoGame();
    ref.read(duoGameNotifierProvider.notifier).resetGame();
    _soundService.stopHeartbeat();
    if (mounted) Navigator.of(context).pop();
  }

  void _showExitDialog() {
    final l10n = AppLocalizations.of(context);
    final gs = ref.read(duoGameNotifierProvider);
    final isFinished = gs.isAccusationMade || gs.isGameOver;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.exit_to_app_rounded, color: AppTheme.warningRed),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.exitConfirmTitle)),
          ],
        ),
        content: Text(isFinished
            ? l10n.exitConfirmBody
            : l10n.exitSaveOrAbandon),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.exitConfirmStay)),
          if (!isFinished)
            OutlinedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _abandonAndExitDuo();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.warningRed,
                side: const BorderSide(color: AppTheme.warningRed),
              ),
              child: Text(l10n.exitAbandon),
            ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (isFinished) {
                _abandonAndExitDuo();
              } else {
                _saveAndExitDuo();
              }
            },
            icon: Icon(isFinished
                ? Icons.exit_to_app_rounded
                : Icons.save_rounded,
                size: 18),
            style: ElevatedButton.styleFrom(
                backgroundColor:
                    isFinished ? AppTheme.warningRed : AppTheme.policeBlue,
                foregroundColor: Colors.white),
            label: Text(isFinished
                ? l10n.exitConfirmLeave
                : l10n.exitSaveAndLeave),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProgress(DuoGameState gs) async {
    try {
      final p = GameProgressService.instance;
      await p.init();
      await p.incrementGamesPlayed();
      if (gs.isAccusationCorrect && gs.duoCaseId != null) {
        await p.markCharacterCompleted(gs.duoCaseId!);
        final s = GameProgressService.calculateScore(
            difficultyLevel: widget.duoCase.difficultyLevel,
            liesCaught: gs.totalLiesCaught,
            wrongAccusations: gs.totalWrongAccusations,
            evidenceUsed: gs.totalEvidencePresented,
            turnsUsed: gs.turnsUsed,
            confessed: true);
        await p.saveBestScore(gs.duoCaseId!, s);
      }
    } catch (_) {}
  }
}

class _CI {
  final String text;
  final bool isUser;
  final int? idx;
  _CI(this.text, this.isUser, this.idx);
}
