import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      _Step(
        icon: Icons.chat_rounded,
        color: AppTheme.policeBlue,
        title: l10n.onboardingStep1Title,
        body: l10n.onboardingStep1Body,
      ),
      _Step(
        icon: Icons.gps_fixed_rounded,
        color: AppTheme.warningRed,
        title: l10n.onboardingStep2Title,
        body: l10n.onboardingStep2Body,
      ),
      _Step(
        icon: Icons.inventory_2_rounded,
        color: AppTheme.stressOrange,
        title: l10n.onboardingStep3Title,
        body: l10n.onboardingStep3Body,
      ),
      _Step(
        icon: Icons.lightbulb_rounded,
        color: AppTheme.successGreen,
        title: l10n.onboardingStep4Title,
        body: l10n.onboardingStep4Body,
      ),
    ];

    final isLast = _currentPage == steps.length - 1;

    return Scaffold(
      backgroundColor: AppTheme.navyBlack,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 8),
                child: TextButton(
                  onPressed: widget.onComplete,
                  child: Text(l10n.onboardingSkip,
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 14)),
                ),
              ),
            ),

            // Page content
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: steps.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) => _buildPage(steps[i]),
              ),
            ),

            // Dots
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(steps.length, (i) {
                  final active = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active
                          ? steps[_currentPage].color
                          : Colors.grey.shade700,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

            // Next / Start button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    if (isLast) {
                      widget.onComplete();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: steps[_currentPage].color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isLast ? l10n.onboardingStart : l10n.onboardingNext,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(_Step step) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: step.color.withValues(alpha: 0.15),
              border: Border.all(
                color: step.color.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: Icon(step.icon, size: 48, color: step.color),
          ),
          const SizedBox(height: 36),
          Text(
            step.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            step.body,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade400,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Step {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _Step({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });
}
