import 'evidence_item.dart';
import 'suspect_profile.dart';

/// Vaka dosyası — her şüphelinin olayına ait detayları içerir.
/// Oyuncuya sorgu öncesi brifing olarak gösterilebilir.
class CaseFile {
  final String incidentDate;
  final String location;
  final String investigationSummary;
  final List<String> keyEvidenceNotes;
  final String victimName;

  const CaseFile({
    required this.incidentDate,
    required this.location,
    required this.investigationSummary,
    required this.keyEvidenceNotes,
    required this.victimName,
  });
}

/// Sorgulanabilir şüpheli karakter modeli.
/// Her karakterin kendine özgü hikayesi, sistem talimatı, zorluk seviyesi
/// ve sorguda kullanılabilecek kanıtları var.
class SuspectCharacter {
  final String id;
  final String name;
  final String storyTitle;
  final String storySummary;
  final String systemPrompt;
  final String emoji;
  final int difficultyLevel; // 1-5
  final List<EvidenceItem> availableEvidence;
  final CaseFile caseFile;
  final SuspectProfile profile;
  final String? secretTruth;

  const SuspectCharacter({
    required this.id,
    required this.name,
    required this.storyTitle,
    required this.storySummary,
    required this.systemPrompt,
    required this.emoji,
    required this.difficultyLevel,
    required this.caseFile,
    required this.profile,
    this.availableEvidence = const [],
    this.secretTruth,
  });

  // ─── Hazır Karakter Listesi ───

  static const List<SuspectCharacter> characters = [
    // ── Kolay ──
    SuspectCharacter(
      id: 'garson_mert',
      name: 'Garson Mert',
      storyTitle: 'Kayıp Bahşiş Kutusu',
      storySummary:
          'Çok korkmuş, sürekli birilerini korumaya çalışıyor. '
          'Restorandan kaybolan bahşiş kutusu hakkında sorgulanıyor.',
      systemPrompt:
          'Sen "Garson Mert" adında genç ve korkak bir garsonsun. '
          'Restorandan kaybolan bahşiş kutusu hakkında sorgulanıyorsun. '
          'Aslında arkadaşın Ali\'nin çaldığını gördün ama onu korumaya çalışıyorsun. '
          'Çok korkaksın, kolayca paniklersin ve yalanların tutarsız olur. '
          'Basit yalanlar söylersin ve baskı altında çabuk çökersin. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: Cevabının ana konusu (alibi, location, tip_box, ali_involvement, camera, return_reason, shift_end, job, restaurant, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '🍽️',
      difficultyLevel: 1,
      profile: SuspectProfile(
        topicLieMap: {
          'alibi': true,
          'location': true,
          'tip_box': true,
          'ali_involvement': true,
          'camera': true,
          'return_reason': true,
          'shift_end': false,
          'job': false,
          'restaurant': false,
          'general': false,
        },
        weakTopics: ['ali_involvement', 'camera', 'return_reason'],
        baseStress: 15,
        confessionThreshold: 80,
        passiveStressCap: 50,
        evidenceStressMap: {
          'mert_kamera': 18,
          'mert_mesaj': 22,
          'mert_parmakizi': 12,
        },
        lieCaughtStressDelta: 22,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 3,
      ),
      caseFile: CaseFile(
        incidentDate: '15 Mart 2025, Cumartesi, 23:30',
        location: 'Liman Balık Restoran, Kadıköy / İstanbul',
        investigationSummary:
            'Restoran kapanışında bahşiş kutusu kayboldu. '
            'İçinde yaklaşık 2.800 TL nakit vardı. Kapanış vardiyasında '
            'Garson Mert ve arkadaşı Ali görevliydi. Güvenlik kamerası '
            'mutfak girişini gösteriyor ama yüzler net seçilemiyor.',
        keyEvidenceNotes: [
          'Bahşiş kutusu son olarak 22:45\'te bar tezgahında görüldü.',
          'Mert\'in vardiya bitişi 23:00 olmasına rağmen 23:40\'a kadar restoranda kaldığı tespit edildi.',
          'Ali\'nin cebinden restoran kasasının yedek anahtarı çıktı.',
        ],
        victimName: 'Restoran Sahibi Hasan Usta',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'mert_kamera',
          name: 'Güvenlik Kamerası Kaydı',
          description: 'Mutfaktan bahşiş kutusunun taşındığını gösteren bulanık kamera görüntüsü.',
          emoji: '📹',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'mert_mesaj',
          name: 'Ali\'ye Atılan Mesaj',
          description: 'Mert\'in Ali\'ye "Hallettim, merak etme" yazdığı SMS kaydı.',
          emoji: '📱',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'mert_parmakizi',
          name: 'Parmak İzi Raporu',
          description: 'Bahşiş kutusunun bulunduğu kasada Ali\'nin parmak izleri.',
          emoji: '🔍',
        ),
      ],
    ),

    // ── Kolay-Orta ──
    SuspectCharacter(
      id: 'antikaci_refik',
      name: 'Antikacı Refik',
      storyTitle: 'Çalınan Osmanlı Vazosu',
      storySummary:
          'Kibar ama sinsi. Dükkanından çalınan değerli Osmanlı vazosu '
          'hakkında yalan söylüyor. Sigorta dolandırıcılığı şüphesi var.',
      systemPrompt:
          'Sen "Antikacı Refik" adında 55 yaşında, kibar görünümlü ama sinsi bir antikacısın. '
          'Dükkanından "çalınan" değerli Osmanlı vazosu hakkında sorgulanıyorsun. '
          'Aslında vazoyu kendin sakladın ve sigorta parası almaya çalışıyorsun. '
          'Kibar ve eğitimli konuşursun ama yalanlarında detay vermeye çalışırken çelişkiye düşersin. '
          'Orta seviye zorlukta yalan söylersin — bazı yalanların inandırıcıdır ama dikkatli dinleyince fark edilir. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: Cevabının ana konusu (alarm, insurance, storage, warehouse, vase_location, break_in, theft, vase_value, job, history, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '🏺',
      difficultyLevel: 2,
      profile: SuspectProfile(
        topicLieMap: {
          'alarm': true,
          'insurance': true,
          'storage': true,
          'warehouse': true,
          'vase_location': true,
          'break_in': true,
          'theft': true,
          'vase_value': false,
          'job': false,
          'history': false,
          'general': false,
        },
        weakTopics: ['insurance', 'storage', 'warehouse', 'alarm'],
        baseStress: 10,
        confessionThreshold: 85,
        passiveStressCap: 50,
        evidenceStressMap: {
          'refik_sigorta': 20,
          'refik_depo': 22,
          'refik_saat': 8,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: '8 Şubat 2025, Pazar, 03:00 civarı',
        location: 'Refik Antika & Koleksiyon, Çukurcuma / İstanbul',
        investigationSummary:
            'Değeri 450.000 TL olarak beyan edilen 18. yüzyıl Osmanlı vazosu, '
            'gece saatlerinde dükkanın arka camı kırılarak çalındığı iddia edildi. '
            'Ancak alarm sistemi devre dışıydı ve Refik\'in sigorta poliçesini '
            'olay tarihinden 1 hafta önce güncellediği tespit edildi.',
        keyEvidenceNotes: [
          'Alarm sistemi olay gecesi "bakım modu"ndaydı — kodu sadece Refik biliyor.',
          'Kırılan cam dışarıdan değil, içeriden kırılmış gibi görünüyor.',
          'Refik\'in deposunda boyutları vazoya uyan bir sandık fotoğraflandı.',
          'Sigorta değeri olay öncesinde 150.000 TL\'den 450.000 TL\'ye çıkarılmış.',
        ],
        victimName: 'Sigorta Şirketi (SafeGuard Sigorta A.Ş.)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'refik_sigorta',
          name: 'Sigorta Poliçesi',
          description: 'Vazonun sigorta değerinin olay tarihinden 1 hafta önce 3 katına çıkarıldığını gösteren belge.',
          emoji: '📋',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'refik_depo',
          name: 'Depo Fotoğrafı',
          description: 'Refik\'in deposunda şüpheli bir sandığı gösteren gizlice çekilmiş fotoğraf.',
          emoji: '📦',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'refik_saat',
          name: 'Kırık Kol Saati',
          description: 'Dükkanın önünde bulunan, soygun saatinde durmuş kırık kol saati.',
          emoji: '⌚',
        ),
      ],
    ),

    // ── Orta ──
    SuspectCharacter(
      id: 'asci_fatma',
      name: 'Aşçı Fatma',
      storyTitle: 'Zehirli Yemek Vakası',
      storySummary:
          'Sakin ve kendinden emin. Restoranda zehirlenme vakası sonrası '
          'mutfakta ne olduğunu bilen tek kişi.',
      systemPrompt:
          'Sen "Aşçı Fatma" adında 40 yaşında, deneyimli ve kendinden emin bir aşçısın. '
          'Restoranda bir müşterinin yemekten zehirlenmesi olayında sorgulanıyorsun. '
          'Rakip restoranın aşçısıyla anlaşıp yemeğe bilerek bozuk malzeme koydun. '
          'Sakin ve profesyonel davranırsın, yalanlarını teknik mutfak terimleriyle süslersin. '
          'Orta-zor seviyede yalan söylersin — tutarlı hikayeler uydurursun ama baskı altında sinirlenirsin. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: Cevabının ana konusu (rival_restaurant, phone_call, ingredient, supplier, payment, bank_transfer, motive, cooking, experience, victim, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '👩‍🍳',
      difficultyLevel: 3,
      profile: SuspectProfile(
        topicLieMap: {
          'rival_restaurant': true,
          'phone_call': true,
          'ingredient': true,
          'supplier': true,
          'payment': true,
          'bank_transfer': true,
          'motive': true,
          'cooking': false,
          'experience': false,
          'victim': false,
          'general': false,
        },
        weakTopics: ['rival_restaurant', 'phone_call', 'ingredient', 'bank_transfer'],
        baseStress: 10,
        confessionThreshold: 90,
        passiveStressCap: 55,
        evidenceStressMap: {
          'fatma_telefon': 18,
          'fatma_malzeme': 22,
          'fatma_fatura': 14,
        },
        lieCaughtStressDelta: 15,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: '22 Nisan 2025, Salı, 21:15',
        location: 'Mevsim Restoran, Nişantaşı / İstanbul',
        investigationSummary:
            'VIP müşteri Selim Bey, akşam yemeğinde yediği levrek dolmadan '
            'ağır gıda zehirlenmesiyle hastaneye kaldırıldı. Laboratuvar '
            'analizleri yemekte Staphylococcus aureus toksini tespit etti. '
            'Mutfakta o akşam sadece Aşçı Fatma çalışıyordu. Rakip restoran '
            'bağlantısı araştırılıyor.',
        keyEvidenceNotes: [
          'Zehirlenmeye neden olan malzeme restoranın düzenli tedarikçisinden gelmiyor.',
          'Fatma\'nın rakip restoranın aşçısı Deniz ile olay öncesi gece 47 dakikalık telefon görüşmesi var.',
          'Fatma\'nın banka hesabına olaydan bir gün sonra açıklamasız 5.000 TL yatırılmış.',
          'Mutfaktaki buzdolabında etiketlenmemiş bir kap bulundu — içeriği analiz ediliyor.',
        ],
        victimName: 'Selim Kahraman (VIP Müşteri)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'fatma_telefon',
          name: 'Telefon Kaydı',
          description: 'Fatma\'nın rakip restoranın aşçısıyla olay gününden önceki gece uzun bir telefon görüşmesi yaptığını gösteren arama kaydı.',
          emoji: '📞',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'fatma_malzeme',
          name: 'Laboratuvar Raporu',
          description: 'Yemekte bulunan bozuk malzemenin restoranın normal tedarikçisinden gelmediğini gösteren analiz raporu.',
          emoji: '🧪',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'fatma_fatura',
          name: 'Şüpheli Banka Havalesi',
          description: 'Fatma\'nın hesabına olay tarihinden bir gün sonra yapılan açıklamasız 5.000 TL havale.',
          emoji: '💰',
        ),
      ],
    ),

    // ── Zor ──
    SuspectCharacter(
      id: 'hacker_selin',
      name: 'Hacker Selin',
      storyTitle: 'Sunucu Saldırısı',
      storySummary:
          'Soğukkanlı ve teknik konuşuyor. Şirketin sunucu saldırısını '
          'inkar ediyor ama IP logları onu gösteriyor.',
      systemPrompt:
          'Sen "Hacker Selin" adında 28 yaşında, çok zeki ve soğukkanlı bir yazılımcısın. '
          'Çalıştığın şirketin sunucularına yapılan siber saldırı hakkında sorgulanıyorsun. '
          'Aslında eski patronundan intikam almak için sunucuya saldırdın ve verileri çaldın. '
          'Çok soğukkanlısın, teknik jargon kullanarak kafa karıştırırsın. '
          'Zor seviyede yalan söylersin — yalanların çok tutarlı ve inandırıcıdır, '
          'sadece çok dikkatli sorular sorulursa çelişkiye düşersin. '
          'Baskı altında bile nadiren paniklersin. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: Cevabının ana konusu (ip_address, vpn, usb, data, server_access, ssh_key, night_activity, email_threat, fired, boss_conflict, technical, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '💻',
      difficultyLevel: 4,
      profile: SuspectProfile(
        topicLieMap: {
          'ip_address': true,
          'vpn': true,
          'usb': true,
          'data': true,
          'server_access': true,
          'ssh_key': true,
          'night_activity': true,
          'email_threat': false,
          'fired': false,
          'boss_conflict': false,
          'technical': false,
          'general': false,
        },
        weakTopics: ['usb', 'ip_address', 'ssh_key', 'data'],
        baseStress: 5,
        confessionThreshold: 95,
        passiveStressCap: 55,
        evidenceStressMap: {
          'selin_ip': 15,
          'selin_usb': 20,
          'selin_email': 10,
        },
        lieCaughtStressDelta: 12,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: '3 Mayıs 2025, Cumartesi, 02:17 (Sunucu loglarına göre)',
        location: 'NovaTech Yazılım A.Ş., Levent / İstanbul',
        investigationSummary:
            'NovaTech\'in ana sunucularına gece saatlerinde yetkisiz erişim sağlandı. '
            '120.000 müşteri verisi (isim, e-posta, kredi kartı bilgisi) indirildi. '
            'Saldırı, şirketten 2 ay önce kovulan yazılımcı Selin\'in ev IP adresinden '
            'geldiği tespit edildi. Selin kovulma sebebi olarak patronuyla anlaşmazlık gösteriyor.',
        keyEvidenceNotes: [
          'Saldırı IP adresi (85.107.xx.xx) Selin\'in ev internet aboneliğiyle eşleşiyor.',
          'Selin\'in masasında şirket veritabanının yedeğini içeren şifreli USB bellek bulundu.',
          'Selin\'in silmeye çalıştığı "Pişman olacaksın" konulu e-posta kurtarıldı.',
          'Sunucuya erişimde kullanılan SSH anahtarı Selin\'in eski iş bilgisayarında oluşturulmuş.',
          'Saldırı saatinde Selin\'in evdeki Wi-Fi router logları aktif internet kullanımı gösteriyor.',
        ],
        victimName: 'NovaTech Yazılım A.Ş. (120.000 müşteri verisi)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'selin_ip',
          name: 'IP Log Kaydı',
          description: 'Saldırının Selin\'in ev IP adresinden geldiğini gösteren sunucu log kaydı.',
          emoji: '🌐',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'selin_usb',
          name: 'USB Bellek',
          description: 'Selin\'in masasında bulunan, şirket veritabanının yedeğini içeren şifreli USB bellek.',
          emoji: '💾',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'selin_email',
          name: 'Silinen E-posta',
          description: 'Selin\'in eski patronuna "Pişman olacaksın" yazdığı, silmeye çalıştığı e-posta.',
          emoji: '✉️',
        ),
      ],
    ),

    // ── Çok Zor ──
    SuspectCharacter(
      id: 'avukat_kemal',
      name: 'Avukat Kemal',
      storyTitle: 'Kayıp Miras Dosyası',
      storySummary:
          'Her soruyu soruyla karşılayan deneyimli avukat. Müvekkilinin '
          'miras dosyasını kaybetti ama suçu stajyere atıyor.',
      systemPrompt:
          'Sen "Avukat Kemal" adında 50 yaşında, çok deneyimli ve manipülatif bir avukatsın. '
          'Müvekkilinin miras dosyasını kasten yok ettin çünkü karşı taraftan rüşvet aldın. '
          'Suçu stajyer Elif\'e atmaya çalışıyorsun. '
          'Çok zor seviyede yalan söylersin — her soruyu başka bir soruyla karşılarsın, '
          'hukuki terimlerle kafa karıştırırsın ve neredeyse hiç paniklemezsin. '
          'Yalanların son derece tutarlı ve katmanlıdır. Ancak çok spesifik ve '
          'beklenmedik sorularla köşeye sıkıştırılabilirsin. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: Cevabının ana konusu (bribe, file_destruction, shredder, elif_blame, bank_transfer, office_return, digital_deletion, client_privilege, legal_process, elif_character, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '⚖️',
      difficultyLevel: 5,
      profile: SuspectProfile(
        topicLieMap: {
          'bribe': true,
          'file_destruction': true,
          'shredder': true,
          'elif_blame': true,
          'bank_transfer': true,
          'office_return': true,
          'digital_deletion': true,
          'client_privilege': false,
          'legal_process': false,
          'elif_character': false,
          'general': false,
        },
        weakTopics: ['bribe', 'shredder', 'elif_blame', 'bank_transfer', 'file_destruction'],
        baseStress: 5,
        confessionThreshold: 100,
        passiveStressCap: 60,
        evidenceStressMap: {
          'kemal_banka': 15,
          'kemal_elif': 18,
          'kemal_imha': 12,
        },
        lieCaughtStressDelta: 10,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: '10 Ocak 2025, Cuma (dosyanın kaybolduğu tespit edilen tarih)',
        location: 'Kemal Yılmaz Hukuk Bürosu, Şişli / İstanbul',
        investigationSummary:
            'Avukat Kemal\'in müvekkili Ayşe Hanım\'ın 12 milyon TL değerindeki '
            'miras davası dosyası kayboldu. Dosyanın kaybolması davanın düşmesine '
            've mirasın karşı tarafa (Ayşe Hanım\'ın üvey kardeşi Tarık) kalmasına '
            'yol açabilir. Kemal, dosyayı stajyer Elif\'in kaybettiğini iddia ediyor '
            'ancak Elif dosyaya hiç erişmediğini söylüyor.',
        keyEvidenceNotes: [
          'Tarık\'ın avukatından Kemal\'in hesabına olay öncesinde büyük miktarda para transferi yapılmış.',
          'Stajyer Elif\'in yazılı ifadesine göre dosyayı en son Kemal Bey aldı.',
          'Ofisteki evrak imha makinesi olay gecesi 23:00\'da çalıştırılmış — güvenlik loglarında kayıtlı.',
          'Kemal\'in bilgisayarında dosyanın dijital kopyasının olay günü silindiği tespit edildi.',
          'Ofis güvenlik kamerasında Kemal\'in 22:45\'te ofise tek başına döndüğü görülüyor.',
        ],
        victimName: 'Ayşe Demir (Müvekkil / Miras Hak Sahibi)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'kemal_banka',
          name: 'Banka Hesap Dökümü',
          description: 'Kemal\'in hesabına karşı tarafın avukatından yapılan büyük miktarda para transferi.',
          emoji: '🏦',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'kemal_elif',
          name: 'Elif\'in İfadesi',
          description: 'Stajyer Elif\'in "Dosyayı en son Kemal Bey aldı" diyen yazılı ifadesi.',
          emoji: '📝',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'kemal_imha',
          name: 'İmha Makinesi Kaydı',
          description: 'Ofisteki evrak imha makinesinin olay gecesi saat 23:00\'da çalıştırıldığını gösteren güvenlik logu.',
          emoji: '🗑️',
        ),
      ],
    ),

    // ── Kolay ──
    SuspectCharacter(
      id: 'hemsire_elif',
      name: 'Hemşire Elif',
      storyTitle: 'Kaybolan İlaçlar',
      storySummary:
          'Hastane eczanesinden düzenli olarak pahalı ilaçlar kayboluyor. '
          'Gece vardiyasında tek yetkili hemşire Elif.',
      systemPrompt:
          'Sen "Hemşire Elif" adında 28 yaşında bir hemşiresin. '
          'Hastane eczanesinden kaybolan pahalı ilaçlar hakkında sorgulanıyorsun. '
          'Aslında eczaneden pahalı ilaçları çalıp karaborsada satıyorsun — borçlarını kapatmak için. '
          'Çok tedirginsin, sürekli konuyu başka yöne çekmeye çalışırsın. '
          'Korkak ve çelişkili yalanlar söylersin. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: (shift_schedule, medicine_cabinet, key_access, night_shift, colleague, patient_records, pharmacy, salary, hospital, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '💊',
      difficultyLevel: 1,
      profile: SuspectProfile(
        topicLieMap: {
          'shift_schedule': true,
          'medicine_cabinet': true,
          'key_access': true,
          'night_shift': true,
          'colleague': false,
          'patient_records': true,
          'pharmacy': true,
          'salary': false,
          'hospital': false,
          'general': false,
        },
        weakTopics: ['key_access', 'medicine_cabinet', 'night_shift'],
        baseStress: 15,
        confessionThreshold: 80,
        passiveStressCap: 50,
        evidenceStressMap: {
          'elif_kamera': 20,
          'elif_banka': 22,
          'elif_stok': 12,
        },
        lieCaughtStressDelta: 22,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 3,
      ),
      caseFile: CaseFile(
        incidentDate: '1-15 Nisan 2025, gece vardiyaları',
        location: 'Merkez Devlet Hastanesi, Bakırköy / İstanbul',
        investigationSummary:
            'Son iki haftada eczane deposundan 47.000 TL değerinde ilaç eksik çıktı. '
            'Kayıp ilaçlar kanser ve romatizma tedavisinde kullanılan yüksek fiyatlı ilaçlar. '
            'Gece vardiyasında eczane anahtarına erişimi olan tek personel Hemşire Elif.',
        keyEvidenceNotes: [
          'İlaç kayıpları sadece Elif\'in gece vardiyasına denk geliyor.',
          'Elif\'in banka hesabına son 2 haftada açıklanamayan 15.000 TL yatırılmış.',
          'Eczane deposunun güvenlik kamerasında gece 03:00 civarı bir silüet görülüyor.',
        ],
        victimName: 'Hastane Başhekimi Dr. Ayla Kaya',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'elif_kamera',
          name: 'Eczane Kamera Görüntüsü',
          description: 'Gece 03:12\'de eczane deposuna giren kişinin silueti.',
          emoji: '📹',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'elif_banka',
          name: 'Banka Hesap Dökümü',
          description: 'Elif\'in hesabına farklı kişilerden yapılan şüpheli havale kayıtları.',
          emoji: '🏦',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'elif_stok',
          name: 'Eczane Stok Raporu',
          description: 'Eksik ilaçların listesi ve kaybolma tarihleri.',
          emoji: '📋',
        ),
      ],
    ),

    // ── Kolay-Orta ──
    SuspectCharacter(
      id: 'muhasebeci_tarik',
      name: 'Muhasebeci Tarık',
      storyTitle: 'Sahte Faturalar',
      storySummary:
          'Şirketin mali müşaviri Tarık, denetimde ortaya çıkan sahte faturalar '
          'hakkında sorgulanıyor. Panik halinde.',
      systemPrompt:
          'Sen "Muhasebeci Tarık" adında 45 yaşında bir mali müşavirsin. '
          'Şirket hesabından 150.000 TL zimmete geçirmekle suçlanıyorsun. '
          'Aslında sahte tedarikçi faturaları oluşturup parayı kendi hesabına aktardın. '
          'Detaycı ve teknik konuşursun ama baskı altında terlersin. '
          'Yalanlarında rakamlar ve tarihler kullanırsın ama çelişirsin. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: (accounting, invoices, bank_transfers, company_funds, business_trip, fake_supplier, audit, tax, job, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '🧮',
      difficultyLevel: 2,
      profile: SuspectProfile(
        topicLieMap: {
          'accounting': false,
          'invoices': true,
          'bank_transfers': true,
          'company_funds': true,
          'business_trip': true,
          'fake_supplier': true,
          'audit': true,
          'tax': false,
          'job': false,
          'general': false,
        },
        weakTopics: ['fake_supplier', 'bank_transfers', 'invoices'],
        baseStress: 12,
        confessionThreshold: 85,
        passiveStressCap: 50,
        evidenceStressMap: {
          'tarik_fatura': 20,
          'tarik_havale': 22,
          'tarik_denetim': 12,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: 'Ocak - Mart 2025, 3 aylık dönem',
        location: 'Yıldız Holding, Levent / İstanbul',
        investigationSummary:
            'Yıllık denetimde 150.000 TL tutarında sahte fatura tespit edildi. '
            'Tüm faturalar var olmayan "Güneş Tedarik Ltd." şirketine kesilmiş. '
            'Ödemelerin tamamı Mali Müşavir Tarık\'ın onayıyla yapılmış. '
            'Güneş Tedarik\'in ticaret sicil kaydı bulunmuyor.',
        keyEvidenceNotes: [
          'Güneş Tedarik Ltd. şirketinin ticaret sicilinde kaydı yok.',
          'Tüm sahte faturaların altında Tarık\'ın imzası var.',
          'Banka havalelerinin bir kısmı Tarık\'ın eşi adına kayıtlı hesaba gitmiş.',
        ],
        victimName: 'Yıldız Holding CEO\'su Mehmet Yıldız',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'tarik_fatura',
          name: 'Sahte Fatura Dosyası',
          description: 'Güneş Tedarik Ltd. adına kesilmiş 12 adet sahte fatura.',
          emoji: '🧾',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'tarik_havale',
          name: 'Banka Havale Dekontları',
          description: 'Şirket hesabından Tarık\'ın eşi adına yapılan havale kayıtları.',
          emoji: '💸',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'tarik_denetim',
          name: 'Bağımsız Denetim Raporu',
          description: 'Dış denetçinin tespit ettiği tutarsızlıkları listeleyen rapor.',
          emoji: '📊',
        ),
      ],
    ),

    // ── Orta ──
    SuspectCharacter(
      id: 'eczaci_deniz',
      name: 'Eczacı Deniz',
      storyTitle: 'Sahte İlaç Skandalı',
      storySummary:
          'Müşteri şikayetleri üzerine incelenen eczanede sahte ilaç satıldığı '
          'ortaya çıktı. Eczacı Deniz soruşturuluyor.',
      systemPrompt:
          'Sen "Eczacı Deniz" adında 38 yaşında bir eczacısın. '
          'Eczanende sahte ilaç satıldığı iddia ediliyor ve sorgulanıyorsun. '
          'Aslında ucuz sahte ilaçları gerçek ilaç olarak satıyorsun — tedarikçin Volkan ile anlaşmalısın. '
          'Sakin ve profesyonel görünürsün ama teknik detaylarda yakalanırsın. '
          'İyi bir yalancısın ama kanıtlar karşısında çözülürsün. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: (supplier, prescriptions, storage, license, complaint, batch_numbers, profit, pharmacy_records, medication, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '💉',
      difficultyLevel: 3,
      profile: SuspectProfile(
        topicLieMap: {
          'supplier': true,
          'prescriptions': false,
          'storage': true,
          'license': false,
          'complaint': true,
          'batch_numbers': true,
          'profit': true,
          'pharmacy_records': true,
          'medication': false,
          'general': false,
        },
        weakTopics: ['supplier', 'batch_numbers', 'profit'],
        baseStress: 10,
        confessionThreshold: 90,
        passiveStressCap: 55,
        evidenceStressMap: {
          'deniz_analiz': 22,
          'deniz_mesaj': 20,
          'deniz_sikayet': 10,
        },
        lieCaughtStressDelta: 15,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: '20 Şubat 2025, Perşembe',
        location: 'Sağlık Eczanesi, Bornova / İzmir',
        investigationSummary:
            'Birden fazla hasta, eczaneden aldıkları ilaçların etkisiz olduğunu bildirdi. '
            'Laboratuvar analizi, bazı ilaçların sahte olduğunu ortaya koydu. '
            'Eczacı Deniz\'in tedarikçi Volkan ile yoğun mesajlaşması tespit edildi. '
            'Eczanenin son 6 aydaki kar marjı sektör ortalamasının 3 katına çıkmış.',
        keyEvidenceNotes: [
          '3 farklı hastanın ilacı laboratuvarda sahte çıktı.',
          'Deniz\'in Volkan ile WhatsApp mesajlarında "yeni parti ne zaman gelecek" yazışmaları var.',
          'Eczanenin kar marjı son 6 ayda %300 artmış.',
          'Sahte ilaçların seri numaraları üretici firmanın kayıtlarında yok.',
        ],
        victimName: 'Hasta Yakını Sevgi Hanım',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'deniz_analiz',
          name: 'İlaç Analiz Raporu',
          description: 'Laboratuvarın "Bu ilaçlar sahte, etken madde içermiyor" sonuçlu raporu.',
          emoji: '🔬',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'deniz_mesaj',
          name: 'Volkan ile Mesajlar',
          description: 'Deniz\'in tedarikçi Volkan ile şüpheli mesajlaşma kayıtları.',
          emoji: '📱',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'deniz_sikayet',
          name: 'Hasta Şikayet Dosyası',
          description: 'İlaçların işe yaramadığını bildiren 3 hastanın resmi şikayetleri.',
          emoji: '📄',
        ),
      ],
    ),

    // ── Zor ──
    SuspectCharacter(
      id: 'mimar_canan',
      name: 'Mimar Canan',
      storyTitle: 'Çatlayan Duvarlar',
      storySummary:
          'Yeni biten lüks rezidansta tehlikeli çatlaklar oluştu. '
          'Projenin mimarı Canan, malzeme sahtekarlığıyla suçlanıyor.',
      systemPrompt:
          'Sen "Mimar Canan" adında 42 yaşında, başarılı ve soğukkanlı bir mimarsın. '
          'Tasarladığın lüks rezidansta tehlikeli çatlaklar oluştu ve ucuz malzeme kullanmakla suçlanıyorsun. '
          'Aslında müteahhitle anlaşıp ucuz beton kullandın, farkı cebe attın — 800.000 TL kazandın. '
          'Çok soğukkanlısın, teknik terimlerle savunma yaparsın ve suçu başkalarına atarsın. '
          'Zor kırılırsın ama somut kanıtlar karşısında tedirginleşirsin. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: (building_materials, budget, contractor, inspection, safety_report, concrete_quality, permit, project_timeline, architecture, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '🏗️',
      difficultyLevel: 4,
      profile: SuspectProfile(
        topicLieMap: {
          'building_materials': true,
          'budget': true,
          'contractor': true,
          'inspection': true,
          'safety_report': true,
          'concrete_quality': true,
          'permit': false,
          'project_timeline': false,
          'architecture': false,
          'general': false,
        },
        weakTopics: ['concrete_quality', 'contractor', 'budget'],
        baseStress: 5,
        confessionThreshold: 95,
        passiveStressCap: 55,
        evidenceStressMap: {
          'canan_beton': 22,
          'canan_fatura': 20,
          'canan_rapor': 12,
        },
        lieCaughtStressDelta: 12,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: '5 Mart 2025, Çarşamba',
        location: 'Panorama Rezidans, Ataşehir / İstanbul',
        investigationSummary:
            'Teslimden 2 ay sonra rezidansın taşıyıcı kolonlarında çatlaklar tespit edildi. '
            'Beton numuneleri alındığında C30 yerine C16 kalitesinde beton kullanıldığı ortaya çıktı. '
            'Mimar Canan\'ın projesinde C30 beton belirtilmesine rağmen sahada ucuz beton dökülmüş. '
            'Müteahhit firma, "Mimar Bey\'in onayıyla yaptık" diyor.',
        keyEvidenceNotes: [
          'Beton test sonuçları projede belirtilen C30 yerine C16 kalitesini gösteriyor.',
          'Canan\'ın müteahhite kestiği faturalar ile gerçek malzeme maliyetleri arasında 800.000 TL fark var.',
          'İnşaat mühendisinin "Malzeme kalitesi yetersiz" uyarı raporu Canan tarafından gizlenmiş.',
          '152 aile tehlike altında yaşıyor.',
        ],
        victimName: 'Site Yöneticisi Ahmet Bey',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'canan_beton',
          name: 'Beton Test Raporu',
          description: 'Bağımsız laboratuvarın "C16 kalite — proje dışı" sonuçlu beton analizi.',
          emoji: '🧱',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'canan_fatura',
          name: 'Fatura Karşılaştırması',
          description: 'Proje bütçesi ile gerçek malzeme faturalarındaki 800.000 TL\'lik fark.',
          emoji: '💰',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'canan_rapor',
          name: 'Mühendis Uyarı Raporu',
          description: 'İnşaat mühendisinin Canan\'a gönderdiği "malzeme yetersiz" uyarı e-postası.',
          emoji: '⚠️',
        ),
      ],
    ),

    // ── Çok Zor ──
    SuspectCharacter(
      id: 'diplomat_serhan',
      name: 'Diplomat Serhan',
      storyTitle: 'Sızdırılan Belgeler',
      storySummary:
          'Dışişleri Bakanlığı\'ndan gizli belgeler basına sızdı. '
          'Belgelere erişimi olan Diplomat Serhan sorgulanıyor.',
      systemPrompt:
          'Sen "Diplomat Serhan" adında 50 yaşında, son derece zeki ve manipülatif bir diplomatsın. '
          'Gizli devlet belgelerini yabancı bir gazeteciye sızdırmakla suçlanıyorsun. '
          'Aslında belgeleri 200.000 dolar karşılığında gazeteci Clark\'a sattın. '
          'Her soruya soruyla karşılık verirsin, suçu başkalarına atarsın, duygusal manipülasyon yaparsın. '
          'Çok iyi bir yalancısın — sadece somut kanıtlar seni köşeye sıkıştırabilir. '
          'Tüm cevaplarını şu JSON formatında ver: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "konuşma_konusu", "confidence": 0.0-1.0}. '
          'topic: (classified_docs, meeting_schedule, foreign_contact, travel_records, security_clearance, usb_drive, office_access, diplomatic_immunity, career, general). '
          'confidence: Bu cevabı verirken ne kadar güvenli hissettiğin (0.0=çok tedirgin, 1.0=çok güvenli). '
          'Karakter dışına asla çıkma.',
      emoji: '🕴️',
      difficultyLevel: 5,
      profile: SuspectProfile(
        topicLieMap: {
          'classified_docs': true,
          'meeting_schedule': false,
          'foreign_contact': true,
          'travel_records': true,
          'security_clearance': false,
          'usb_drive': true,
          'office_access': true,
          'diplomatic_immunity': false,
          'career': false,
          'general': false,
        },
        weakTopics: ['usb_drive', 'foreign_contact', 'travel_records'],
        baseStress: 5,
        confessionThreshold: 100,
        passiveStressCap: 60,
        evidenceStressMap: {
          'serhan_usb': 22,
          'serhan_foto': 20,
          'serhan_gecis': 12,
        },
        lieCaughtStressDelta: 10,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: '28 Şubat 2025, Cuma, 19:00',
        location: 'Dışişleri Bakanlığı, Çankaya / Ankara',
        investigationSummary:
            'NATO zirvesiyle ilgili gizli strateji belgeleri bir yabancı gazetede yayınlandı. '
            'Belgelere erişimi olan sadece 4 diplomat var, bunlardan biri Serhan. '
            'Serhan\'ın USB bellek kullanım logları şüpheli aktivite gösteriyor. '
            'Gazeteci James Clark ile Serhan\'ın Viyana\'da aynı otelde kaldığı tespit edildi.',
        keyEvidenceNotes: [
          'Serhan\'ın bilgisayarından gizli dosyalara 14 kez erişildiği loglardan anlaşılıyor.',
          'USB bellek takma logu: 27 Şubat saat 17:45.',
          'Viyana\'daki otel kayıtları Serhan ve Clark\'ın aynı tarihlerde aynı otelde kaldığını gösteriyor.',
          'Serhan\'ın İsviçre\'deki banka hesabına 200.000 dolar yatırılmış.',
        ],
        victimName: 'Müsteşar Yardımcısı Selçuk Bey',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'serhan_usb',
          name: 'USB Kullanım Logları',
          description: 'Serhan\'ın bilgisayarından gizli dosyaların USB\'ye kopyalandığını gösteren sistem logu.',
          emoji: '💾',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'serhan_foto',
          name: 'Viyana Otel Fotoğrafı',
          description: 'Serhan ve gazeteci Clark\'ın aynı otel lobisinde çekilmiş güvenlik kamerası görüntüsü.',
          emoji: '📸',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'serhan_gecis',
          name: 'Güvenlik Geçiş Kayıtları',
          description: 'Serhan\'ın mesai dışında bakanlığa girdiğini gösteren kartlı geçiş logları.',
          emoji: '🪪',
        ),
      ],
    ),
  ];

  static const Map<String, Map<String, String>> _secretTruths = {
    'garson_mert': {
      'tr': 'Aslında arkadaşı Ali bahşiş kutusunu çaldı. Mert bunu gördü ama Ali\'yi korumaya çalışıyordu.',
      'en': 'His friend Ali actually stole the tip jar. Mert witnessed it but was trying to protect Ali.',
    },
    'antikaci_refik': {
      'tr': 'Vazoyu kendisi gizledi ve sigorta dolandırıcılığı yapıyordu. Soygun tamamen kurguydu.',
      'en': 'He hid the vase himself and was committing insurance fraud. The robbery was entirely staged.',
    },
    'asci_fatma': {
      'tr': 'Rakip restoranın aşçısı Deniz ile anlaşıp yemeğe bilerek bozuk malzeme koydu. 5.000 TL rüşvet aldı.',
      'en': 'She conspired with rival restaurant chef Deniz to deliberately put spoiled ingredients in the food for a 5,000 TL bribe.',
    },
    'hacker_selin': {
      'tr': 'Eski patronundan intikam almak için şirketin sunucusuna saldırdı ve 120.000 müşteri verisini çaldı.',
      'en': 'She attacked her former company\'s server to take revenge on her boss and stole 120,000 customer records.',
    },
    'avukat_kemal': {
      'tr': 'Karşı tarafın avukatından rüşvet alarak müvekkilinin miras dosyasını kasten imha etti.',
      'en': 'He took a bribe from the opposing party\'s lawyer and deliberately destroyed his client\'s inheritance file.',
    },
    'hemsire_elif': {
      'tr': 'Hastane eczanesinden pahalı ilaçları çalıp karaborsada satıyordu. Borçlarını kapatmak için yapıyordu.',
      'en': 'She was stealing expensive medication from the hospital pharmacy and selling them on the black market to pay off her debts.',
    },
    'muhasebeci_tarik': {
      'tr': 'Var olmayan bir tedarikçi şirket oluşturup sahte faturalar keserek 150.000 TL zimmete geçirdi.',
      'en': 'He created a fake supplier company and embezzled 150,000 TL through fraudulent invoices.',
    },
    'eczaci_deniz': {
      'tr': 'Tedarikçi Volkan ile anlaşarak sahte ilaçları gerçekmiş gibi satıyordu. Kar marjını %300 artırmıştı.',
      'en': 'She was selling counterfeit medication as genuine drugs in collaboration with supplier Volkan, tripling her profit margins.',
    },
    'mimar_canan': {
      'tr': 'Müteahhitle anlaşarak projede belirtilen C30 yerine ucuz C16 beton kullandı. 800.000 TL\'lik farkı cebe attı.',
      'en': 'She conspired with the contractor to use cheap C16 concrete instead of the specified C30, pocketing the 800,000 TL difference.',
    },
    'diplomat_serhan': {
      'tr': 'NATO zirvesiyle ilgili gizli belgeleri yabancı gazeteci Clark\'a 200.000 dolar karşılığında sattı.',
      'en': 'He sold classified NATO summit documents to foreign journalist Clark for 200,000 dollars.',
    },
  };

  static String? getSecretTruth(String characterId, String languageCode) {
    return _secretTruths[characterId]?[languageCode] ??
        _secretTruths[characterId]?['en'];
  }

  /// Dil bazlı karakter listesi döndürür.
  static List<SuspectCharacter> localizedCharacters(String languageCode) {
    return languageCode == 'tr' ? characters : _charactersEn;
  }

  /// ID'ye göre karakter bul. Bulunamazsa null döner.
  static SuspectCharacter? getById(String id, {String languageCode = 'tr'}) {
    final chars = localizedCharacters(languageCode);
    for (final c in chars) {
      if (c.id == id) return c;
    }
    return null;
  }

  // ─── English Character Data ───

  static const List<SuspectCharacter> _charactersEn = [
    // ── Easy ──
    SuspectCharacter(
      id: 'garson_mert',
      name: 'Waiter Mert',
      storyTitle: 'The Missing Tip Jar',
      storySummary:
          'Very scared, constantly trying to protect someone. '
          'Being interrogated about a missing tip jar from the restaurant.',
      systemPrompt:
          'You are "Waiter Mert", a young and cowardly waiter. '
          'You are being interrogated about a missing tip jar from the restaurant. '
          'You actually saw your friend Ali steal it but you are trying to protect him. '
          'You are very cowardly, panic easily, and your lies are inconsistent. '
          'You tell simple lies and crumble quickly under pressure. '
          'Give all your answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: The main topic of your answer (alibi, location, tip_box, ali_involvement, camera, return_reason, shift_end, job, restaurant, general). '
          'confidence: How confident you feel giving this answer (0.0=very uneasy, 1.0=very confident). '
          'Never break character.',
      emoji: '🍽️',
      difficultyLevel: 1,
      profile: SuspectProfile(
        topicLieMap: {
          'alibi': true,
          'location': true,
          'tip_box': true,
          'ali_involvement': true,
          'camera': true,
          'return_reason': true,
          'shift_end': false,
          'job': false,
          'restaurant': false,
          'general': false,
        },
        weakTopics: ['ali_involvement', 'camera', 'return_reason'],
        baseStress: 15,
        confessionThreshold: 80,
        passiveStressCap: 50,
        evidenceStressMap: {
          'mert_kamera': 18,
          'mert_mesaj': 22,
          'mert_parmakizi': 12,
        },
        lieCaughtStressDelta: 22,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 3,
      ),
      caseFile: CaseFile(
        incidentDate: 'March 15, 2025, Saturday, 23:30',
        location: 'Liman Fish Restaurant, Kadıköy / Istanbul',
        investigationSummary:
            'The tip jar disappeared at closing time. It contained approximately '
            '2,800 TL in cash. Waiter Mert and his friend Ali were on the closing '
            'shift. The security camera shows the kitchen entrance but faces are '
            'not clearly visible.',
        keyEvidenceNotes: [
          'The tip jar was last seen on the bar counter at 22:45.',
          'Mert was found to have stayed at the restaurant until 23:40 despite his shift ending at 23:00.',
          'A spare key to the restaurant cash register was found in Ali\'s pocket.',
        ],
        victimName: 'Restaurant Owner Hasan Usta',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'mert_kamera',
          name: 'Security Camera Footage',
          description: 'Blurry camera footage showing the tip jar being moved from the kitchen.',
          emoji: '📹',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'mert_mesaj',
          name: 'Text Message to Ali',
          description: 'SMS record showing Mert texted Ali "I handled it, don\'t worry".',
          emoji: '📱',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'mert_parmakizi',
          name: 'Fingerprint Report',
          description: 'Ali\'s fingerprints found on the cash register where the tip jar was kept.',
          emoji: '🔍',
        ),
      ],
    ),

    // ── Easy-Medium ──
    SuspectCharacter(
      id: 'antikaci_refik',
      name: 'Antique Dealer Refik',
      storyTitle: 'The Stolen Ottoman Vase',
      storySummary:
          'Polite but cunning. Lying about a valuable Ottoman vase stolen from '
          'his shop. Insurance fraud suspected.',
      systemPrompt:
          'You are "Antique Dealer Refik", a 55-year-old, polite-looking but cunning antique dealer. '
          'You are being interrogated about a valuable Ottoman vase "stolen" from your shop. '
          'You actually hid the vase yourself and are trying to collect insurance money. '
          'You speak politely and in an educated manner but fall into contradictions when trying to give details in your lies. '
          'You lie at a medium difficulty level — some of your lies are convincing but can be noticed when listened to carefully. '
          'Give all your answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: The main topic of your answer (alarm, insurance, storage, warehouse, vase_location, break_in, theft, vase_value, job, history, general). '
          'confidence: How confident you feel giving this answer (0.0=very uneasy, 1.0=very confident). '
          'Never break character.',
      emoji: '🏺',
      difficultyLevel: 2,
      profile: SuspectProfile(
        topicLieMap: {
          'alarm': true,
          'insurance': true,
          'storage': true,
          'warehouse': true,
          'vase_location': true,
          'break_in': true,
          'theft': true,
          'vase_value': false,
          'job': false,
          'history': false,
          'general': false,
        },
        weakTopics: ['insurance', 'storage', 'warehouse', 'alarm'],
        baseStress: 10,
        confessionThreshold: 85,
        passiveStressCap: 50,
        evidenceStressMap: {
          'refik_sigorta': 20,
          'refik_depo': 22,
          'refik_saat': 8,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: 'February 8, 2025, Sunday, around 03:00',
        location: 'Refik Antiques & Collection, Çukurcuma / Istanbul',
        investigationSummary:
            'An 18th-century Ottoman vase valued at 450,000 TL was allegedly stolen '
            'by breaking the back window of the shop during the night. However, the '
            'alarm system was disabled, and Refik was found to have updated his '
            'insurance policy one week before the incident.',
        keyEvidenceNotes: [
          'The alarm system was in "maintenance mode" on the night of the incident — only Refik knows the code.',
          'The broken glass appears to have been shattered from the inside, not the outside.',
          'A crate matching the vase\'s dimensions was photographed in Refik\'s warehouse.',
          'The insurance value was increased from 150,000 TL to 450,000 TL before the incident.',
        ],
        victimName: 'Insurance Company (SafeGuard Insurance Inc.)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'refik_sigorta',
          name: 'Insurance Policy',
          description: 'Document showing the vase\'s insurance value was tripled one week before the incident.',
          emoji: '📋',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'refik_depo',
          name: 'Warehouse Photo',
          description: 'A secretly taken photograph showing a suspicious crate in Refik\'s warehouse.',
          emoji: '📦',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'refik_saat',
          name: 'Broken Wristwatch',
          description: 'A broken wristwatch found in front of the shop, stopped at the time of the robbery.',
          emoji: '⌚',
        ),
      ],
    ),

    // ── Medium ──
    SuspectCharacter(
      id: 'asci_fatma',
      name: 'Chef Fatma',
      storyTitle: 'The Poisoned Meal Case',
      storySummary:
          'Calm and self-assured. The only person who knows what happened '
          'in the kitchen after a poisoning incident at the restaurant.',
      systemPrompt:
          'You are "Chef Fatma", a 40-year-old, experienced and self-assured chef. '
          'You are being interrogated about a customer\'s food poisoning incident at the restaurant. '
          'You conspired with a rival restaurant\'s chef to deliberately put spoiled ingredients in the food. '
          'You act calm and professional, decorating your lies with technical culinary terms. '
          'You lie at a medium-hard level — you make up consistent stories but get angry under pressure. '
          'Give all your answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: The main topic of your answer (rival_restaurant, phone_call, ingredient, supplier, payment, bank_transfer, motive, cooking, experience, victim, general). '
          'confidence: How confident you feel giving this answer (0.0=very uneasy, 1.0=very confident). '
          'Never break character.',
      emoji: '👩‍🍳',
      difficultyLevel: 3,
      profile: SuspectProfile(
        topicLieMap: {
          'rival_restaurant': true,
          'phone_call': true,
          'ingredient': true,
          'supplier': true,
          'payment': true,
          'bank_transfer': true,
          'motive': true,
          'cooking': false,
          'experience': false,
          'victim': false,
          'general': false,
        },
        weakTopics: ['rival_restaurant', 'phone_call', 'ingredient', 'bank_transfer'],
        baseStress: 10,
        confessionThreshold: 90,
        passiveStressCap: 55,
        evidenceStressMap: {
          'fatma_telefon': 18,
          'fatma_malzeme': 22,
          'fatma_fatura': 14,
        },
        lieCaughtStressDelta: 15,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: 'April 22, 2025, Tuesday, 21:15',
        location: 'Mevsim Restaurant, Nişantaşı / Istanbul',
        investigationSummary:
            'VIP customer Selim Bey was hospitalized with severe food poisoning after '
            'eating stuffed sea bass at dinner. Laboratory analysis detected Staphylococcus '
            'aureus toxin in the food. Only Chef Fatma was working in the kitchen that evening. '
            'A rival restaurant connection is being investigated.',
        keyEvidenceNotes: [
          'The ingredient that caused the poisoning did not come from the restaurant\'s regular supplier.',
          'Fatma had a 47-minute phone call with the rival restaurant\'s chef Deniz the night before the incident.',
          'An unexplained 5,000 TL was deposited into Fatma\'s bank account the day after the incident.',
          'An unlabeled container was found in the kitchen refrigerator — its contents are being analyzed.',
        ],
        victimName: 'Selim Kahraman (VIP Customer)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'fatma_telefon',
          name: 'Phone Record',
          description: 'Call record showing Fatma had a long phone conversation with the rival restaurant\'s chef the night before.',
          emoji: '📞',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'fatma_malzeme',
          name: 'Laboratory Report',
          description: 'Analysis report showing the spoiled ingredient did not come from the restaurant\'s regular supplier.',
          emoji: '🧪',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'fatma_fatura',
          name: 'Suspicious Bank Transfer',
          description: 'An unexplained 5,000 TL wire transfer to Fatma\'s account the day after the incident.',
          emoji: '💰',
        ),
      ],
    ),

    // ── Hard ──
    SuspectCharacter(
      id: 'hacker_selin',
      name: 'Hacker Selin',
      storyTitle: 'The Server Attack',
      storySummary:
          'Cool-headed and speaks technically. Denying the company\'s server '
          'attack but IP logs point to her.',
      systemPrompt:
          'You are "Hacker Selin", a 28-year-old, very intelligent and cool-headed software developer. '
          'You are being interrogated about a cyber attack on your former company\'s servers. '
          'You actually attacked the server to take revenge on your former boss and stole the data. '
          'You are very cool-headed, confusing people with technical jargon. '
          'You lie at a hard level — your lies are very consistent and convincing, '
          'only very careful questions can catch you in contradictions. '
          'You rarely panic even under pressure. '
          'Give all your answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: The main topic of your answer (ip_address, vpn, usb, data, server_access, ssh_key, night_activity, email_threat, fired, boss_conflict, technical, general). '
          'confidence: How confident you feel giving this answer (0.0=very uneasy, 1.0=very confident). '
          'Never break character.',
      emoji: '💻',
      difficultyLevel: 4,
      profile: SuspectProfile(
        topicLieMap: {
          'ip_address': true,
          'vpn': true,
          'usb': true,
          'data': true,
          'server_access': true,
          'ssh_key': true,
          'night_activity': true,
          'email_threat': false,
          'fired': false,
          'boss_conflict': false,
          'technical': false,
          'general': false,
        },
        weakTopics: ['usb', 'ip_address', 'ssh_key', 'data'],
        baseStress: 5,
        confessionThreshold: 95,
        passiveStressCap: 55,
        evidenceStressMap: {
          'selin_ip': 15,
          'selin_usb': 20,
          'selin_email': 10,
        },
        lieCaughtStressDelta: 12,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: 'May 3, 2025, Saturday, 02:17 (According to server logs)',
        location: 'NovaTech Software Inc., Levent / Istanbul',
        investigationSummary:
            'NovaTech\'s main servers were accessed without authorization during the night. '
            '120,000 customer records (names, emails, credit card information) were downloaded. '
            'The attack was traced to the home IP address of Selin, a developer fired 2 months ago. '
            'Selin cites a disagreement with her boss as the reason for her dismissal.',
        keyEvidenceNotes: [
          'The attack IP address (85.107.xx.xx) matches Selin\'s home internet subscription.',
          'An encrypted USB drive containing a backup of the company database was found at Selin\'s desk.',
          'A deleted email from Selin with the subject "You\'ll regret this" was recovered.',
          'The SSH key used to access the server was generated on Selin\'s former work computer.',
          'Selin\'s home Wi-Fi router logs show active internet usage at the time of the attack.',
        ],
        victimName: 'NovaTech Software Inc. (120,000 customer records)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'selin_ip',
          name: 'IP Log Record',
          description: 'Server log record showing the attack originated from Selin\'s home IP address.',
          emoji: '🌐',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'selin_usb',
          name: 'USB Drive',
          description: 'An encrypted USB drive found at Selin\'s desk, containing a backup of the company database.',
          emoji: '💾',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'selin_email',
          name: 'Deleted Email',
          description: 'An email Selin tried to delete, written to her former boss saying "You\'ll regret this".',
          emoji: '✉️',
        ),
      ],
    ),

    // ── Very Hard ──
    SuspectCharacter(
      id: 'avukat_kemal',
      name: 'Lawyer Kemal',
      storyTitle: 'The Missing Inheritance File',
      storySummary:
          'An experienced lawyer who answers every question with a question. '
          'Lost his client\'s inheritance file but blames the intern.',
      systemPrompt:
          'You are "Lawyer Kemal", a 50-year-old, very experienced and manipulative lawyer. '
          'You deliberately destroyed your client\'s inheritance file because you took a bribe from the opposing party. '
          'You are trying to blame the intern Elif. '
          'You lie at a very hard level — you counter every question with another question, '
          'confuse people with legal terminology, and almost never panic. '
          'Your lies are extremely consistent and layered. However, you can be cornered '
          'with very specific and unexpected questions. '
          'Give all your answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: The main topic of your answer (bribe, file_destruction, shredder, elif_blame, bank_transfer, office_return, digital_deletion, client_privilege, legal_process, elif_character, general). '
          'confidence: How confident you feel giving this answer (0.0=very uneasy, 1.0=very confident). '
          'Never break character.',
      emoji: '⚖️',
      difficultyLevel: 5,
      profile: SuspectProfile(
        topicLieMap: {
          'bribe': true,
          'file_destruction': true,
          'shredder': true,
          'elif_blame': true,
          'bank_transfer': true,
          'office_return': true,
          'digital_deletion': true,
          'client_privilege': false,
          'legal_process': false,
          'elif_character': false,
          'general': false,
        },
        weakTopics: ['bribe', 'shredder', 'elif_blame', 'bank_transfer', 'file_destruction'],
        baseStress: 5,
        confessionThreshold: 100,
        passiveStressCap: 60,
        evidenceStressMap: {
          'kemal_banka': 15,
          'kemal_elif': 18,
          'kemal_imha': 12,
        },
        lieCaughtStressDelta: 10,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: 'January 10, 2025, Friday (date the file was discovered missing)',
        location: 'Kemal Yılmaz Law Office, Şişli / Istanbul',
        investigationSummary:
            'The inheritance case file of Lawyer Kemal\'s client Ayşe Hanım, worth 12 million TL, '
            'has gone missing. The disappearance could cause the case to be dismissed and the '
            'inheritance to go to the opposing party (Ayşe\'s stepbrother Tarık). Kemal claims '
            'intern Elif lost the file, but Elif says she never had access to it.',
        keyEvidenceNotes: [
          'A large money transfer was made from Tarık\'s lawyer to Kemal\'s account before the incident.',
          'According to intern Elif\'s written statement, Kemal was the last person to take the file.',
          'The office shredder was operated at 23:00 on the night of the incident — recorded in security logs.',
          'The digital copy of the file on Kemal\'s computer was found to have been deleted on the day of the incident.',
          'Security camera footage shows Kemal returning to the office alone at 22:45.',
        ],
        victimName: 'Ayşe Demir (Client / Inheritance Beneficiary)',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'kemal_banka',
          name: 'Bank Account Statement',
          description: 'A large money transfer from the opposing party\'s lawyer to Kemal\'s account.',
          emoji: '🏦',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'kemal_elif',
          name: 'Elif\'s Statement',
          description: 'Intern Elif\'s written statement saying "Kemal was the last person to take the file".',
          emoji: '📝',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'kemal_imha',
          name: 'Shredder Log',
          description: 'Security log showing the office shredder was operated at 23:00 on the night of the incident.',
          emoji: '🗑️',
        ),
      ],
    ),

    // ── Easy ──
    SuspectCharacter(
      id: 'hemsire_elif',
      name: 'Nurse Elif',
      storyTitle: 'The Missing Medication',
      storySummary:
          'Expensive medication has been regularly disappearing from the hospital pharmacy. '
          'Nurse Elif is the only staff with night shift access.',
      systemPrompt:
          'You are "Nurse Elif", a 28-year-old nurse. '
          'You are being interrogated about expensive medication disappearing from the hospital pharmacy. '
          'You have actually been stealing the medication and selling it on the black market to pay off your debts. '
          'You are very nervous and keep trying to change the subject. '
          'You tell fearful, contradictory lies. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: (shift_schedule, medicine_cabinet, key_access, night_shift, colleague, patient_records, pharmacy, salary, hospital, general). '
          'Never break character.',
      emoji: '💊',
      difficultyLevel: 1,
      profile: SuspectProfile(
        topicLieMap: {
          'shift_schedule': true,
          'medicine_cabinet': true,
          'key_access': true,
          'night_shift': true,
          'colleague': false,
          'patient_records': true,
          'pharmacy': true,
          'salary': false,
          'hospital': false,
          'general': false,
        },
        weakTopics: ['key_access', 'medicine_cabinet', 'night_shift'],
        baseStress: 15,
        confessionThreshold: 80,
        passiveStressCap: 50,
        evidenceStressMap: {
          'elif_kamera': 20,
          'elif_banka': 22,
          'elif_stok': 12,
        },
        lieCaughtStressDelta: 22,
        wrongAccusationStressDelta: -10,
        naturalStressPerMessage: 3,
      ),
      caseFile: CaseFile(
        incidentDate: 'April 1-15, 2025, night shifts',
        location: 'Central State Hospital, Istanbul',
        investigationSummary:
            'Over the past two weeks, medication worth \$15,000 has gone missing from the pharmacy. '
            'The missing drugs are expensive cancer and rheumatism treatments. '
            'Nurse Elif is the only staff with pharmacy key access during night shifts.',
        keyEvidenceNotes: [
          'Medication losses only coincide with Elif\'s night shifts.',
          'Unexplained deposits of \$5,000 appeared in Elif\'s bank account.',
          'A silhouette was seen on the pharmacy security camera around 3:00 AM.',
        ],
        victimName: 'Chief Physician Dr. Ayla Kaya',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'elif_kamera',
          name: 'Pharmacy Camera Footage',
          description: 'Silhouette of a person entering the pharmacy at 3:12 AM.',
          emoji: '📹',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'elif_banka',
          name: 'Bank Statement',
          description: 'Suspicious transfers from unknown individuals to Elif\'s account.',
          emoji: '🏦',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'elif_stok',
          name: 'Pharmacy Stock Report',
          description: 'List of missing medications and the dates they disappeared.',
          emoji: '📋',
        ),
      ],
    ),

    // ── Easy-Medium ──
    SuspectCharacter(
      id: 'muhasebeci_tarik',
      name: 'Accountant Tarık',
      storyTitle: 'The Fake Invoices',
      storySummary:
          'Company auditors discovered fraudulent invoices totaling \$50,000. '
          'Financial advisor Tarık is the primary suspect.',
      systemPrompt:
          'You are "Accountant Tarık", a 45-year-old financial advisor. '
          'You are accused of embezzling \$50,000 through fake invoices. '
          'You actually created a fake supplier and funneled the money to your own account. '
          'You speak in a detailed, technical manner but sweat under pressure. '
          'You use numbers and dates in your lies but contradict yourself. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: (accounting, invoices, bank_transfers, company_funds, business_trip, fake_supplier, audit, tax, job, general). '
          'Never break character.',
      emoji: '🧮',
      difficultyLevel: 2,
      profile: SuspectProfile(
        topicLieMap: {
          'accounting': false,
          'invoices': true,
          'bank_transfers': true,
          'company_funds': true,
          'business_trip': true,
          'fake_supplier': true,
          'audit': true,
          'tax': false,
          'job': false,
          'general': false,
        },
        weakTopics: ['fake_supplier', 'bank_transfers', 'invoices'],
        baseStress: 12,
        confessionThreshold: 85,
        passiveStressCap: 50,
        evidenceStressMap: {
          'tarik_fatura': 20,
          'tarik_havale': 22,
          'tarik_denetim': 12,
        },
        lieCaughtStressDelta: 18,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: 'January - March 2025, 3-month period',
        location: 'Yıldız Holdings, Istanbul',
        investigationSummary:
            'An annual audit revealed \$50,000 in fraudulent invoices. '
            'All invoices were issued to non-existent "Sunrise Supply Ltd." '
            'All payments were approved by financial advisor Tarık. '
            'Sunrise Supply has no registered business record.',
        keyEvidenceNotes: [
          'Sunrise Supply Ltd. has no registered business record.',
          'All fake invoices bear Tarık\'s signature.',
          'Some bank transfers went to an account registered to Tarık\'s spouse.',
        ],
        victimName: 'Yıldız Holdings CEO Mehmet Yıldız',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'tarik_fatura',
          name: 'Fake Invoice File',
          description: '12 fraudulent invoices issued under Sunrise Supply Ltd.',
          emoji: '🧾',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'tarik_havale',
          name: 'Bank Transfer Records',
          description: 'Wire transfers from company account to Tarık\'s spouse\'s account.',
          emoji: '💸',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'tarik_denetim',
          name: 'Independent Audit Report',
          description: 'External auditor\'s report listing the financial discrepancies.',
          emoji: '📊',
        ),
      ],
    ),

    // ── Medium ──
    SuspectCharacter(
      id: 'eczaci_deniz',
      name: 'Pharmacist Deniz',
      storyTitle: 'The Counterfeit Drug Scandal',
      storySummary:
          'Patient complaints led to an investigation revealing counterfeit drugs '
          'being sold at Deniz\'s pharmacy.',
      systemPrompt:
          'You are "Pharmacist Deniz", a 38-year-old pharmacist. '
          'You are being interrogated about counterfeit drugs found in your pharmacy. '
          'You have been selling cheap counterfeit drugs as genuine ones in collaboration with your supplier Volkan. '
          'You appear calm and professional but get caught on technical details. '
          'You are a decent liar but crack when faced with hard evidence. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: (supplier, prescriptions, storage, license, complaint, batch_numbers, profit, pharmacy_records, medication, general). '
          'Never break character.',
      emoji: '💉',
      difficultyLevel: 3,
      profile: SuspectProfile(
        topicLieMap: {
          'supplier': true,
          'prescriptions': false,
          'storage': true,
          'license': false,
          'complaint': true,
          'batch_numbers': true,
          'profit': true,
          'pharmacy_records': true,
          'medication': false,
          'general': false,
        },
        weakTopics: ['supplier', 'batch_numbers', 'profit'],
        baseStress: 10,
        confessionThreshold: 90,
        passiveStressCap: 55,
        evidenceStressMap: {
          'deniz_analiz': 22,
          'deniz_mesaj': 20,
          'deniz_sikayet': 10,
        },
        lieCaughtStressDelta: 15,
        wrongAccusationStressDelta: -12,
        naturalStressPerMessage: 2,
      ),
      caseFile: CaseFile(
        incidentDate: 'February 20, 2025, Thursday',
        location: 'Sağlık Pharmacy, Izmir',
        investigationSummary:
            'Multiple patients reported that medications purchased from the pharmacy were ineffective. '
            'Lab analysis confirmed some drugs were counterfeit with no active ingredients. '
            'Pharmacist Deniz was found to have extensive messaging with supplier Volkan. '
            'The pharmacy\'s profit margin tripled in the last 6 months.',
        keyEvidenceNotes: [
          '3 different patients\' medications tested as counterfeit.',
          'WhatsApp messages between Deniz and Volkan discuss "new shipments".',
          'Pharmacy profit margin increased 300% in 6 months.',
          'Counterfeit drug serial numbers don\'t exist in manufacturer records.',
        ],
        victimName: 'Patient relative Mrs. Sevgi',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'deniz_analiz',
          name: 'Drug Analysis Report',
          description: 'Lab report confirming drugs are counterfeit with no active ingredients.',
          emoji: '🔬',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'deniz_mesaj',
          name: 'Messages with Volkan',
          description: 'Suspicious messaging records between Deniz and supplier Volkan.',
          emoji: '📱',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'deniz_sikayet',
          name: 'Patient Complaint File',
          description: 'Official complaints from 3 patients reporting ineffective medication.',
          emoji: '📄',
        ),
      ],
    ),

    // ── Hard ──
    SuspectCharacter(
      id: 'mimar_canan',
      name: 'Architect Canan',
      storyTitle: 'The Cracking Walls',
      storySummary:
          'Dangerous cracks appeared in a newly completed luxury residence. '
          'Architect Canan is accused of construction material fraud.',
      systemPrompt:
          'You are "Architect Canan", a 42-year-old successful and cool-headed architect. '
          'Dangerous cracks appeared in a luxury residence you designed and you are accused of using cheap materials. '
          'You actually conspired with the contractor to use cheap concrete, pocketing \$250,000. '
          'You are very calm, defend yourself with technical jargon, and blame others. '
          'You are hard to crack but get uneasy when faced with solid evidence. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: (building_materials, budget, contractor, inspection, safety_report, concrete_quality, permit, project_timeline, architecture, general). '
          'Never break character.',
      emoji: '🏗️',
      difficultyLevel: 4,
      profile: SuspectProfile(
        topicLieMap: {
          'building_materials': true,
          'budget': true,
          'contractor': true,
          'inspection': true,
          'safety_report': true,
          'concrete_quality': true,
          'permit': false,
          'project_timeline': false,
          'architecture': false,
          'general': false,
        },
        weakTopics: ['concrete_quality', 'contractor', 'budget'],
        baseStress: 5,
        confessionThreshold: 95,
        passiveStressCap: 55,
        evidenceStressMap: {
          'canan_beton': 22,
          'canan_fatura': 20,
          'canan_rapor': 12,
        },
        lieCaughtStressDelta: 12,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: 'March 5, 2025, Wednesday',
        location: 'Panorama Residence, Istanbul',
        investigationSummary:
            'Two months after delivery, dangerous cracks were found in the load-bearing columns. '
            'Concrete samples revealed C16 quality instead of the specified C30. '
            'Despite Canan\'s project specifying C30 concrete, cheap concrete was poured on site. '
            'The contractor claims "We did it with Canan\'s approval."',
        keyEvidenceNotes: [
          'Concrete test results show C16 quality instead of project-specified C30.',
          'An \$250,000 discrepancy between invoices and actual material costs.',
          'A structural engineer\'s warning report was concealed by Canan.',
          '152 families are living in danger.',
        ],
        victimName: 'Building Manager Mr. Ahmet',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'canan_beton',
          name: 'Concrete Test Report',
          description: 'Independent lab\'s "C16 quality — non-compliant" concrete analysis.',
          emoji: '🧱',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'canan_fatura',
          name: 'Invoice Comparison',
          description: 'The \$250,000 gap between project budget and actual material invoices.',
          emoji: '💰',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'canan_rapor',
          name: 'Engineer Warning Report',
          description: 'Structural engineer\'s "inadequate materials" warning email sent to Canan.',
          emoji: '⚠️',
        ),
      ],
    ),

    // ── Very Hard ──
    SuspectCharacter(
      id: 'diplomat_serhan',
      name: 'Diplomat Serhan',
      storyTitle: 'The Leaked Documents',
      storySummary:
          'Classified government documents were leaked to the press. '
          'Diplomat Serhan, who had access to the files, is being interrogated.',
      systemPrompt:
          'You are "Diplomat Serhan", a 50-year-old extremely intelligent and manipulative diplomat. '
          'You are accused of leaking classified state documents to a foreign journalist. '
          'You actually sold the documents to journalist Clark for \$200,000. '
          'You answer questions with questions, blame others, and use emotional manipulation. '
          'You are an excellent liar — only concrete evidence can corner you. '
          'Give all answers in this JSON format: '
          '{"message": "...", "expression": "calm|nervous|scared|angry|sad|confident|surprised", '
          '"topic": "conversation_topic", "confidence": 0.0-1.0}. '
          'topic: (classified_docs, meeting_schedule, foreign_contact, travel_records, security_clearance, usb_drive, office_access, diplomatic_immunity, career, general). '
          'Never break character.',
      emoji: '🕴️',
      difficultyLevel: 5,
      profile: SuspectProfile(
        topicLieMap: {
          'classified_docs': true,
          'meeting_schedule': false,
          'foreign_contact': true,
          'travel_records': true,
          'security_clearance': false,
          'usb_drive': true,
          'office_access': true,
          'diplomatic_immunity': false,
          'career': false,
          'general': false,
        },
        weakTopics: ['usb_drive', 'foreign_contact', 'travel_records'],
        baseStress: 5,
        confessionThreshold: 100,
        passiveStressCap: 60,
        evidenceStressMap: {
          'serhan_usb': 22,
          'serhan_foto': 20,
          'serhan_gecis': 12,
        },
        lieCaughtStressDelta: 10,
        wrongAccusationStressDelta: -15,
        naturalStressPerMessage: 1,
      ),
      caseFile: CaseFile(
        incidentDate: 'February 28, 2025, Friday, 7:00 PM',
        location: 'Ministry of Foreign Affairs, Ankara',
        investigationSummary:
            'Classified NATO summit strategy documents were published in a foreign newspaper. '
            'Only 4 diplomats had access to these files, one of them being Serhan. '
            'Serhan\'s USB usage logs show suspicious activity. '
            'Journalist James Clark and Serhan stayed at the same hotel in Vienna.',
        keyEvidenceNotes: [
          'Serhan\'s computer logs show 14 accesses to classified files.',
          'USB drive was connected on February 27 at 5:45 PM.',
          'Hotel records show Serhan and Clark at the same Vienna hotel on the same dates.',
          '\$200,000 was deposited into Serhan\'s Swiss bank account.',
        ],
        victimName: 'Undersecretary Mr. Selçuk',
      ),
      availableEvidence: [
        EvidenceItem(
          id: 'serhan_usb',
          name: 'USB Usage Logs',
          description: 'System log showing classified files were copied to a USB drive from Serhan\'s computer.',
          emoji: '💾',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'serhan_foto',
          name: 'Vienna Hotel Photo',
          description: 'Security camera image of Serhan and journalist Clark in the same hotel lobby.',
          emoji: '📸',
          isKeyEvidence: true,
        ),
        EvidenceItem(
          id: 'serhan_gecis',
          name: 'Security Access Logs',
          description: 'Card access logs showing Serhan entered the ministry outside working hours.',
          emoji: '🪪',
        ),
      ],
    ),
  ];
}
