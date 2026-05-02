// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Yalan Dedektifi';

  @override
  String get aiDrivenMystery => 'Yapay Zeka Destekli Gizem';

  @override
  String get selectSuspect => 'Şüpheliyi seç, sorguya başla!';

  @override
  String get stressLevel => 'STRES SEVİYESİ';

  @override
  String get stressCalm => 'Sakin';

  @override
  String get stressNervous => 'Gergin';

  @override
  String get stressStressed => 'Stresli';

  @override
  String get stressPanic => 'Panik!';

  @override
  String get stressConfession => '💥 İTİRAF!';

  @override
  String get accuseButton => 'Suçla!';

  @override
  String get hintButton => 'İpucu Al';

  @override
  String get confessionTitle => '🚨 İTİRAF EDİYORUM! 🚨';

  @override
  String get confessionBody =>
      'Şüpheli dayanamadı ve itiraf etti!\n\n\"Tamam, tamam... Her şeyi anlatacağım.\nEvet, ben yaptım. Artık yalan söyleyemiyorum...\"';

  @override
  String get caseSolved => 'DAVA ÇÖZÜLDÜ!';

  @override
  String get newInterrogation => 'Yeni Sorgu Başlat';

  @override
  String get startInterrogation =>
      'Sorguya başla!\nŞüpheliye ilk soruyu sor...';

  @override
  String get suspectThinking => 'Şüpheli düşünüyor...';

  @override
  String get typeYourQuestion => 'Soruyu yaz...';

  @override
  String get lieCaught => 'Yalanı Yakaladın!';

  @override
  String get lieCaughtBody =>
      '🎯 Doğru tahmin! Bu bir yalandı!\nŞüphelinin stres seviyesi +20 artıyor...\nArtık daha çok paniklemeye başlayacak!';

  @override
  String get wrongAccusation => 'Yanlış Suçlama!';

  @override
  String get wrongAccusationBody =>
      '❌ Yanlış! Bu sefer doğru söylüyordu.\nŞüpheli özgüven kazandı, stres -10 düştü.\nDikkatlice dinle!';

  @override
  String get ok => 'Tamam';

  @override
  String get cancel => 'İptal';

  @override
  String get useHint => 'İpucu Kullan';

  @override
  String useHintBody(int count) {
    return '💡 Bir ipucu hakkın kullanılacak.\n\nŞüphelinin en büyük açığını öğreneceksin.\nKalan hak: $count';
  }

  @override
  String get giveUp => 'Vazgeç';

  @override
  String get useHintAction => 'İpucunu Kullan';

  @override
  String get secretHint => 'GİZLİ İPUCU';

  @override
  String get gotItContinue => 'Anladım, devam et';

  @override
  String get hintOutTitle => 'İpucu Hakkı Bitti!';

  @override
  String get hintOutBody =>
      '💡 İpucu almak için kısa bir reklam izlemek ister misin?\n\nReklam izledikten sonra 1 ipucu hakkı kazanacaksın.';

  @override
  String get noThanks => 'Hayır, gerek yok';

  @override
  String get watchAd => 'Reklam İzle';

  @override
  String get hintEarned => '🎁 1 ipucu hakkı kazandın!';

  @override
  String get adNotReady =>
      '⏳ Reklam henüz yüklenmedi. Bir dakika sonra tekrar dene.';

  @override
  String presentEvidence(String name) {
    return 'Kanıt Sun: $name';
  }

  @override
  String get evidencePresented => 'KANIT SUNULDU';

  @override
  String get presentEvidenceAction => 'Kanıtı Sun!';

  @override
  String get expressionNervous => 'Gergin';

  @override
  String get expressionAngry => 'Sinirli';

  @override
  String get expressionCalm => 'Sakin';

  @override
  String get expressionScared => 'Korkmuş';

  @override
  String get expressionConfident => 'Kendinden emin';

  @override
  String get expressionSad => 'Üzgün';

  @override
  String get expressionSurprised => 'Şaşkın';

  @override
  String get expressionThoughtful => 'Düşünceli';

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyEasyMedium => 'Kolay-Orta';

  @override
  String get difficultyMedium => 'Orta';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get difficultyVeryHard => 'Çok Zor';

  @override
  String evidenceSubmitted(String name) {
    return '📎 Kanıt sunuldu: $name';
  }

  @override
  String get presented => '✓ Sunuldu';

  @override
  String get initSound => 'Ses sistemi hazırlanıyor...';

  @override
  String get initAds => 'Reklam servisi başlatılıyor...';

  @override
  String get initGemini => 'Gemini AI bağlantısı kontrol ediliyor...';

  @override
  String get initGeminiConnected => 'Gemini AI bağlantısı kuruldu ✓';

  @override
  String get initDemoMode => 'Demo mod aktif (Mock AI) ✓';

  @override
  String get initReady => 'Hazır!';

  @override
  String get initializing => 'Başlatılıyor...';

  @override
  String get caseFileTitle => 'VAKA DOSYASI';

  @override
  String get caseFileSuspect => 'ŞÜPHELİ';

  @override
  String get caseFileIncidentDate => 'Olay Tarihi';

  @override
  String get caseFileLocation => 'Olay Yeri';

  @override
  String get caseFileVictim => 'Mağdur / Şikayetçi';

  @override
  String get caseFileSummary => 'SORUŞTURMA ÖZETİ';

  @override
  String get caseFileEvidenceNotes => 'KANIT NOTLARI';

  @override
  String get caseFileClassified => 'GİZLİ';

  @override
  String get caseFileStartInterrogation => 'SORGUYU BAŞLAT';

  @override
  String get caseFileDifficulty => 'Zorluk';

  @override
  String get reportContent => 'İçeriği Bildir';

  @override
  String get reportReasonInappropriate => 'Uygunsuz veya saldırgan içerik';

  @override
  String get reportReasonOffTopic => 'Konu dışı / alakasız yanıt';

  @override
  String get reportReasonHarmful => 'Zararlı veya tehlikeli içerik';

  @override
  String get reportReasonOther => 'Diğer';

  @override
  String get reportThankYou => 'Bildiriminiz için teşekkürler. İncelenecektir.';

  @override
  String get reportDescription =>
      'Bu yapay zeka tarafından üretilen içerik uygunsuzsa aşağıdan bildirebilirsiniz.';

  @override
  String get detective => '🕵️ Dedektif';

  @override
  String get suspect => '😰 Şüpheli';

  @override
  String get evidenceLabel => 'KANITLAR';

  @override
  String evidenceRemaining(int count) {
    return '$count kalan';
  }

  @override
  String get alreadyChecked => 'Zaten Kontrol Edildi';

  @override
  String get alreadyCheckedBody => 'Bu mesajı zaten kontrol ettin.';

  @override
  String get errorOccurred => 'Bir hata oluştu. Tekrar dene.';

  @override
  String get generateNewCase => 'Yeni Vaka Oluştur';

  @override
  String get generatingCase => 'Yeni vaka oluşturuluyor...';

  @override
  String get generateCaseError => 'Vaka oluşturulamadı. Bağlantını kontrol et.';

  @override
  String get classicCases => 'KLASİK VAKALAR';

  @override
  String get tryAgain => 'Tekrar Dene';

  @override
  String get keyEvidence => 'Kilit Kanıt';

  @override
  String get evidenceOneTimeWarning => 'Kanıtlar sadece bir kez sunulabilir!';

  @override
  String get exitConfirmTitle => 'Sorgudan Ayrıl?';

  @override
  String get exitConfirmBody => 'Mevcut ilerlemen kaybolacak.';

  @override
  String get exitConfirmLeave => 'Ayrıl';

  @override
  String get exitConfirmStay => 'Kal';

  @override
  String get catchLieTutorial =>
      'Yalan kontrol etmek için şüphelinin mesajına uzun bas!';

  @override
  String get liesCaught => 'Yakalanan yalan';

  @override
  String get wrongAccusations => 'Yanlış suçlama';

  @override
  String get evidenceUsed => 'Kullanılan kanıt';

  @override
  String get interrogationRoom => 'Sorgu Odası';

  @override
  String turnsRemaining(int count) {
    return '$count kaldı';
  }

  @override
  String get gameOverTitle => 'ŞÜPHELİ KAÇTI';

  @override
  String get gameOverBody =>
      'Soru hakkın bitti.\nŞüpheli bu sefer paçayı kurtardı...';

  @override
  String get truthRevealedTitle => 'GERÇEK';

  @override
  String get scoreLabel => 'PUAN';

  @override
  String get rankLabel => 'DEDEKTİF RÜTBESİ';

  @override
  String get rankRookie => 'Çaylak';

  @override
  String get rankDetective => 'Dedektif';

  @override
  String get rankSenior => 'Kıdemli Dedektif';

  @override
  String get rankChief => 'Başkomiser';

  @override
  String get rankLegend => 'Efsane';

  @override
  String get tutorialTitle => 'Nasıl Oynanır';

  @override
  String get tutorialGoalText => 'Şüphelinin stresini artırarak itiraf ettir.';

  @override
  String get tutorialLieText =>
      'Mesajlara uzun basarak yalan kontrol et. Yakalamak stresi artırır!';

  @override
  String get tutorialEvidenceText =>
      'Kanıt sunarak şüpheliyi köşeye sıkıştır. Kilit kanıtlar daha etkili.';

  @override
  String get tutorialHintText => 'İpucu kullanarak zayıf noktaları keşfet.';

  @override
  String get tutorialWarningText =>
      'Yanlış suçlama stresi düşürür — dikkatli ol!';

  @override
  String get tutorialGotIt => 'Anladım, başlayalım!';

  @override
  String get lieMarker => 'YALAN';

  @override
  String get truthMarker => 'DOĞRU';

  @override
  String get caseCompleted => 'Tamamlandı';

  @override
  String get newGame => 'Yeni Oyun';

  @override
  String get backToMenu => 'Menüye Dön';

  @override
  String get turnsLabel => 'Tur';

  @override
  String get duoCases => 'İKİLİ SORGU VAKALARI';

  @override
  String get duoModeTitle => 'İKİLİ SORGU';

  @override
  String get duoModeTag => 'İkili Sorgu • 2 Şüpheli + Tanık';

  @override
  String get duoSuspects => 'ŞÜPHELİLER';

  @override
  String get duoWitness => 'Tanık';

  @override
  String get duoWitnessQuestions => 'soru hakkı';

  @override
  String duoWitnessQuestionsLeft(int count) {
    return 'Tanığa $count soru hakkı kaldı';
  }

  @override
  String get duoWitnessPrompt =>
      'Tanığa soru sor.\nGözlemlerini ve bilgisini öğren.';

  @override
  String get duoWitnessExhausted => 'Tanığa soru hakkın bitti.';

  @override
  String get duoStartInvestigation => 'SORUŞTURMAYI BAŞLAT';

  @override
  String get duoAccuseButton => 'Suçla';

  @override
  String get duoAccuseTitle => 'SUÇLAMAYI YAP';

  @override
  String get duoAccuseBody =>
      'Hangisinin gerçek suçlu olduğunu düşünüyorsun?\nDikkatli ol, yanlış suçlama davayı kaybettirir!';

  @override
  String get duoCorrectAccusation => 'DOĞRU SUÇLAMA!';

  @override
  String get duoWrongAccusation => 'YANLIŞ SUÇLAMA!';

  @override
  String get duoCorrectBody =>
      'Tebrikler! Gerçek suçluyu buldun.\nKanıtlar ve sorguların doğru kişiyi işaret ediyordu.';

  @override
  String get duoWrongBody =>
      'Maalesef yanlış kişiyi suçladın.\nGerçek suçlu serbest kaldı...';

  @override
  String get duoRealCulprit => 'GERÇEK SUÇLU';

  @override
  String get generateDuoCase => 'İkili Vaka Üret';

  @override
  String get generatingDuoCase => 'AI duo senaryo oluşturuyor...';

  @override
  String get aiDrivenDuoMystery => 'AI destekli 2 şüpheli + tanık';

  @override
  String get continueSoloGame => 'Sorguya Devam Et';

  @override
  String get continueSoloSubtitle => 'Kaldığın yerden devam et';

  @override
  String get continueDuoGame => 'İkili Sorguya Devam Et';

  @override
  String get continueDuoSubtitle => 'İkili soruşturmaya devam et';

  @override
  String get exitSaveOrAbandon =>
      'Oyun kaydedilsin mi, yoksa terk mi ediyorsun?';

  @override
  String get exitSaveAndLeave => 'Kaydet ve Çık';

  @override
  String get exitAbandon => 'Terk Et';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsGeneral => 'Genel';

  @override
  String get settingsSound => 'Ses Efektleri';

  @override
  String get settingsSoundOn => 'Açık';

  @override
  String get settingsSoundOff => 'Kapalı';

  @override
  String get settingsLegal => 'Yasal';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsVersion => 'Uygulama Sürümü';

  @override
  String get settingsContact => 'İletişim';

  @override
  String get settingsContactSub => 'Geri bildirim ve destek';

  @override
  String get privacyPolicyTitle => 'Gizlilik Politikası';

  @override
  String get termsOfServiceTitle => 'Kullanım Koşulları';

  @override
  String get consentTitle => 'Reklam Tercihleri';

  @override
  String get consentBody =>
      'Size daha iyi bir deneyim sunmak için kişiselleştirilmiş reklamlar göstermek istiyoruz. Verileriniz yalnızca reklam kişiselleştirme amacıyla kullanılır.';

  @override
  String get consentAccept => 'Kabul Et';

  @override
  String get consentDecline => 'Kişiselleştirmeden Devam Et';

  @override
  String get shareResult => 'Sonucu Paylaş';

  @override
  String get noInternetTitle => 'Bağlantı Yok';

  @override
  String get noInternetBody =>
      'İnternet bağlantısı bulunamadı. AI destekli özellikler için bağlantı gereklidir.\n\nKlasik vakalar çevrimdışı oynanabilir.';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get onboardingStep1Title => 'Şüpheliyi Sorgula';

  @override
  String get onboardingStep1Body =>
      'Sorular sorarak şüphelinin stresini artır. Stres %100\'e ulaşınca itiraf eder!';

  @override
  String get onboardingStep2Title => 'Yalanları Yakala';

  @override
  String get onboardingStep2Body =>
      'Şüphelinin mesajlarına uzun basarak yalan kontrolü yap. Doğru tahmin stresi artırır!';

  @override
  String get onboardingStep3Title => 'Kanıt Sun';

  @override
  String get onboardingStep3Body =>
      'Kilit kanıtlar şüpheliyi köşeye sıkıştırır. Ama dikkat: kanıtlar sadece bir kez sunulabilir!';

  @override
  String get onboardingStep4Title => 'İpucu Kullan';

  @override
  String get onboardingStep4Body =>
      'Zayıf noktaları keşfet. Ek ipuçları için kısa reklam izleyebilirsin.';

  @override
  String get onboardingNext => 'Devam';

  @override
  String get onboardingStart => 'Haydi Başlayalım!';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get watchAdToPlay => 'Oynamak İçin Reklam İzle';

  @override
  String get watchAdToPlayBody =>
      'Günlük ücretsiz hakkını kullandın.\n\nBir reklam izleyerek yeni bir oyun hakkı kazan!';

  @override
  String get watchAdButton => 'Reklam İzle ve Oyna';

  @override
  String get watchAdLater => 'Daha Sonra';

  @override
  String get creditEarned => 'Oyun hakkı kazandın!';
}
