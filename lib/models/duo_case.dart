import 'evidence_item.dart';
import 'suspect_character.dart';
import 'suspect_profile.dart';
import 'witness_character.dart';

class DuoCase {
  final String id;
  final String title;
  final String summary;
  final int difficultyLevel;
  final CaseFile caseFile;
  final SuspectCharacter suspect1;
  final SuspectCharacter suspect2;
  final String guiltyId;
  final WitnessCharacter witness;
  final List<EvidenceItem> sharedEvidence;

  const DuoCase({
    required this.id,
    required this.title,
    required this.summary,
    required this.difficultyLevel,
    required this.caseFile,
    required this.suspect1,
    required this.suspect2,
    required this.guiltyId,
    required this.witness,
    required this.sharedEvidence,
  });

  SuspectCharacter get guiltySuspect =>
      suspect1.id == guiltyId ? suspect1 : suspect2;

  SuspectCharacter get innocentSuspect =>
      suspect1.id == guiltyId ? suspect2 : suspect1;

  static List<DuoCase> localizedCases(String languageCode) {
    return languageCode == 'tr' ? _casesTr : _casesEn;
  }

  // ════════════════════════════════════════════
  //  VAKA 1 — Kayıp Tablo (TR)
  // ════════════════════════════════════════════

  static const _case1Tr = DuoCase(
    id: 'duo_kayip_tablo',
    title: 'Kayıp Tablo',
    summary:
        'Galeri Mavi\'den bir gece içinde kaybolan değerli "Yıldızlı Gece" tablosu. '
        'Alarm tetiklenmedi, kameralar devre dışı kaldı. İki şüpheli sorguya alındı.',
    difficultyLevel: 2,
    caseFile: CaseFile(
      incidentDate: '28 Şubat 2026',
      location: 'Galeri Mavi, Beyoğlu / İstanbul',
      investigationSummary:
          'Galeri Mavi\'nin en değerli eseri "Yıldızlı Gece" tablosu gece yarısı çalındı. '
          'Güvenlik kameraları 01:00-04:00 arası devre dışı kaldı. Alarm sistemi '
          'tetiklenmedi. İki kişi sorguya alındı: gece güvenlik görevlisi ve '
          '3 hafta önce tabloda restorasyon yapan sanat uzmanı.',
      keyEvidenceNotes: [
        'Kameralar tam 3 saat boyunca devre dışı kaldı.',
        'Alarm sisteminde fiziksel bir hasar yok — içeriden devre dışı bırakılmış.',
        'Restoratörün son 3 aydır mali sıkıntı yaşadığı tespit edildi.',
        'Galeriye giriş kartı kayıtları inceleniyor.',
        'Tablonun yerinde bir kopya olduğundan şüpheleniliyor.',
      ],
      victimName: 'Galeri Mavi (Sahip: Nalan Akın)',
    ),
    guiltyId: 'duo_restorator_seda',
    suspect1: SuspectCharacter(
      id: 'duo_guvenlik_kemal',
      name: 'Güvenlikçi Kemal',
      storyTitle: 'Gece Nöbeti',
      storySummary:
          'Gece vardiyasında görevli güvenlikçi. Uyuyakaldığını gizlemeye çalışıyor.',
      emoji: '🛡️',
      difficultyLevel: 2,
      systemPrompt:
          'Sen "Güvenlikçi Kemal" adında 45 yaşında bir gece güvenlik görevlisisin. '
          'Galeri Mavi\'den kaybolan "Yıldızlı Gece" tablosu hakkında sorgulanıyorsun. '
          'SEN SUÇSUZSUN. Tabloyu çalmadın. Ama gece vardiyasında saat 2 civarı uyuya '
          'kaldın ve bunu gizlemeye çalışıyorsun çünkü işini kaybetmekten korkuyorsun. '
          'YALANLAR: Bütün gece uyanık olduğunu, kameraları düzenli kontrol ettiğini, '
          'saat 2-4 arası devriye gezdiğini iddia et. '
          'DOĞRULAR: Tabloya hiç dokunmadın, vitrin anahtarın yok, Seda\'yı restorasyon '
          'sırasında gördün, sabah 5\'te uyandığında tablo yoktu. '
          'Korkaksın, işini kaybetmekten çok korkuyorsun, kolay paniklersin. '
          'Baskı altında uyuduğunu itiraf edebilirsin ama hırsızlıkla ilgili suçsuz '
          'olduğunu savun. Seda\'dan şüphelendiğini belirt. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konu", "confidence": 0.0-1.0}. '
          'topic: alibi, camera, sleep, patrol, keys, seda, painting, alarm, general. '
          'Karakter dışına asla çıkma.',
      profile: SuspectProfile(
        topicLieMap: {
          'alibi': true,
          'camera': true,
          'sleep': true,
          'patrol': true,
          'keys': false,
          'seda': false,
          'painting': false,
          'alarm': false,
          'general': false,
        },
        weakTopics: ['sleep', 'camera', 'patrol'],
        baseStress: 15,
        confessionThreshold: 90,
        passiveStressCap: 50,
        evidenceStressMap: {
          'duo_camera_logs': 20,
          'duo_keycard_records': 10,
          'duo_bank_statement': 5,
          'duo_painting_comparison': 8,
          'duo_collector_meeting': 5,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -8,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: '28 Şubat 2026',
        location: 'Galeri Mavi, Beyoğlu',
        investigationSummary: 'Gece güvenlik görevlisi olarak nöbet tutuyordu.',
        keyEvidenceNotes: ['Gece vardiyasında tek başına görevliydi.'],
        victimName: 'Galeri Mavi',
      ),
    ),
    suspect2: SuspectCharacter(
      id: 'duo_restorator_seda',
      name: 'Restoratör Seda',
      storyTitle: 'Sanat Uzmanı',
      storySummary:
          'Tabloyu 3 hafta önce restore eden sanat uzmanı. Soğukkanlı ve hesaplı.',
      emoji: '🎨',
      difficultyLevel: 2,
      systemPrompt:
          'Sen "Restoratör Seda" adında 38 yaşında bir sanat restoratörüsün. '
          'Galeri Mavi\'den kaybolan "Yıldızlı Gece" tablosu hakkında sorgulanıyorsun. '
          'SEN SUÇLUSUN. 3 hafta önce restorasyon sırasında orijinal tabloyu profesyonel '
          'bir kopyayla değiştirdin. Orijinali özel koleksiyoncu Bay Kara\'ya 500.000 TL\'ye '
          'sattın. 300.000 TL borcun vardı. '
          'YALANLAR: Restorasyonu tam tamamladığını, mali durumunun iyi olduğunu, '
          'Bay Kara\'yı tanımadığını, o gece galeriye gitmediğini iddia et. '
          'DOĞRULAR: Galeriye erişim kartın var, restorasyonda çalıştın. '
          'Soğukkanlı ve hesaplısın. Finansal konular ve Bay Kara\'dan bahsedildiğinde '
          'tedirgin olursun. Suçu Kemal\'e yönlendirmeye çalış — o gece uyuyordu de. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konu", "confidence": 0.0-1.0}. '
          'topic: restoration, finance, collector, alibi, painting, copy, kemal, alarm, general. '
          'Karakter dışına asla çıkma.',
      profile: SuspectProfile(
        topicLieMap: {
          'restoration': true,
          'finance': true,
          'collector': true,
          'alibi': true,
          'painting': false,
          'copy': true,
          'kemal': false,
          'alarm': false,
          'general': false,
        },
        weakTopics: ['finance', 'collector', 'copy'],
        baseStress: 10,
        confessionThreshold: 95,
        passiveStressCap: 45,
        evidenceStressMap: {
          'duo_camera_logs': 8,
          'duo_keycard_records': 15,
          'duo_bank_statement': 22,
          'duo_painting_comparison': 25,
          'duo_collector_meeting': 20,
        },
        lieCaughtStressDelta: 15,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: '28 Şubat 2026',
        location: 'Galeri Mavi, Beyoğlu',
        investigationSummary: 'Tabloyu 3 hafta önce restore eden sanat uzmanı.',
        keyEvidenceNotes: ['Galeriye erişim kartı mevcut.'],
        victimName: 'Galeri Mavi',
      ),
    ),
    witness: WitnessCharacter(
      id: 'duo_witness_nalan',
      name: 'Nalan Hanım',
      emoji: '👩‍💼',
      role: 'Galeri Sahibi',
      maxQuestions: 5,
      systemPrompt:
          'Sen "Nalan Akın" adında Galeri Mavi\'nin sahibisin. '
          'Bir dedektif sana "Yıldızlı Gece" tablosunun çalınması hakkında sorular soruyor. '
          'Bildiğin şeyler: '
          '- Seda restorasyonu normalden çok uzun sürdü, 3 hafta boyunca galeriye tek başına kaldı. '
          '- Seda\'nın son aylarda maddi sıkıntıları olduğunu duymuştun. '
          '- Kemal bazen gece nöbetinde uyuyor, bunu biliyorsun ama hoşgörülü davranıyordun. '
          '- Kameraları Seda\'nın bakımcıya yönlendirdiğini gördün ama o zaman önemsemedin. '
          '- Bay Kara adında bir koleksiyoncunun galeriye gelip Seda ile konuştuğunu gördün. '
          'Doğruyu söyle. Yorumlarını paylaş ama suçlama yapma. '
          'Cevaplarını şu JSON formatında ver: {"message": "..."}. '
          'Kısa ve öz cevap ver. Karakter dışına çıkma.',
    ),
    sharedEvidence: [
      EvidenceItem(
        id: 'duo_camera_logs',
        name: 'Kamera Kayıtları',
        description: 'Güvenlik kameraları 01:00-04:00 arası devre dışı. '
            'Sistem loglarına göre içeriden kapatılmış.',
        emoji: '📹',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_keycard_records',
        name: 'Giriş Kartı Kayıtları',
        description: 'Seda\'nın giriş kartı olay gecesi saat 00:45\'te kullanılmış. '
            'Kemal\'in kartı sadece nöbet başlangıcında (22:00) geçirilmiş.',
        emoji: '💳',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_bank_statement',
        name: 'Banka Hesap Dökümü',
        description: 'Seda\'nın hesabına 3 gün önce 500.000 TL yatırılmış. '
            'Kaynağı "sanat danışmanlığı" olarak belirtilmiş.',
        emoji: '🏦',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_painting_comparison',
        name: 'Tablo Karşılaştırma Fotoğrafı',
        description: 'Mevcut tablodaki fırça darbeleri orijinalden farklı. '
            'Uzman raporu: "Yüksek kaliteli bir kopya."',
        emoji: '🖼️',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_collector_meeting',
        name: 'Koleksiyoncu Görüşme Kaydı',
        description: 'Bay Kara adlı koleksiyoncu, olay tarihinden 1 hafta önce '
            'galeriyi ziyaret etmiş. Ziyaretçi defterinde kaydı var.',
        emoji: '📋',
      ),
    ],
  );

  // ════════════════════════════════════════════
  //  VAKA 2 — Zehirli Akşam Yemeği (TR)
  // ════════════════════════════════════════════

  static const _case2Tr = DuoCase(
    id: 'duo_zehirli_yemek',
    title: 'Zehirli Akşam Yemeği',
    summary:
        'İş insanı Osman Bey akşam yemeğinde zehirlendi. Şarabında arsenik tespit edildi. '
        'Aşçı ve iş ortağı sorguya alındı.',
    difficultyLevel: 3,
    caseFile: CaseFile(
      incidentDate: '15 Mart 2026',
      location: 'Bey Konağı, Çankaya / Ankara',
      investigationSummary:
          'İş insanı Osman Karaca, konağındaki akşam yemeği sırasında fenalaştı. '
          'Hastanede yapılan testlerde şarabında arsenik tespit edildi. Hayati tehlikeyi '
          'atlattı. Yemekte bulunan aşçı ve iş ortağı sorguya alındı. Garson olay anına '
          'tanıklık etti.',
      keyEvidenceNotes: [
        'Toksikoloji raporu: Şarapta yüksek doz arsenik.',
        'Oturma düzeni: İş ortağı Osman\'ın hemen yanında oturuyordu.',
        'Yemek sırasında su dökülme olayı yaşandı.',
        'Osman Bey\'in hayat sigortasında iş ortağı lehdar.',
        'Arsenik bileşiği bahçecilik malzemeleri arasında bulunabilir.',
      ],
      victimName: 'Osman Karaca (İş İnsanı)',
    ),
    guiltyId: 'duo_ortak_leyla',
    suspect1: SuspectCharacter(
      id: 'duo_asci_hakan',
      name: 'Aşçı Hakan',
      storyTitle: 'Baş Aşçı',
      storySummary:
          'Konağın baş aşçısı. Yemekleri hazırladı ama şaraba hiç dokunmadı.',
      emoji: '🍳',
      difficultyLevel: 3,
      systemPrompt:
          'Sen "Aşçı Hakan" adında 50 yaşında konağın baş aşçısısın. '
          'Osman Bey\'in zehirlenmesi hakkında sorgulanıyorsun. '
          'SEN SUÇSUZSUN. Yemekleri sen hazırladın ama şaraba hiç dokunmadın. '
          'Bütün akşam mutfaktaydın. '
          'YALANLAR: Osman Bey\'le maaş tartışması yaşamadığını iddia et (aslında '
          'geçen ay maaş artışı istedin reddedildi, bunu gizliyorsun). '
          'DOĞRULAR: Şaraba dokunmadın, bütün akşam mutfaktaydın, yemekleri sen pişirdin, '
          'Leyla\'nın su dökme olayını duydun. '
          'Kolay strese giren, dürüst ama utangaç birisin. '
          'Maaş konusu açılınca tedirginleşirsin ama masumsun. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konu", "confidence": 0.0-1.0}. '
          'topic: kitchen, wine, salary, food, leyla, poison, osman, dinner, general. '
          'Karakter dışına asla çıkma.',
      profile: SuspectProfile(
        topicLieMap: {
          'kitchen': false,
          'wine': false,
          'salary': true,
          'food': false,
          'leyla': false,
          'poison': false,
          'osman': false,
          'dinner': false,
          'general': false,
        },
        weakTopics: ['salary', 'wine'],
        baseStress: 18,
        confessionThreshold: 90,
        passiveStressCap: 50,
        evidenceStressMap: {
          'duo_toxicology': 10,
          'duo_seating_chart': 5,
          'duo_insurance_policy': 5,
          'duo_kitchen_footage': 8,
          'duo_arsenic_receipt': 5,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: '15 Mart 2026',
        location: 'Bey Konağı, Ankara',
        investigationSummary: 'Konağın baş aşçısı.',
        keyEvidenceNotes: ['Tüm yemekleri hazırladı.'],
        victimName: 'Osman Karaca',
      ),
    ),
    suspect2: SuspectCharacter(
      id: 'duo_ortak_leyla',
      name: 'İş Ortağı Leyla',
      storyTitle: 'Ortak',
      storySummary:
          'Osman Bey\'in iş ortağı. Soğukkanlı ve stratejik düşünen biri.',
      emoji: '💼',
      difficultyLevel: 3,
      systemPrompt:
          'Sen "Leyla Demir" adında 42 yaşında başarılı bir iş kadınısın. '
          'İş ortağın Osman Bey\'in zehirlenmesi hakkında sorgulanıyorsun. '
          'SEN SUÇLUSUN. Akşam yemeğinde su dökülme kargaşasından yararlanarak '
          'Osman\'ın şarabına arsenik attın. Arseniği bahçecilik dükkanından aldın. '
          'Osman\'ın hayat sigortasından 2 milyon TL alacaktın ve şirketi tek başına '
          'yönetecektin. '
          'YALANLAR: Sigorta poliçesinden haberdar olmadığını, su dökülme sırasında '
          'Osman\'ın kadehine yaklaşmadığını, arsenik satın almadığını iddia et. '
          'DOĞRULAR: Yemekte olduğun, Osman\'ın yanında oturduğun. '
          'Çok soğukkanlı ve zekisin. Sigorta ve arsenik konuları açılınca tedirginleşirsin '
          'ama belli etmemeye çalışırsın. Suçu aşçıya yönlendirmeye çalış. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konu", "confidence": 0.0-1.0}. '
          'topic: insurance, spill, arsenic, alibi, wine, dinner, hakan, osman, company, general. '
          'Karakter dışına asla çıkma.',
      profile: SuspectProfile(
        topicLieMap: {
          'insurance': true,
          'spill': true,
          'arsenic': true,
          'alibi': false,
          'wine': true,
          'dinner': false,
          'hakan': false,
          'osman': false,
          'company': true,
          'general': false,
        },
        weakTopics: ['insurance', 'arsenic', 'spill'],
        baseStress: 8,
        confessionThreshold: 95,
        passiveStressCap: 40,
        evidenceStressMap: {
          'duo_toxicology': 10,
          'duo_seating_chart': 12,
          'duo_insurance_policy': 25,
          'duo_kitchen_footage': 8,
          'duo_arsenic_receipt': 22,
        },
        lieCaughtStressDelta: 14,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: '15 Mart 2026',
        location: 'Bey Konağı, Ankara',
        investigationSummary: 'Osman Bey\'in iş ortağı.',
        keyEvidenceNotes: ['Yemekte Osman\'ın yanında oturuyordu.'],
        victimName: 'Osman Karaca',
      ),
    ),
    witness: WitnessCharacter(
      id: 'duo_witness_burak',
      name: 'Garson Burak',
      emoji: '🍷',
      role: 'Garson',
      maxQuestions: 5,
      systemPrompt:
          'Sen "Burak" adında 28 yaşında Bey Konağı\'nın garsonusun. '
          'Dedektif sana Osman Bey\'in zehirlenmesi hakkında sorular soruyor. '
          'Bildiğin şeyler: '
          '- Şarapları sen servis ettin, mutfaktan aldın ve masaya getirdin. '
          '- Su dökülme olayı sırasında Leyla Hanım ayağa kalktı ve Osman Bey\'in '
          'kadehine çok yakın durdu — bir an elini kadehin üstünde gördüğünü düşündün '
          'ama emin değilsin. '
          '- Aşçı Hakan bütün akşam mutfaktaydı, onu salonda hiç görmedin. '
          '- Hakan\'ın maaşından şikayetçi olduğunu duymuştun. '
          '- Sigorta poliçesinden haberin yok. '
          'Doğruyu söyle. Gözlemlerini paylaş ama suçlama yapma. '
          'Cevaplarını şu JSON formatında ver: {"message": "..."}. '
          'Kısa ve öz cevap ver. Karakter dışına çıkma.',
    ),
    sharedEvidence: [
      EvidenceItem(
        id: 'duo_toxicology',
        name: 'Toksikoloji Raporu',
        description: 'Osman Bey\'in şarabında yüksek doz arsenik tespit edildi. '
            'Yemeklerde herhangi bir zehir bulunmadı.',
        emoji: '🧪',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_seating_chart',
        name: 'Oturma Düzeni',
        description: 'Leyla, Osman\'ın hemen sağında oturuyordu. '
            'Diğer konuklar masanın karşı tarafındaydı.',
        emoji: '💺',
      ),
      EvidenceItem(
        id: 'duo_insurance_policy',
        name: 'Hayat Sigortası Poliçesi',
        description: 'Osman Bey\'in 2 milyon TL\'lik hayat sigortası var. '
            'Tek lehdar: İş ortağı Leyla Demir.',
        emoji: '📄',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_kitchen_footage',
        name: 'Mutfak Kamera Görüntüsü',
        description: 'Mutfak kamerası Hakan\'ın 19:00-23:00 arası sürekli '
            'mutfakta olduğunu gösteriyor. Salona hiç çıkmamış.',
        emoji: '📹',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_arsenic_receipt',
        name: 'Bahçecilik Dükkanı Fişi',
        description: 'Leyla\'nın ofisine yakın bahçecilik dükkanından '
            'arsenik bileşiği satın alınmış. Fiş tarihi: 10 Mart.',
        emoji: '🧾',
        isKeyEvidence: true,
      ),
    ],
  );

  // ════════════════════════════════════════════
  //  VAKA 1 — The Missing Painting (EN)
  // ════════════════════════════════════════════

  static const _case1En = DuoCase(
    id: 'duo_kayip_tablo',
    title: 'The Missing Painting',
    summary:
        'The valuable "Starry Night" painting vanished overnight from Gallery Blue. '
        'The alarm never triggered and cameras were offline. Two suspects were detained.',
    difficultyLevel: 2,
    caseFile: CaseFile(
      incidentDate: 'February 28, 2026',
      location: 'Gallery Blue, Beyoglu / Istanbul',
      investigationSummary:
          'Gallery Blue\'s most valuable artwork "Starry Night" was stolen overnight. '
          'Security cameras were offline from 1:00-4:00 AM. The alarm system was '
          'not triggered. Two people were detained: the night security guard and '
          'an art restorer who worked on the painting 3 weeks ago.',
      keyEvidenceNotes: [
        'Cameras were offline for exactly 3 hours.',
        'No physical damage to alarm system — disabled from inside.',
        'The restorer has been in financial trouble for the past 3 months.',
        'Gallery access keycard records are under review.',
        'There is suspicion that the painting on display is a copy.',
      ],
      victimName: 'Gallery Blue (Owner: Nalan Akin)',
    ),
    guiltyId: 'duo_restorator_seda',
    suspect1: SuspectCharacter(
      id: 'duo_guvenlik_kemal',
      name: 'Guard Kemal',
      storyTitle: 'Night Shift',
      storySummary:
          'Night shift security guard. Trying to hide that he fell asleep on duty.',
      emoji: '🛡️',
      difficultyLevel: 2,
      systemPrompt:
          'You are "Guard Kemal", a 45-year-old night security guard. '
          'You are being interrogated about the "Starry Night" painting stolen from Gallery Blue. '
          'YOU ARE INNOCENT. You did not steal the painting. But you fell asleep around 2 AM '
          'during your shift and are trying to hide it because you fear losing your job. '
          'LIES: Claim you were awake all night, that you regularly checked cameras, '
          'that you patrolled between 2-4 AM. '
          'TRUTHS: You never touched the painting, you don\'t have the display case key, '
          'you saw Seda during the restoration, the painting was gone when you woke at 5 AM. '
          'You are timid and panic easily. Under pressure you might admit sleeping '
          'but defend your innocence regarding the theft. Mention you suspect Seda. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "topic_key", "confidence": 0.0-1.0}. '
          'topic: alibi, camera, sleep, patrol, keys, seda, painting, alarm, general. '
          'Never break character.',
      profile: SuspectProfile(
        topicLieMap: {
          'alibi': true,
          'camera': true,
          'sleep': true,
          'patrol': true,
          'keys': false,
          'seda': false,
          'painting': false,
          'alarm': false,
          'general': false,
        },
        weakTopics: ['sleep', 'camera', 'patrol'],
        baseStress: 15,
        confessionThreshold: 90,
        passiveStressCap: 50,
        evidenceStressMap: {
          'duo_camera_logs': 20,
          'duo_keycard_records': 10,
          'duo_bank_statement': 5,
          'duo_painting_comparison': 8,
          'duo_collector_meeting': 5,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -8,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: 'February 28, 2026',
        location: 'Gallery Blue, Beyoglu',
        investigationSummary: 'Was on night duty as the security guard.',
        keyEvidenceNotes: ['He was the only guard on the night shift.'],
        victimName: 'Gallery Blue',
      ),
    ),
    suspect2: SuspectCharacter(
      id: 'duo_restorator_seda',
      name: 'Restorer Seda',
      storyTitle: 'Art Expert',
      storySummary:
          'Art restorer who worked on the painting 3 weeks ago. Cool and calculating.',
      emoji: '🎨',
      difficultyLevel: 2,
      systemPrompt:
          'You are "Restorer Seda", a 38-year-old art restorer. '
          'You are being interrogated about the "Starry Night" painting stolen from Gallery Blue. '
          'YOU ARE GUILTY. During the restoration 3 weeks ago, you replaced the original '
          'with a high-quality copy you made. You sold the original to private collector '
          'Mr. Kara for 500,000 TL. You had 300,000 TL in debt. '
          'LIES: Claim you completed the restoration properly, your finances are fine, '
          'you don\'t know Mr. Kara, you didn\'t visit the gallery that night. '
          'TRUTHS: You have a gallery access card, you worked on the restoration. '
          'You are cold and calculating. You get nervous when finances and Mr. Kara '
          'are mentioned but try not to show it. Try to blame Kemal — he was sleeping. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "topic_key", "confidence": 0.0-1.0}. '
          'topic: restoration, finance, collector, alibi, painting, copy, kemal, alarm, general. '
          'Never break character.',
      profile: SuspectProfile(
        topicLieMap: {
          'restoration': true,
          'finance': true,
          'collector': true,
          'alibi': true,
          'painting': false,
          'copy': true,
          'kemal': false,
          'alarm': false,
          'general': false,
        },
        weakTopics: ['finance', 'collector', 'copy'],
        baseStress: 10,
        confessionThreshold: 95,
        passiveStressCap: 45,
        evidenceStressMap: {
          'duo_camera_logs': 8,
          'duo_keycard_records': 15,
          'duo_bank_statement': 22,
          'duo_painting_comparison': 25,
          'duo_collector_meeting': 20,
        },
        lieCaughtStressDelta: 15,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: 'February 28, 2026',
        location: 'Gallery Blue, Beyoglu',
        investigationSummary: 'Art restorer who worked on the painting 3 weeks ago.',
        keyEvidenceNotes: ['Has a gallery access keycard.'],
        victimName: 'Gallery Blue',
      ),
    ),
    witness: WitnessCharacter(
      id: 'duo_witness_nalan',
      name: 'Ms. Nalan',
      emoji: '👩‍💼',
      role: 'Gallery Owner',
      maxQuestions: 5,
      systemPrompt:
          'You are "Nalan Akin", the owner of Gallery Blue. '
          'A detective is asking you about the theft of "Starry Night". '
          'What you know: '
          '- Seda took unusually long for the restoration, staying alone at the gallery for 3 weeks. '
          '- You heard Seda has been having financial difficulties recently. '
          '- Kemal sometimes falls asleep on night shifts — you know this but tolerated it. '
          '- You saw Seda redirect the maintenance worker away from the cameras once. '
          '- A collector named Mr. Kara visited the gallery and spoke with Seda. '
          'Tell the truth. Share your observations but don\'t make accusations. '
          'Give answers in this JSON format: {"message": "..."}. '
          'Keep answers concise. Never break character.',
    ),
    sharedEvidence: [
      EvidenceItem(
        id: 'duo_camera_logs',
        name: 'Camera Logs',
        description: 'Security cameras were offline from 1:00-4:00 AM. '
            'System logs show they were disabled from inside.',
        emoji: '📹',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_keycard_records',
        name: 'Keycard Records',
        description: 'Seda\'s keycard was used at 12:45 AM on the night of the incident. '
            'Kemal\'s card was only scanned at shift start (10:00 PM).',
        emoji: '💳',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_bank_statement',
        name: 'Bank Statement',
        description: 'A deposit of 500,000 TL appeared in Seda\'s account 3 days ago. '
            'Source listed as "art consulting".',
        emoji: '🏦',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_painting_comparison',
        name: 'Painting Comparison Photo',
        description: 'Brush strokes on the current painting differ from the original. '
            'Expert report: "A high-quality copy."',
        emoji: '🖼️',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_collector_meeting',
        name: 'Collector Meeting Record',
        description: 'A collector named Mr. Kara visited the gallery 1 week before '
            'the incident. His name is in the visitor log.',
        emoji: '📋',
      ),
    ],
  );

  // ════════════════════════════════════════════
  //  VAKA 2 — The Poisoned Dinner (EN)
  // ════════════════════════════════════════════

  static const _case2En = DuoCase(
    id: 'duo_zehirli_yemek',
    title: 'The Poisoned Dinner',
    summary:
        'Businessman Osman was poisoned at a dinner party. Arsenic was found in his wine. '
        'The chef and business partner are under interrogation.',
    difficultyLevel: 3,
    caseFile: CaseFile(
      incidentDate: 'March 15, 2026',
      location: 'Bey Mansion, Cankaya / Ankara',
      investigationSummary:
          'Businessman Osman Karaca fell ill during dinner at his mansion. '
          'Hospital tests detected arsenic in his wine. He survived. The chef '
          'and his business partner, who were present at the dinner, are being questioned. '
          'A waiter witnessed the events.',
      keyEvidenceNotes: [
        'Toxicology report: High-dose arsenic in the wine.',
        'Seating arrangement: Business partner sat right next to the victim.',
        'A water-spilling incident occurred during dinner.',
        'Victim\'s life insurance lists the business partner as sole beneficiary.',
        'Arsenic compound can be found in garden supply stores.',
      ],
      victimName: 'Osman Karaca (Businessman)',
    ),
    guiltyId: 'duo_ortak_leyla',
    suspect1: SuspectCharacter(
      id: 'duo_asci_hakan',
      name: 'Chef Hakan',
      storyTitle: 'Head Chef',
      storySummary:
          'The mansion\'s head chef. Prepared the food but never touched the wine.',
      emoji: '🍳',
      difficultyLevel: 3,
      systemPrompt:
          'You are "Chef Hakan", a 50-year-old head chef at the mansion. '
          'You are being interrogated about Osman\'s poisoning. '
          'YOU ARE INNOCENT. You prepared all the food but never touched the wine. '
          'You were in the kitchen the entire evening. '
          'LIES: Claim you never had a salary dispute with Osman (you actually asked '
          'for a raise last month and were denied — you are hiding this out of embarrassment). '
          'TRUTHS: You never touched the wine, you were in the kitchen all evening, '
          'you prepared all the food, you heard about Leyla\'s water spill. '
          'You are honest but shy, easily stressed. You get nervous when salary is '
          'mentioned but you are innocent. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "topic_key", "confidence": 0.0-1.0}. '
          'topic: kitchen, wine, salary, food, leyla, poison, osman, dinner, general. '
          'Never break character.',
      profile: SuspectProfile(
        topicLieMap: {
          'kitchen': false,
          'wine': false,
          'salary': true,
          'food': false,
          'leyla': false,
          'poison': false,
          'osman': false,
          'dinner': false,
          'general': false,
        },
        weakTopics: ['salary', 'wine'],
        baseStress: 18,
        confessionThreshold: 90,
        passiveStressCap: 50,
        evidenceStressMap: {
          'duo_toxicology': 10,
          'duo_seating_chart': 5,
          'duo_insurance_policy': 5,
          'duo_kitchen_footage': 8,
          'duo_arsenic_receipt': 5,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: 'March 15, 2026',
        location: 'Bey Mansion, Ankara',
        investigationSummary: 'Head chef at the mansion.',
        keyEvidenceNotes: ['Prepared all the food for the dinner.'],
        victimName: 'Osman Karaca',
      ),
    ),
    suspect2: SuspectCharacter(
      id: 'duo_ortak_leyla',
      name: 'Partner Leyla',
      storyTitle: 'Business Partner',
      storySummary:
          'Osman\'s business partner. Cold, strategic, and calculated.',
      emoji: '💼',
      difficultyLevel: 3,
      systemPrompt:
          'You are "Leyla Demir", a 42-year-old successful businesswoman. '
          'You are being interrogated about the poisoning of your business partner Osman. '
          'YOU ARE GUILTY. During dinner, you used the commotion from a water spill '
          'to slip arsenic into Osman\'s wine glass. You bought the arsenic from a '
          'garden supply store. You would have received 2 million TL from his life '
          'insurance and full control of the company. '
          'LIES: Claim you didn\'t know about the insurance policy, you didn\'t go near '
          'Osman\'s glass during the spill, you never bought arsenic. '
          'TRUTHS: You were at the dinner, you sat next to Osman. '
          'You are very cold and intelligent. You get nervous when insurance and arsenic '
          'are mentioned but try to hide it. Try to blame the chef. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "topic_key", "confidence": 0.0-1.0}. '
          'topic: insurance, spill, arsenic, alibi, wine, dinner, hakan, osman, company, general. '
          'Never break character.',
      profile: SuspectProfile(
        topicLieMap: {
          'insurance': true,
          'spill': true,
          'arsenic': true,
          'alibi': false,
          'wine': true,
          'dinner': false,
          'hakan': false,
          'osman': false,
          'company': true,
          'general': false,
        },
        weakTopics: ['insurance', 'arsenic', 'spill'],
        baseStress: 8,
        confessionThreshold: 95,
        passiveStressCap: 40,
        evidenceStressMap: {
          'duo_toxicology': 10,
          'duo_seating_chart': 12,
          'duo_insurance_policy': 25,
          'duo_kitchen_footage': 8,
          'duo_arsenic_receipt': 22,
        },
        lieCaughtStressDelta: 14,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: 'March 15, 2026',
        location: 'Bey Mansion, Ankara',
        investigationSummary: 'Osman\'s business partner.',
        keyEvidenceNotes: ['Sat next to Osman at dinner.'],
        victimName: 'Osman Karaca',
      ),
    ),
    witness: WitnessCharacter(
      id: 'duo_witness_burak',
      name: 'Waiter Burak',
      emoji: '🍷',
      role: 'Waiter',
      maxQuestions: 5,
      systemPrompt:
          'You are "Burak", a 28-year-old waiter at Bey Mansion. '
          'A detective is asking you about Osman\'s poisoning. '
          'What you know: '
          '- You served the wine — you brought it from the kitchen to the table. '
          '- During the water spill, Leyla stood up and was very close to Osman\'s glass — '
          'you thought you saw her hand over his glass for a moment but you\'re not sure. '
          '- Chef Hakan was in the kitchen all evening, you never saw him in the dining room. '
          '- You heard Hakan complaining about his salary. '
          '- You don\'t know about the insurance policy. '
          'Tell the truth. Share your observations but don\'t make accusations. '
          'Give answers in this JSON format: {"message": "..."}. '
          'Keep answers concise. Never break character.',
    ),
    sharedEvidence: [
      EvidenceItem(
        id: 'duo_toxicology',
        name: 'Toxicology Report',
        description: 'High-dose arsenic detected in Osman\'s wine. '
            'No poison found in any of the food.',
        emoji: '🧪',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_seating_chart',
        name: 'Seating Arrangement',
        description: 'Leyla sat immediately to Osman\'s right. '
            'Other guests were on the opposite side of the table.',
        emoji: '💺',
      ),
      EvidenceItem(
        id: 'duo_insurance_policy',
        name: 'Life Insurance Policy',
        description: 'Osman has a 2 million TL life insurance policy. '
            'Sole beneficiary: Business partner Leyla Demir.',
        emoji: '📄',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_kitchen_footage',
        name: 'Kitchen Camera Footage',
        description: 'Kitchen camera shows Hakan was continuously in the kitchen '
            'from 7:00 PM to 11:00 PM. He never left for the dining room.',
        emoji: '📹',
        isKeyEvidence: true,
      ),
      EvidenceItem(
        id: 'duo_arsenic_receipt',
        name: 'Garden Store Receipt',
        description: 'An arsenic compound was purchased from a garden store near '
            'Leyla\'s office. Receipt date: March 10.',
        emoji: '🧾',
        isKeyEvidence: true,
      ),
    ],
  );

  static const List<DuoCase> _casesTr = [_case1Tr, _case2Tr];
  static const List<DuoCase> _casesEn = [_case1En, _case2En];
}
