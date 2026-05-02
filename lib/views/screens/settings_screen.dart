import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sound_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _soundService = SoundService.instance;

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ── Genel ──
          _SectionHeader(title: l10n.settingsGeneral),

          _SettingsTile(
            icon: _soundService.isMuted
                ? Icons.volume_off_rounded
                : Icons.volume_up_rounded,
            title: l10n.settingsSound,
            subtitle: _soundService.isMuted
                ? l10n.settingsSoundOff
                : l10n.settingsSoundOn,
            trailing: Switch.adaptive(
              value: !_soundService.isMuted,
              activeTrackColor: AppTheme.policeBlue,
              onChanged: (_) {
                setState(() => _soundService.toggleMute());
              },
            ),
          ),

          const Divider(height: 1, indent: 56),

          // ── Yasal ──
          _SectionHeader(title: l10n.settingsLegal),

          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.privacyPolicyTitle,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _LegalTextScreen(
                  title: l10n.privacyPolicyTitle,
                  body: _privacyPolicyText(l10n),
                ),
              ),
            ),
          ),

          const Divider(height: 1, indent: 56),

          _SettingsTile(
            icon: Icons.description_outlined,
            title: l10n.termsOfServiceTitle,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _LegalTextScreen(
                  title: l10n.termsOfServiceTitle,
                  body: _termsOfServiceText(l10n),
                ),
              ),
            ),
          ),

          const Divider(height: 1, indent: 56),

          // ── Hakkında ──
          _SectionHeader(title: l10n.settingsAbout),

          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: l10n.settingsVersion,
            subtitle: 'v${ApiConstants.appVersion}',
          ),

          _SettingsTile(
            icon: Icons.mail_outline_rounded,
            title: l10n.settingsContact,
            subtitle: l10n.settingsContactSub,
            onTap: () => _openUrl('mailto:support@yalandedektifi.com'),
          ),

          const SizedBox(height: 32),

          Center(
            child: Text(
              '${l10n.appTitle} © ${DateTime.now().year}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Yardımcı Widget'lar ──

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppTheme.policeBlue.withValues(alpha: 0.8),
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 22, color: Colors.grey.shade400),
      title: Text(title, style: const TextStyle(fontSize: 15)),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500))
          : null,
      trailing: trailing ??
          (onTap != null
              ? Icon(Icons.chevron_right_rounded,
                  size: 20, color: Colors.grey.shade600)
              : null),
      onTap: onTap,
    );
  }
}

// ── Yasal Metin Ekranı ──

class _LegalTextScreen extends StatelessWidget {
  final String title;
  final String body;

  const _LegalTextScreen({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          body,
          style: TextStyle(
            fontSize: 14,
            height: 1.7,
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}

// ── Gizlilik Politikası Metni ──

String _privacyPolicyText(AppLocalizations l10n) {
  final isTr = l10n.localeName == 'tr';

  if (isTr) {
    return '''Gizlilik Politikası
Son güncelleme: ${DateTime.now().year}

Yalan Dedektifi uygulamasını ("Uygulama") kullandığınız için teşekkür ederiz. Gizliliğiniz bizim için önemlidir. Bu politika, hangi verilerin toplandığını ve nasıl kullanıldığını açıklar.

1. TOPLANAN VERİLER

• Oyun İçi Veriler: Oyun ilerlemesi ve tercihler cihazınızda yerel olarak saklanır (SharedPreferences). Bu veriler sunucularımıza gönderilmez.

• Yapay Zeka (Gemini API): Sorgu sırasında yazdığınız sorular Google Gemini API'sine gönderilir. Bu mesajlar oyun yanıtları üretmek için kullanılır ve tarafımızca saklanmaz. Google'ın veri işleme politikası için: https://ai.google.dev/terms

• Reklamlar (Google AdMob): Uygulama Google AdMob reklamları gösterir. AdMob, reklam kişiselleştirme için cihaz tanımlayıcıları ve kullanım verilerini toplayabilir. Detaylar: https://policies.google.com/privacy

• Analitik: Uygulama şu an herhangi bir analitik SDK kullanmamaktadır.

2. VERİ PAYLAŞIMI

Kişisel verileriniz üçüncü taraflarla paylaşılmaz. Sadece yukarıda belirtilen hizmet sağlayıcılar (Google Gemini, Google AdMob) kendi gizlilik politikaları çerçevesinde veri işleyebilir.

3. ÇOCUKLARIN GİZLİLİĞİ

Uygulama 13 yaş altı çocuklara yönelik değildir. Bilerek 13 yaş altı kullanıcılardan kişisel veri toplamıyoruz.

4. VERİ GÜVENLİĞİ

Tüm API iletişimi şifreli (HTTPS) bağlantılar üzerinden gerçekleşir. Yerel veriler cihazınızın güvenlik mekanizmalarıyla korunur.

5. HAKLARINIZ

KVKK ve GDPR kapsamında kişisel verilerinizin silinmesini talep edebilirsiniz. Yerel verileri cihazınızdan uygulamayı silerek kaldırabilirsiniz.

6. İLETİŞİM

Sorularınız için: support@yalandedektifi.com

7. DEĞİŞİKLİKLER

Bu politika zaman zaman güncellenebilir. Güncellemeler uygulama içinden duyurulacaktır.''';
  }

  return '''Privacy Policy
Last updated: ${DateTime.now().year}

Thank you for using Lie Detector ("App"). Your privacy is important to us. This policy explains what data is collected and how it is used.

1. DATA COLLECTED

• Game Data: Game progress and preferences are stored locally on your device (SharedPreferences). This data is not sent to our servers.

• Artificial Intelligence (Gemini API): Questions you type during interrogation are sent to the Google Gemini API. These messages are used to generate game responses and are not stored by us. For Google's data processing policy: https://ai.google.dev/terms

• Advertisements (Google AdMob): The app displays Google AdMob ads. AdMob may collect device identifiers and usage data for ad personalization. Details: https://policies.google.com/privacy

• Analytics: The app does not currently use any analytics SDK.

2. DATA SHARING

Your personal data is not shared with third parties. Only the service providers mentioned above (Google Gemini, Google AdMob) may process data under their own privacy policies.

3. CHILDREN'S PRIVACY

The app is not intended for children under 13. We do not knowingly collect personal data from users under 13.

4. DATA SECURITY

All API communication occurs over encrypted (HTTPS) connections. Local data is protected by your device's security mechanisms.

5. YOUR RIGHTS

Under GDPR, you may request deletion of your personal data. You can remove local data by uninstalling the app from your device.

6. CONTACT

For questions: support@yalandedektifi.com

7. CHANGES

This policy may be updated from time to time. Updates will be announced within the app.''';
}

// ── Kullanım Koşulları Metni ──

String _termsOfServiceText(AppLocalizations l10n) {
  final isTr = l10n.localeName == 'tr';

  if (isTr) {
    return '''Kullanım Koşulları
Son güncelleme: ${DateTime.now().year}

Yalan Dedektifi uygulamasını ("Uygulama") indirerek veya kullanarak aşağıdaki koşulları kabul etmiş olursunuz.

1. HİZMET TANIMI

Uygulama, yapay zeka destekli bir dedektif oyunudur. Tüm karakterler, vakalar ve diyaloglar tamamen kurgusaldır ve gerçek kişi veya olaylarla ilgisi yoktur.

2. YAPAY ZEKA İÇERİĞİ

Oyun içi diyaloglar Google Gemini yapay zeka modeli tarafından üretilmektedir. Bu içerikler:
• Tamamen kurgusaldır
• Gerçek hukuki, tıbbi veya profesyonel tavsiye niteliği taşımaz
• Zaman zaman beklenmedik veya hatalı yanıtlar üretebilir

3. REKLAMLAR

Uygulama Google AdMob aracılığıyla banner ve ödüllü reklamlar gösterir. Reklam içerikleri üçüncü taraflar tarafından sağlanır ve kontrolümüz dışındadır.

4. KULLANICI SORUMLULUKLARI

• Uygulamayı yasa dışı amaçlarla kullanamazsınız
• Yapay zekayı uygunsuz içerik üretmeye zorlamamalısınız
• 13 yaşından küçükseniz uygulamayı ebeveyn gözetiminde kullanmalısınız

5. FİKRİ MÜLKİYET

Uygulama ve içeriği telif hakkıyla korunmaktadır. İzinsiz kopyalama, dağıtma veya değiştirme yasaktır.

6. SORUMLULUK SINIRLAMASI

Uygulama "olduğu gibi" sunulmaktadır. Kesintisiz veya hatasız çalışacağını garanti etmiyoruz. Yapay zeka tarafından üretilen içerikten kaynaklanan herhangi bir zarardan sorumlu değiliz.

7. HESAP SONLANDIRMA

Kullanım koşullarını ihlal eden kullanıcıların hizmet erişimi kısıtlanabilir.

8. DEĞİŞİKLİKLER

Bu koşulları önceden bildirimde bulunarak değiştirme hakkımız saklıdır. Uygulamayı kullanmaya devam etmeniz güncel koşulları kabul ettiğiniz anlamına gelir.

9. İLETİŞİM

Sorularınız için: support@yalandedektifi.com''';
  }

  return '''Terms of Service
Last updated: ${DateTime.now().year}

By downloading or using the Lie Detector app ("App"), you agree to the following terms.

1. SERVICE DESCRIPTION

The App is an AI-powered detective game. All characters, cases, and dialogues are entirely fictional and have no relation to real persons or events.

2. AI-GENERATED CONTENT

In-game dialogues are generated by the Google Gemini AI model. This content:
• Is entirely fictional
• Does not constitute real legal, medical, or professional advice
• May occasionally produce unexpected or inaccurate responses

3. ADVERTISEMENTS

The App displays banner and rewarded ads through Google AdMob. Ad content is provided by third parties and is beyond our control.

4. USER RESPONSIBILITIES

• You may not use the App for illegal purposes
• You should not attempt to force the AI to generate inappropriate content
• If you are under 13, you should use the App under parental supervision

5. INTELLECTUAL PROPERTY

The App and its content are protected by copyright. Unauthorized copying, distribution, or modification is prohibited.

6. LIMITATION OF LIABILITY

The App is provided "as is." We do not guarantee uninterrupted or error-free operation. We are not responsible for any damages arising from AI-generated content.

7. ACCOUNT TERMINATION

Users who violate these terms may have their service access restricted.

8. CHANGES

We reserve the right to modify these terms with prior notice. Continued use of the App means you accept the current terms.

9. CONTACT

For questions: support@yalandedektifi.com''';
}
