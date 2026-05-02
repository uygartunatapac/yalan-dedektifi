import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/duo_case.dart';
import '../../models/suspect_character.dart';
import '../../providers/duo_game_provider.dart';
import '../widgets/banner_ad_widget.dart';
import 'duo_interrogation_screen.dart';

class DuoCaseFileScreen extends ConsumerWidget {
  final DuoCase duoCase;

  const DuoCaseFileScreen({super.key, required this.duoCase});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final caseFile = duoCase.caseFile;

    return Scaffold(
      backgroundColor: AppTheme.navyBlack,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, l10n),
            const BannerAdWidget(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCaseHeader(l10n),
                    const SizedBox(height: 16),
                    _buildIncidentInfo(l10n, caseFile),
                    const SizedBox(height: 16),
                    _buildSummary(l10n, caseFile),
                    const SizedBox(height: 16),
                    _buildSuspectsSection(context, l10n),
                    const SizedBox(height: 16),
                    _buildWitnessSection(l10n),
                    const SizedBox(height: 16),
                    _buildEvidenceNotes(l10n, caseFile),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildStartButton(context, ref, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Icon(Icons.people_rounded,
              color: AppTheme.stressOrange, size: 22),
          const SizedBox(width: 8),
          Text(
            l10n.duoModeTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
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

  Widget _buildCaseHeader(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.policeBlue.withValues(alpha: 0.12),
            AppTheme.stressOrange.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.policeBlue.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder_special_rounded,
                  color: AppTheme.stressOrange, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  duoCase.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              _difficultyBadge(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            duoCase.summary,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade400,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _difficultyBadge() {
    final color = switch (duoCase.difficultyLevel) {
      1 => AppTheme.successGreen,
      2 => const Color(0xFF81C784),
      3 => AppTheme.stressOrange,
      4 => const Color(0xFFEF5350),
      _ => AppTheme.warningRed,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        duoCase.difficultyLevel,
        (_) => Icon(Icons.star_rounded, size: 14, color: color),
      ),
    );
  }

  Widget _buildIncidentInfo(AppLocalizations l10n, CaseFile caseFile) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D333B)),
      ),
      child: Column(
        children: [
          _infoRow(Icons.calendar_today_rounded, l10n.caseFileIncidentDate,
              caseFile.incidentDate),
          _divider(),
          _infoRow(Icons.location_on_rounded, l10n.caseFileLocation,
              caseFile.location),
          _divider(),
          _infoRow(Icons.person_rounded, l10n.caseFileVictim,
              caseFile.victimName),
        ],
      ),
    );
  }

  Widget _buildSummary(AppLocalizations l10n, CaseFile caseFile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.policeBlue.withValues(alpha: 0.15),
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuspectsSection(BuildContext context, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.warningRed.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.people_rounded, l10n.duoSuspects),
          const SizedBox(height: 14),
          _suspectMiniCard(duoCase.suspect1),
          const SizedBox(height: 10),
          _suspectMiniCard(duoCase.suspect2),
        ],
      ),
    );
  }

  Widget _suspectMiniCard(suspect) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.navyBlack,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D333B)),
      ),
      child: Row(
        children: [
          Text(suspect.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suspect.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  suspect.storyTitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.policeBlue.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: Color(0xFF2D333B)),
        ],
      ),
    );
  }

  Widget _buildWitnessSection(AppLocalizations l10n) {
    final w = duoCase.witness;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.policeBlue.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.record_voice_over_rounded, l10n.duoWitness),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(w.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      w.role,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.policeBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${w.maxQuestions} ${l10n.duoWitnessQuestions}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.policeBlue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceNotes(AppLocalizations l10n, CaseFile caseFile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.stressOrange.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
              Icons.find_in_page_rounded, l10n.caseFileEvidenceNotes),
          const SizedBox(height: 12),
          ...caseFile.keyEvidenceNotes.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        '${entry.key + 1}',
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
                      entry.value,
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

  Widget _buildStartButton(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.navyBlack,
        border: Border(
          top: BorderSide(
            color: AppTheme.policeBlue.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: () {
            final languageCode =
                Localizations.localeOf(context).languageCode;
            ref.read(duoGameNotifierProvider.notifier).startDuoGame(
                  duoCase,
                  languageCode: languageCode,
                );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => DuoInterrogationScreen(duoCase: duoCase),
              ),
            );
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
                l10n.duoStartInvestigation,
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

  // ── Helpers ──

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
          Icon(icon,
              size: 16,
              color: AppTheme.policeBlue.withValues(alpha: 0.7)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    )),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade300,
                    )),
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
}
