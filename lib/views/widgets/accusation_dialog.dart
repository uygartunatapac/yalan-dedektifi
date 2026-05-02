import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/duo_case.dart';

class AccusationDialog extends StatelessWidget {
  final DuoCase duoCase;
  final void Function(String suspectId) onAccuse;

  const AccusationDialog({
    super.key,
    required this.duoCase,
    required this.onAccuse,
  });

  static Future<void> show(
    BuildContext context, {
    required DuoCase duoCase,
    required void Function(String suspectId) onAccuse,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AccusationDialog(
        duoCase: duoCase,
        onAccuse: onAccuse,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Dialog(
      backgroundColor: const Color(0xFF1C2333),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.gavel_rounded,
              color: AppTheme.warningRed,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.duoAccuseTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.duoAccuseBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade400,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            _suspectOption(context, duoCase.suspect1),
            const SizedBox(height: 12),
            _suspectOption(context, duoCase.suspect2),

            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.cancel,
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _suspectOption(BuildContext context, suspect) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).pop();
          onAccuse(suspect.id);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.warningRed.withValues(alpha: 0.15),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: AppTheme.warningRed.withValues(alpha: 0.3),
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(suspect.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Text(
              suspect.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
