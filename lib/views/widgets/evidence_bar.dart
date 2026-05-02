import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/evidence_item.dart';

/// Yatayda kaydırılabilir kanıt envanter barı.
/// Kullanılmış kanıtlar soluk gösterilir, kullanılabilenlere tıklanabilir.
class EvidenceBar extends StatelessWidget {
  final List<EvidenceItem> evidenceList;
  final List<String> usedEvidenceIds;
  final bool isLoading;
  final ValueChanged<EvidenceItem> onEvidenceTap;

  const EvidenceBar({
    super.key,
    required this.evidenceList,
    required this.usedEvidenceIds,
    required this.isLoading,
    required this.onEvidenceTap,
  });

  @override
  Widget build(BuildContext context) {
    if (evidenceList.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 88,
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        border: Border(
          top: BorderSide(
            color: AppTheme.policeBlue.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 14, bottom: 4),
            child: Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 12,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  AppLocalizations.of(context).evidenceLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: Colors.grey.shade500,
                  ),
                ),
                const Spacer(),
                Text(
                  AppLocalizations.of(context).evidenceRemaining(
                      evidenceList.length - usedEvidenceIds.length),
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: evidenceList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final evidence = evidenceList[index];
                final isUsed = usedEvidenceIds.contains(evidence.id);

                return _EvidenceChip(
                  evidence: evidence,
                  isUsed: isUsed,
                  isLoading: isLoading,
                  onTap: () => onEvidenceTap(evidence),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Tekil kanıt kartı/çipi
class _EvidenceChip extends StatelessWidget {
  final EvidenceItem evidence;
  final bool isUsed;
  final bool isLoading;
  final VoidCallback onTap;

  const _EvidenceChip({
    required this.evidence,
    required this.isUsed,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final canUse = !isUsed && !isLoading;

    return Semantics(
      label: '${evidence.name}${evidence.isKeyEvidence ? " (${AppLocalizations.of(context).keyEvidence})" : ""}${isUsed ? " - ${AppLocalizations.of(context).presented}" : ""}',
      button: canUse,
      child: GestureDetector(
      onTap: canUse ? () => _showConfirmDialog(context) : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isUsed ? 0.35 : 1.0,
        child: Container(
          width: 110,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: isUsed
                ? const Color(0xFF2D333B).withValues(alpha: 0.5)
                : const Color(0xFF1C2333),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isUsed
                  ? Colors.grey.shade700
                  : evidence.isKeyEvidence
                      ? AppTheme.stressOrange.withValues(alpha: 0.5)
                      : AppTheme.policeBlue.withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: isUsed
                ? null
                : [
                    BoxShadow(
                      color: (evidence.isKeyEvidence
                              ? AppTheme.stressOrange
                              : AppTheme.policeBlue)
                          .withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(evidence.emoji, style: const TextStyle(fontSize: 16)),
                  if (evidence.isKeyEvidence && !isUsed) ...[
                    const SizedBox(width: 2),
                    const Text('⭐', style: TextStyle(fontSize: 8)),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  evidence.name,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isUsed ? Colors.grey.shade600 : Colors.grey.shade300,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isUsed)
                Text(
                  AppLocalizations.of(context).presented,
                  style: TextStyle(
                    fontSize: 8,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  /// Kanıt sunma onayı — yanlışlıkla sunmayı önler
  void _showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Text(evidence.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                evidence.name,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              evidence.description,
              style: TextStyle(
                color: Colors.grey.shade300,
                height: 1.4,
              ),
            ),
            if (evidence.isKeyEvidence) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.stressOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppTheme.stressOrange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⭐', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      AppLocalizations.of(context).keyEvidence,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.stressOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              '⚠️ ${AppLocalizations.of(context).evidenceOneTimeWarning}',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.warningRed.withValues(alpha: 0.8),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(ctx).cancel),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              onTap();
            },
            icon: const Icon(Icons.gavel_rounded, size: 16),
            label: Text(AppLocalizations.of(ctx).presentEvidenceAction),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.policeBlue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
