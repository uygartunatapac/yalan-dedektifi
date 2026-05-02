import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Apple App Store uyumluluğu için AI içerik raporlama bottom sheet'i.
/// Kullanıcı, yapay zeka tarafından üretilmiş uygunsuz içeriği bildirebilir.
class ReportContentSheet extends StatelessWidget {
  /// Bildirilen mesaj metni (referans olarak saklanır)
  final String reportedMessage;

  const ReportContentSheet({
    super.key,
    required this.reportedMessage,
  });

  /// Bottom sheet'i göstermek için yardımcı statik metod
  static Future<void> show(BuildContext context, String message) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ReportContentSheet(reportedMessage: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF161B22),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
          top: BorderSide(color: Color(0xFF2D333B), width: 1),
          left: BorderSide(color: Color(0xFF2D333B), width: 1),
          right: BorderSide(color: Color(0xFF2D333B), width: 1),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── Tutma çubuğu ───
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade700,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // ─── Başlık ───
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    color: AppTheme.warningRed,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.reportContent,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // ─── Açıklama ───
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Text(
                l10n.reportDescription,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),

            // ─── Bildirilen mesaj önizlemesi ───
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1117),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF2D333B),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.format_quote_rounded,
                    size: 16,
                    color: Colors.grey.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      reportedMessage.length > 120
                          ? '${reportedMessage.substring(0, 120)}...'
                          : reportedMessage,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ─── Sebep seçenekleri ───
            _ReportReasonTile(
              icon: Icons.block_rounded,
              label: l10n.reportReasonInappropriate,
              onTap: () => _submitReport(context, 'inappropriate'),
            ),
            _ReportReasonTile(
              icon: Icons.speaker_notes_off_rounded,
              label: l10n.reportReasonOffTopic,
              onTap: () => _submitReport(context, 'off_topic'),
            ),
            _ReportReasonTile(
              icon: Icons.warning_amber_rounded,
              label: l10n.reportReasonHarmful,
              onTap: () => _submitReport(context, 'harmful'),
            ),
            _ReportReasonTile(
              icon: Icons.more_horiz_rounded,
              label: l10n.reportReasonOther,
              onTap: () => _submitReport(context, 'other'),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _submitReport(BuildContext context, String reason) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    debugPrint('📋 Content reported — reason: $reason');
    debugPrint('📋 Message: ${reportedMessage.substring(0, reportedMessage.length.clamp(0, 100))}');

    Navigator.of(context).pop();

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppTheme.successGreen, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.reportThankYou)),
          ],
        ),
        backgroundColor: const Color(0xFF1C2333),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// Tek bir rapor sebebi satırı
class _ReportReasonTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ReportReasonTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey.shade400),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.grey.shade700,
            ),
          ],
        ),
      ),
    );
  }
}
