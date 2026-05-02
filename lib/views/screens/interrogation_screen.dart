import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/game_provider.dart';
import '../../services/ad_service.dart';
import '../../services/sound_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/confession_dialog.dart';
import '../widgets/evidence_bar.dart';
import '../widgets/evidence_presented_overlay.dart';
import '../widgets/hint_bubble.dart';
import '../widgets/report_content_sheet.dart';
import '../widgets/stress_bar.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/stress_vignette.dart';
import '../../models/suspect_character.dart';
import '../../services/game_progress_service.dart';
import '../../services/game_save_service.dart';

class InterrogationScreen extends ConsumerStatefulWidget {
  const InterrogationScreen({super.key});

  @override
  ConsumerState<InterrogationScreen> createState() =>
      _InterrogationScreenState();
}

class _InterrogationScreenState extends ConsumerState<InterrogationScreen>
    with SingleTickerProviderStateMixin {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  late final AnimationController _shakeController;

  /// Son eklenen şüpheli mesajının index'i — daktilo efekti için
  int _lastTypewriterIndex = -1;

  /// U1: Tutorial gösterildi mi?
  bool _tutorialShown = false;

  /// U2: Son nervous trigger'ını takip et
  String? _lastTriggeredExpression;

  /// Kanıt sunulma efekti
  String? _evidenceOverlayName;

  /// SoundService referansı
  final _soundService = SoundService.instance;

  /// AdService referansı
  final _adService = AdService.instance;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    // Ses servisini başlat
    _soundService.init();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _shakeController.dispose();
    _soundService.stopHeartbeat();
    super.dispose();
  }

  /// Mesaj listesini en aşağı kaydırır
  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    if (ref.read(gameNotifierProvider).isLoading) return;

    ref.read(gameNotifierProvider.notifier).sendMessage(text);
    _messageController.clear();
    _scrollToBottom();

    // Mesaj gönderme sesi + hafif titreşim
    _soundService.playMessageSent();
    SoundService.hapticMessageSent();
  }

  void _showCatchLieDialog(int messageIndex) {
    final gameState = ref.read(gameNotifierProvider);
    if (gameState.isConfessed) return;
    if (messageIndex >= gameState.messageLieFlags.length) return;

    // S1 FIX: Zaten kontrol edilen mesaj
    if (gameState.checkedMessageIndices.contains(messageIndex)) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.alreadyCheckedBody),
          backgroundColor: const Color(0xFF1C2333),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final isLie = gameState.messageLieFlags[messageIndex];

    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isLie ? Icons.gps_fixed : Icons.gps_not_fixed,
              color: isLie
                  ? AppTheme.successGreen
                  : AppTheme.warningRed,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isLie ? l10n.lieCaught : l10n.wrongAccusation,
              ),
            ),
          ],
        ),
        content: Text(
          isLie ? l10n.lieCaughtBody : l10n.wrongAccusationBody,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(gameNotifierProvider.notifier).checkLie(messageIndex);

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

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    // Şüpheli yanıt verdikten sonra kaydır + kalp atışını güncelle
    ref.listen<GameState>(gameNotifierProvider, (prev, next) {
      if (prev?.isLoading == true && !next.isLoading) {
        _scrollToBottom();

        // Yeni şüpheli mesajı için daktilo index'ini güncelle
        if (next.messages.isNotEmpty) {
          setState(() {
            _lastTypewriterIndex = next.messages.length - 1;
          });
        }

        // U1: İlk şüpheli mesajından sonra tutorial göster
        if (!_tutorialShown && next.messages.length == 1) {
          _tutorialShown = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.touch_app_rounded,
                          color: AppTheme.stressOrange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).catchLieTutorial,
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: const Color(0xFF1C2333),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          });
        }
      }

      // U2 FIX: Shake animasyonunu sadece expression değiştiğinde tetikle
      if (next.lastExpression?.toLowerCase() == 'nervous' &&
          next.lastExpression != _lastTriggeredExpression) {
        _lastTriggeredExpression = next.lastExpression;
        _shakeController.forward(from: 0);
      } else if (next.lastExpression != 'nervous') {
        _lastTriggeredExpression = next.lastExpression;
      }

      // 🔊 Stres seviyesi değiştiğinde kalp atışını güncelle
      if (prev?.currentStressLevel != next.currentStressLevel) {
        _soundService.updateHeartbeatForStress(next.currentStressLevel);
      }

      // İtiraf anı
      if (prev != null && !prev.isConfessed && next.isConfessed) {
        _soundService.playConfession();
        SoundService.hapticConfession();
        _saveGameProgress(next, confessed: true);
        GameSaveService.instance.deleteSoloGame();
      }

      // Game over (tur bitti)
      if (prev != null && !prev.isGameOver && next.isGameOver) {
        _soundService.stopHeartbeat();
        _saveGameProgress(next, confessed: false);
        GameSaveService.instance.deleteSoloGame();
      }

      // 📎 Kanıt sunulma efekti
      if (next.lastPresentedEvidenceName != null &&
          next.lastPresentedEvidenceName != prev?.lastPresentedEvidenceName) {
        setState(() {
          _evidenceOverlayName = next.lastPresentedEvidenceName;
        });
      }

      // 💡 İpucu mesajı geldiğinde göster
      if (next.lastHintMessage != null &&
          next.lastHintMessage != prev?.lastHintMessage) {
        _showHintDialog(next.lastHintMessage!);
      }
    });

    // Aktif karakter bilgisi — dinamik senaryoları da destekler
    final character =
        ref.read(gameNotifierProvider.notifier).selectedCharacter;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showExitConfirmDialog();
      },
      child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: _showExitConfirmDialog,
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(character?.emoji ?? '🔦',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                character?.name ?? AppLocalizations.of(context).interrogationRoom,
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        actions: [
          // Tur sayacı
          _buildTurnCounter(gameState),
          // İpucu butonu
          _buildHintButton(gameState),
          // Ses açma/kapama butonu
          IconButton(
            icon: Icon(
              _soundService.isMuted
                  ? Icons.volume_off_rounded
                  : Icons.volume_up_rounded,
              size: 20,
            ),
            onPressed: () {
              setState(() {
                _soundService.toggleMute();
              });
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppTheme.policeBlue.withValues(alpha: 0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // ─── Ana İçerik ───
          SafeArea(
            child: Column(
              children: [
                // ÜST: Stres Barı (yanıp sönme destekli)
                StressBar(
                  stressLevel: gameState.currentStressLevel,
                  isFlashing: gameState.stressFlash,
                ),

                // ORTA ÜST: Karakter Alanı (klavye açıkken gizlenir)
                if (!isKeyboardVisible)
                  _buildCharacterArea(gameState, colorScheme),

                // ORTA: Mesaj Geçmişi
                Expanded(
                  child: _buildMessageList(gameState),
                ),

                // ALT ÜST: Envanter Barı (klavye açıkken gizlenir)
                if (!gameState.isConfessed &&
                    !gameState.isGameOver &&
                    character != null &&
                    !isKeyboardVisible)
                  EvidenceBar(
                    evidenceList: character.availableEvidence,
                    usedEvidenceIds: gameState.usedEvidenceIds,
                    isLoading: gameState.isLoading,
                    onEvidenceTap: (evidence) {
                      ref
                          .read(gameNotifierProvider.notifier)
                          .presentEvidence(evidence);
                      _scrollToBottom();
                      _soundService.playMessageSent();
                      SoundService.hapticMessageSent();
                    },
                  ),

                // BANNER REKLAM
                if (!isKeyboardVisible) const BannerAdWidget(),

                // ALT: Mesaj Giriş Alanı
                if (!gameState.isConfessed && !gameState.isGameOver)
                  _buildInputArea(gameState, colorScheme),
              ],
            ),
          ),

          // ─── Dinamik Stres Vignette (kırmızı kenar parlaması) ───
          Positioned.fill(
            child: StressVignette(
              stressLevel: gameState.currentStressLevel,
            ),
          ),

          // ─── Kanıt Sunulma Efekti ───
          if (_evidenceOverlayName != null)
            EvidencePresentedOverlay(
              key: ValueKey(_evidenceOverlayName),
              evidenceName: _evidenceOverlayName!,
              onDismissed: () {
                if (mounted) {
                  setState(() {
                    _evidenceOverlayName = null;
                  });
                  ref.read(gameNotifierProvider.notifier).clearEvidenceEffect();
                }
              },
            ),

          // ─── İtiraf / Game Over Overlay ───
          if (gameState.isConfessed || gameState.isGameOver)
            _buildEndGameOverlay(gameState),
        ],
      ),
      ),
    );
  }

  Widget _buildTurnCounter(GameState gameState) {
    final remaining = gameState.maxTurns - gameState.turnsUsed;
    final isLow = remaining <= 5;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isLow
                ? AppTheme.warningRed.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isLow
                  ? AppTheme.warningRed.withValues(alpha: 0.3)
                  : Colors.grey.shade800,
            ),
          ),
          child: Text(
            l10n.turnsRemaining(remaining),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isLow ? AppTheme.warningRed : Colors.grey.shade400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEndGameOverlay(GameState gs) {
    final character =
        ref.read(gameNotifierProvider.notifier).selectedCharacter;
    final secretTruth = character?.secretTruth ??
        (gs.selectedCharacterId != null
            ? SuspectCharacter.getSecretTruth(
                gs.selectedCharacterId!, gs.languageCode)
            : null);

    return ConfessionDialog(
      liesCaught: gs.totalLiesCaught,
      wrongAccusations: gs.totalWrongAccusations,
      evidenceUsed: gs.totalEvidencePresented,
      turnsUsed: gs.turnsUsed,
      difficultyLevel: character?.difficultyLevel ?? 1,
      secretTruth: secretTruth,
      isGameOver: gs.isGameOver,
      onRestart: () {
        ref.read(gameNotifierProvider.notifier).resetGame();
        _soundService.stopHeartbeat();
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      onBackToMenu: () {
        ref.read(gameNotifierProvider.notifier).resetGame();
        _soundService.stopHeartbeat();
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
    );
  }

  /// Şüpheli karakter alanı
  Widget _buildCharacterArea(GameState gameState, ColorScheme colorScheme) {
    final expression = gameState.lastExpression ?? 'neutral';
    final isNervous = expression.toLowerCase() == 'nervous';
    final stressColor = gameState.currentStressLevel > 60
        ? AppTheme.warningRed
        : AppTheme.policeBlue;

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final dx = isNervous
            ? ((_shakeController.value * 8).round() % 2 == 0 ? 2.0 : -2.0) *
                (1 - _shakeController.value)
            : 0.0;

        return Transform.translate(
          offset: Offset(dx, 0),
          child: child,
        );
      },
      child: Container(
        height: 100,
        margin: const EdgeInsets.fromLTRB(16, 6, 16, 4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.navyBlack, Color(0xFF161B22), AppTheme.navyBlack],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: stressColor.withValues(alpha: 0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: stressColor.withValues(alpha: 0.08),
              blurRadius: 16,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Spotlight efekti
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.2,
                    colors: [
                      Colors.white.withValues(alpha: 0.04),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _expressionEmoji(expression),
                    style: const TextStyle(fontSize: 40),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _expressionLabel(expression),
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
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

  /// Mesaj geçmişi listesi
  Widget _buildMessageList(GameState gameState) {
    final totalMessages =
        gameState.userMessages.length + gameState.messages.length;

    if (totalMessages == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.record_voice_over_outlined,
              size: 48,
              color: AppTheme.policeBlue.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).startInterrogation,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    // Mesajları sıralı birleştir
    final items = <_ChatItem>[];
    for (var i = 0; i < gameState.userMessages.length; i++) {
      items.add(_ChatItem(
        text: gameState.userMessages[i],
        isUser: true,
        suspectIndex: null,
      ));
      if (i < gameState.messages.length) {
        items.add(_ChatItem(
          text: gameState.messages[i].message,
          isUser: false,
          suspectIndex: i,
        ));
      }
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      reverse: false,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        // Son şüpheli mesajına daktilo efekti uygula
        final isLastSuspectMessage =
            !item.isUser && item.suspectIndex == _lastTypewriterIndex;

        String? checkStatus;
        if (!item.isUser &&
            item.suspectIndex != null &&
            gameState.checkedMessageIndices.contains(item.suspectIndex!)) {
          checkStatus = gameState.messageLieFlags[item.suspectIndex!]
              ? 'lie'
              : 'truth';
        }

        return ChatBubble(
          message: item.text,
          isUser: item.isUser,
          useTypewriter: isLastSuspectMessage,
          checkStatus: checkStatus,
          onTypewriterCompleted: isLastSuspectMessage
              ? () {
                  setState(() {
                    _lastTypewriterIndex = -1;
                  });
                  _scrollToBottom();
                }
              : null,
          onLongPress: item.isUser
              ? null
              : () => _showCatchLieDialog(item.suspectIndex!),
          onReport: item.isUser
              ? null
              : () => ReportContentSheet.show(context, item.text),
        );
      },
    );
  }

  // ─── İpucu & Reklam Fonksiyonları ───

  /// AppBar'daki ipucu butonu
  Widget _buildHintButton(GameState gameState) {
    final hintCount = gameState.hintCount;
    final isLoading = gameState.isHintLoading;

    return Stack(
      children: [
        IconButton(
          icon: isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.stressOrange,
                  ),
                )
              : const Icon(Icons.lightbulb_rounded, size: 22),
          color: hintCount > 0 ? AppTheme.stressOrange : Colors.grey.shade600,
          onPressed: isLoading || gameState.isConfessed
              ? null
              : () => _onHintTapped(hintCount),
        ),
        // Hak sayısı badge'i
        if (hintCount > 0 && !isLoading)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppTheme.stressOrange,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                '$hintCount',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  /// İpucu butonuna basıldığında
  void _onHintTapped(int hintCount) {
    if (hintCount > 0) {
      // İpucu hakkı var — doğrudan kullan
      _showUseHintConfirmDialog();
    } else {
      // İpucu hakkı yok — reklam izlemeyi teklif et
      _showWatchAdDialog();
    }
  }

  /// İpucu kullanma onay dialogu
  void _showUseHintConfirmDialog() {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.lightbulb_rounded, color: AppTheme.stressOrange),
            const SizedBox(width: 8),
            Text(l10n.useHint),
          ],
        ),
        content: Text(
          l10n.useHintBody(ref.read(gameNotifierProvider).hintCount),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.giveUp),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(gameNotifierProvider.notifier).useHint();
              _soundService.playMessageSent();
              SoundService.hapticMessageSent();
            },
            icon: const Icon(Icons.lightbulb_rounded, size: 18),
            label: Text(l10n.useHintAction),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.stressOrange,
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  /// Reklam izleme teklifi dialogu
  void _showWatchAdDialog() {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.movie_rounded, color: AppTheme.policeBlue),
            const SizedBox(width: 8),
            Text(l10n.hintOutTitle),
          ],
        ),
        content: Text(l10n.hintOutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.noThanks),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showRewardedAd();
            },
            icon: const Icon(Icons.play_circle_rounded, size: 18),
            label: Text(l10n.watchAd),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.policeBlue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Ödüllü reklamı gösterir ve ödül verir
  void _showRewardedAd() {
    final l10n = AppLocalizations.of(context);

    _adService.showRewardedAd(
      onUserEarnedReward: (amount) {
        // Reklam başarıyla izlendi — ipucu hakkı ver
        ref.read(gameNotifierProvider.notifier).addHintFromAd();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.lightbulb_rounded,
                      color: AppTheme.stressOrange),
                  const SizedBox(width: 8),
                  Text(l10n.hintEarned),
                ],
              ),
              backgroundColor: const Color(0xFF1C2333),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      onAdNotReady: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.adNotReady),
              backgroundColor: const Color(0xFF1C2333),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
    );
  }

  /// İpucu mesajını gösteren dialog
  void _showHintDialog(String hintMessage) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => HintBubble(
        message: hintMessage,
        onDismiss: () {
          Navigator.of(ctx).pop();
          ref.read(gameNotifierProvider.notifier).clearHintMessage();
        },
      ),
    );
  }

  Future<void> _saveGameProgress(GameState gs,
      {required bool confessed}) async {
    try {
      final progress = GameProgressService.instance;
      await progress.init();
      await progress.incrementGamesPlayed();
      if (confessed && gs.selectedCharacterId != null) {
        await progress.markCharacterCompleted(gs.selectedCharacterId!);
        final character =
            ref.read(gameNotifierProvider.notifier).selectedCharacter;
        final score = GameProgressService.calculateScore(
          difficultyLevel: character?.difficultyLevel ?? 1,
          liesCaught: gs.totalLiesCaught,
          wrongAccusations: gs.totalWrongAccusations,
          evidenceUsed: gs.totalEvidencePresented,
          turnsUsed: gs.turnsUsed,
          confessed: true,
        );
        await progress.saveBestScore(gs.selectedCharacterId!, score);
      }
    } catch (_) {}
  }

  Future<void> _saveAndExit() async {
    final notifier = ref.read(gameNotifierProvider.notifier);
    final character = notifier.selectedCharacter;
    final gs = ref.read(gameNotifierProvider);

    if (character != null &&
        notifier.geminiService != null &&
        notifier.gameEngine != null) {
      try {
        await GameSaveService.instance.saveSoloGame(
          character: character,
          gameState: gs,
          chatHistory: notifier.geminiService!.serializedHistory,
          engineMessageCount: notifier.gameEngine!.messageCount,
        );
      } catch (_) {}
    }

    notifier.resetGame();
    _soundService.stopHeartbeat();
    if (mounted) Navigator.of(context).pop();
  }

  void _showExitConfirmDialog() {
    final l10n = AppLocalizations.of(context);
    final gs = ref.read(gameNotifierProvider);
    final isFinished = gs.isConfessed || gs.isGameOver;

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
            child: Text(l10n.exitConfirmStay),
          ),
          if (!isFinished)
            OutlinedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _abandonAndExit();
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
                _abandonAndExit();
              } else {
                _saveAndExit();
              }
            },
            icon: Icon(isFinished
                ? Icons.exit_to_app_rounded
                : Icons.save_rounded,
                size: 18),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isFinished ? AppTheme.warningRed : AppTheme.policeBlue,
              foregroundColor: Colors.white,
            ),
            label: Text(isFinished
                ? l10n.exitConfirmLeave
                : l10n.exitSaveAndLeave),
          ),
        ],
      ),
    );
  }

  void _abandonAndExit() async {
    await GameSaveService.instance.deleteSoloGame();
    ref.read(gameNotifierProvider.notifier).resetGame();
    _soundService.stopHeartbeat();
    if (mounted) Navigator.of(context).pop();
  }

  /// Metin giriş alanı ve gönder butonu
  Widget _buildInputArea(GameState gameState, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: AppTheme.policeBlue.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              enabled: !gameState.isLoading,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              style: const TextStyle(color: Colors.white, fontSize: 15),
              cursorColor: AppTheme.policeBlue,
              decoration: InputDecoration(
                hintText: gameState.isLoading
                    ? AppLocalizations.of(context).suspectThinking
                    : AppLocalizations.of(context).typeYourQuestion,
                prefixIcon: Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: Colors.grey.shade700,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: gameState.isLoading
                ? Container(
                    key: const ValueKey('loading'),
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.policeBlue.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppTheme.policeBlue,
                    ),
                  )
                : IconButton.filled(
                    key: const ValueKey('send'),
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send_rounded, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.policeBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(48, 48),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  String _expressionEmoji(String expression) {
    return switch (expression.toLowerCase()) {
      'nervous' => '😰',
      'angry' => '😠',
      'calm' || 'neutral' => '😐',
      'scared' => '😨',
      'confident' => '😏',
      'sad' => '😢',
      'surprised' => '😲',
      _ => '🤨',
    };
  }

  String _expressionLabel(String expression) {
    final l10n = AppLocalizations.of(context);
    return switch (expression.toLowerCase()) {
      'nervous' => l10n.expressionNervous,
      'angry' => l10n.expressionAngry,
      'calm' || 'neutral' => l10n.expressionCalm,
      'scared' => l10n.expressionScared,
      'confident' => l10n.expressionConfident,
      'sad' => l10n.expressionSad,
      'surprised' => l10n.expressionSurprised,
      _ => l10n.expressionThoughtful,
    };
  }
}

/// Dahili yardımcı sınıf — chat öğelerini temsil eder
class _ChatItem {
  final String text;
  final bool isUser;
  final int? suspectIndex;

  _ChatItem({
    required this.text,
    required this.isUser,
    required this.suspectIndex,
  });
}
