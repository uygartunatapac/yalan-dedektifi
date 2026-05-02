import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';

class StressBar extends StatefulWidget {
  final int stressLevel;
  final bool isFlashing;

  const StressBar({
    super.key,
    required this.stressLevel,
    this.isFlashing = false,
  });

  @override
  State<StressBar> createState() => _StressBarState();
}

class _StressBarState extends State<StressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flashController;
  late final Animation<double> _flashAnimation;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _flashAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _flashController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(covariant StressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // isFlashing true olduğunda 3 kez yanıp sön
    if (widget.isFlashing && !oldWidget.isFlashing) {
      _runFlashSequence();
    }
  }

  Future<void> _runFlashSequence() async {
    for (var i = 0; i < 3; i++) {
      if (!mounted) return;
      try {
        await _flashController.forward();
        await _flashController.reverse();
      } on TickerCanceled {
        return;
      }
    }
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  Color _stressColor(int level) {
    if (level < 30) return AppTheme.policeBlue;
    if (level < 60) return AppTheme.stressOrange;
    return AppTheme.warningRed;
  }

  String _stressLabel(BuildContext context, int level) {
    final l10n = AppLocalizations.of(context);
    if (level >= 100) return l10n.stressConfession;
    if (level < 30) return l10n.stressCalm;
    if (level < 60) return l10n.stressNervous;
    if (level < 80) return l10n.stressStressed;
    return l10n.stressPanic;
  }

  IconData _stressIcon(int level) {
    if (level >= 100) return Icons.local_fire_department;
    if (level < 30) return Icons.sentiment_satisfied_alt;
    if (level < 60) return Icons.sentiment_neutral;
    if (level < 80) return Icons.sentiment_dissatisfied;
    return Icons.warning_amber_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final color = _stressColor(widget.stressLevel);
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Semantics(
      label: '${AppLocalizations.of(context).stressLevel} ${widget.stressLevel}%',
      value: _stressLabel(context, widget.stressLevel),
      child: AnimatedBuilder(
        animation: _flashAnimation,
        builder: (context, child) {
          final flashOpacity =
              reduceMotion ? 0.0 : _flashAnimation.value * 0.4;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Color.lerp(
                colorScheme.surfaceContainerHighest,
                AppTheme.warningRed,
                flashOpacity,
              ),
              border: Border(
                bottom: BorderSide(
                  color: Color.lerp(
                    color.withValues(alpha: 0.3),
                    AppTheme.warningRed,
                    reduceMotion ? 0.0 : _flashAnimation.value,
                  )!,
                  width: 1 + (reduceMotion ? 0.0 : _flashAnimation.value * 2),
                ),
              ),
            ),
            child: child,
          );
        },
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _stressIcon(widget.stressLevel),
                    size: 16,
                    color: color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(context).stressLevel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  '${_stressLabel(context, widget.stressLevel)} — ${widget.stressLevel}%',
                  key: ValueKey(widget.stressLevel),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: widget.stressLevel / 100),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: const Color(0xFF2D333B),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}
