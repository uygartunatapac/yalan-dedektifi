import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/suspect_character.dart';
import '../../providers/game_provider.dart';
import '../widgets/banner_ad_widget.dart';
import 'interrogation_screen.dart';

/// Sorgu öncesi "Vaka Dosyası" brifing ekranı.
/// Dijital polis tableti / eski sararmış dosya estetiği.
class CaseFileScreen extends ConsumerWidget {
  final SuspectCharacter character;
  final VoidCallback? onStartGame;

  const CaseFileScreen({super.key, required this.character, this.onStartGame});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final caseFile = character.caseFile;

    return Scaffold(
      backgroundColor: AppTheme.navyBlack,
      body: Stack(
        children: [
          // ─── Arka plan: hafif doku efekti ───
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.5,
                  colors: [
                    AppTheme.policeBlue.withValues(alpha: 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ─── Ana içerik ───
          SafeArea(
            child: Column(
              children: [
                // Üst bar
                _buildTopBar(context, l10n),

                // Kaydırılabilir dosya içeriği
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Şüpheli Kimlik Kartı ──
                        _buildSuspectCard(context, l10n),

                        const SizedBox(height: 16),

                        // ── Olay Bilgileri ──
                        _buildIncidentInfo(context, l10n, caseFile),

                        const SizedBox(height: 16),

                        // ── Soruşturma Özeti ──
                        _buildInvestigationSummary(context, l10n, caseFile),

                        const SizedBox(height: 16),

                        // ── Kanıt Notları ──
                        _buildEvidenceNotes(context, l10n, caseFile),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // Banner reklam
                const BannerAdWidget(),

                // Alt: Sorguyu Başlat butonu
                _buildStartButton(context, ref, l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Üst bar — GİZLİ damgası + geri butonu
  Widget _buildTopBar(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),

          // Dosya ikonu + başlık
          const Icon(Icons.folder_special_rounded,
              color: AppTheme.stressOrange, size: 22),
          const SizedBox(width: 8),
          Text(
            l10n.caseFileTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),

          const Spacer(),

          // GİZLİ / CLASSIFIED damgası
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.warningRed.withValues(alpha: 0.6),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              l10n.caseFileClassified,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppTheme.warningRed.withValues(alpha: 0.8),
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Şüpheli kimlik kartı — vesikalık + bilgiler
  Widget _buildSuspectCard(BuildContext context, AppLocalizations l10n) {
    final diffColor = _difficultyColor(character.difficultyLevel);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF161B22), Color(0xFF1C2333)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.policeBlue.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vesikalık — emoji avatar
          Container(
            width: 80,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.navyBlack,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF2D333B),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.policeBlue.withValues(alpha: 0.08),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(character.emoji, style: const TextStyle(fontSize: 34)),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: diffColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      character.difficultyLevel,
                      (_) => Icon(Icons.star_rounded,
                          size: 10, color: diffColor),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Bilgi alanı
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Üst etiket
                _labelChip(l10n.caseFileSuspect, AppTheme.warningRed),
                const SizedBox(height: 8),

                // İsim
                Text(
                  character.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),

                // Hikaye başlığı
                Text(
                  character.storyTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.policeBlue.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 8),

                // Zorluk
                Row(
                  children: [
                    Text(
                      '${l10n.caseFileDifficulty}: ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    ...List.generate(5, (i) {
                      return Icon(
                        i < character.difficultyLevel
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 14,
                        color: i < character.difficultyLevel
                            ? diffColor
                            : Colors.grey.shade700,
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Olay bilgileri — tarih, yer, mağdur
  Widget _buildIncidentInfo(
      BuildContext context, AppLocalizations l10n, CaseFile caseFile) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2D333B),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _infoRow(
            Icons.calendar_today_rounded,
            l10n.caseFileIncidentDate,
            caseFile.incidentDate,
          ),
          _divider(),
          _infoRow(
            Icons.location_on_rounded,
            l10n.caseFileLocation,
            caseFile.location,
          ),
          _divider(),
          _infoRow(
            Icons.person_rounded,
            l10n.caseFileVictim,
            caseFile.victimName,
          ),
        ],
      ),
    );
  }

  /// Soruşturma özeti bölümü
  Widget _buildInvestigationSummary(
      BuildContext context, AppLocalizations l10n, CaseFile caseFile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF161B22),
            AppTheme.policeBlue.withValues(alpha: 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.policeBlue.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.description_rounded, l10n.caseFileSummary),
          const SizedBox(height: 12),
          Text(
            caseFile.investigationSummary,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade300,
              height: 1.6,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  /// Kanıt notları listesi
  Widget _buildEvidenceNotes(
      BuildContext context, AppLocalizations l10n, CaseFile caseFile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.stressOrange.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.find_in_page_rounded, l10n.caseFileEvidenceNotes),
          const SizedBox(height: 12),
          ...caseFile.keyEvidenceNotes.asMap().entries.map((entry) {
            final index = entry.key;
            final note = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Numara badge
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: AppTheme.stressOrange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.stressOrange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      note,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade400,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Alt buton — SORGUYU BAŞLAT
  Widget _buildStartButton(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.navyBlack,
        border: Border(
          top: BorderSide(
            color: AppTheme.policeBlue.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: () {
            if (onStartGame != null) {
              onStartGame!();
            } else {
              final languageCode =
                  Localizations.localeOf(context).languageCode;
              ref.read(gameNotifierProvider.notifier).startGame(
                    character.id,
                    languageCode: languageCode,
                  );

              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => const InterrogationScreen(),
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.policeBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 8,
            shadowColor: AppTheme.policeBlue.withValues(alpha: 0.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.gavel_rounded, size: 22),
              const SizedBox(width: 10),
              Text(
                l10n.caseFileStartInterrogation,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Yardımcı Widget'lar ───

  Widget _labelChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.policeBlue),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.policeBlue.withValues(alpha: 0.7)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade300,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Divider(
        color: const Color(0xFF2D333B).withValues(alpha: 0.5),
        height: 1,
      ),
    );
  }

  Color _difficultyColor(int level) {
    return switch (level) {
      1 => AppTheme.successGreen,
      2 => const Color(0xFF81C784),
      3 => AppTheme.stressOrange,
      4 => const Color(0xFFEF5350),
      _ => AppTheme.warningRed,
    };
  }
}
