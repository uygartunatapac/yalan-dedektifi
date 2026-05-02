import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';

/// Stres seviyesine göre ekranın kenarlarında kırmızı parlama efekti.
/// Stres arttıkça efekt güçlenir — bilinçaltı gerilim hissi yaratır.
class StressVignette extends StatelessWidget {
  final int stressLevel;

  const StressVignette({
    super.key,
    required this.stressLevel,
  });

  @override
  Widget build(BuildContext context) {
    // Stres 30'un altındaysa efekt gösterme
    if (stressLevel < 30) return const SizedBox.shrink();

    // Strese göre opacity: 0.0 (30) → 0.5 (100)
    final intensity = ((stressLevel - 30) / 70).clamp(0.0, 1.0);
    final opacity = intensity * 0.5;

    // Strese göre renk geçişi: turuncu → kırmızı
    final glowColor = Color.lerp(
      AppTheme.stressOrange,
      AppTheme.warningRed,
      intensity,
    )!;

    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return IgnorePointer(
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              Colors.transparent,
              Colors.transparent,
              glowColor.withValues(alpha: opacity * 0.3),
              glowColor.withValues(alpha: opacity * 0.7),
              glowColor.withValues(alpha: opacity),
            ],
            stops: const [0.0, 0.5, 0.7, 0.85, 1.0],
          ),
        ),
      ),
    );
  }
}
