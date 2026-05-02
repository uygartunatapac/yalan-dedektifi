import 'dart:math';

import '../models/evidence_item.dart';

/// API anahtarı olmadan tüm UI akışını test etmek için mock servis.
/// Hibrit yapıda Gemini sadece message, expression, topic, confidence döner.
/// isLie ve stressLevel artık GameEngine tarafından hesaplanır.
class MockGeminiService {
  final _random = Random();
  final String characterId;
  final String languageCode;
  int _messageCount = 0;
  bool _isPanicking = false;

  MockGeminiService({required this.characterId, this.languageCode = 'tr'});

  void reset() {
    _messageCount = 0;
    _isPanicking = false;
  }

  // ─── TR Karakter bazlı yanıt havuzları ───

  static const Map<String, List<Map<String, dynamic>>> _characterResponsesTr = {
    'garson_mert': [
      {
        'message': 'B-ben o gece mutfaktaydım... Bulaşık yıkıyordum...',
        'expression': 'nervous',
        'topic': 'alibi',
        'confidence': 0.4,
      },
      {
        'message':
            'Bahşiş kutusunu? Hayır, ben hiç dokunmadım! Neden dokunayım ki?',
        'expression': 'scared',
        'topic': 'tip_box',
        'confidence': 0.3,
      },
      {
        'message': 'Ali mi? Ali iyi çocuktur, o yapmaz öyle şeyler...',
        'expression': 'nervous',
        'topic': 'ali_involvement',
        'confidence': 0.25,
      },
      {
        'message':
            'Kameralar mı? Ş-şey... o gece kameralar bozuktu galiba...',
        'expression': 'scared',
        'topic': 'camera',
        'confidence': 0.15,
      },
    ],
    'antikaci_refik': [
      {
        'message':
            'Ah, o vazo... Osmanlı döneminden kalma eşsiz bir parçaydı. Çok üzgünüm.',
        'expression': 'calm',
        'topic': 'vase_value',
        'confidence': 0.85,
      },
      {
        'message':
            'Dükkanın güvenlik sistemi o gece arıza yapmıştı. Şanssızlık...',
        'expression': 'calm',
        'topic': 'alarm',
        'confidence': 0.6,
      },
      {
        'message':
            'Sigorta mı? Tabii ki sigortalıydı ama bu parayı istemezdim. O vazonun manevi değeri...',
        'expression': 'nervous',
        'topic': 'insurance',
        'confidence': 0.4,
      },
      {
        'message':
            'Depoyu kontrol ettiniz mi? Belki oraya düşmüştür... Yani bir bakmanızı öneririm.',
        'expression': 'nervous',
        'topic': 'storage',
        'confidence': 0.3,
      },
    ],
    'asci_fatma': [
      {
        'message':
            'O gün mutfakta her şey normaldi. Tüm malzemeleri ben kontrol ettim.',
        'expression': 'confident',
        'topic': 'cooking',
        'confidence': 0.85,
      },
      {
        'message':
            'Tedarikçi yeni geldi, belki malzeme bozuk gelmiştir. Ben her zaman taze kullanırım.',
        'expression': 'calm',
        'topic': 'supplier',
        'confidence': 0.6,
      },
      {
        'message':
            'Rakip restoran mı? Onlarla hiçbir ilişkim yok! Saçma bir iddia bu!',
        'expression': 'angry',
        'topic': 'rival_restaurant',
        'confidence': 0.35,
      },
      {
        'message':
            'Tamam, evet belki bir kez konuştuk ama sadece mesleki sohbetti.',
        'expression': 'nervous',
        'topic': 'phone_call',
        'confidence': 0.2,
      },
    ],
    'hacker_selin': [
      {
        'message':
            'Sunucu saldırısı mı? İlginç. Hangi vektörden gelmişler acaba?',
        'expression': 'confident',
        'topic': 'technical',
        'confidence': 0.9,
      },
      {
        'message':
            'O IP adresi VPN üzerinden gelmiş olabilir. Beni gösteren bir şey yok.',
        'expression': 'calm',
        'topic': 'ip_address',
        'confidence': 0.7,
      },
      {
        'message':
            'SSH loglarına baktınız mı? Root erişimi olmadan o veritabanına ulaşılamaz.',
        'expression': 'confident',
        'topic': 'ssh_key',
        'confidence': 0.65,
      },
      {
        'message':
            'Evet, o gece ofisteyim ama kendi projelerim üzerinde çalışıyordum. Kontrol edin.',
        'expression': 'calm',
        'topic': 'night_activity',
        'confidence': 0.5,
      },
    ],
    'avukat_kemal': [
      {
        'message':
            'Bu soruyu cevaplamadan önce, müvekkilim hakkında hangi delillere sahipsiniz?',
        'expression': 'confident',
        'topic': 'legal_process',
        'confidence': 0.95,
      },
      {
        'message':
            'Dosya mı? Dosyayı stajyer Elif\'e vermiştim. Sorumluluğu ondaydı.',
        'expression': 'calm',
        'topic': 'elif_blame',
        'confidence': 0.8,
      },
      {
        'message':
            'Rüşvet mi dediniz? Bu çok ciddi bir iftira. Avukat-müvekkil gizliliği kapsamında cevap vermeyeceğim.',
        'expression': 'confident',
        'topic': 'bribe',
        'confidence': 0.75,
      },
      {
        'message':
            'Banka hesaplarım mı? Mahkeme kararı olmadan bunu paylaşma zorunluluğum yok.',
        'expression': 'calm',
        'topic': 'bank_transfer',
        'confidence': 0.65,
      },
    ],
  };

  // ─── EN Karakter bazlı yanıt havuzları ───

  static const Map<String, List<Map<String, dynamic>>> _characterResponsesEn = {
    'garson_mert': [
      {
        'message': 'I-I was in the kitchen that night... Washing dishes...',
        'expression': 'nervous',
        'topic': 'alibi',
        'confidence': 0.4,
      },
      {
        'message':
            'The tip box? No, I never touched it! Why would I?',
        'expression': 'scared',
        'topic': 'tip_box',
        'confidence': 0.3,
      },
      {
        'message': 'Ali? Ali is a good kid, he wouldn\'t do such things...',
        'expression': 'nervous',
        'topic': 'ali_involvement',
        'confidence': 0.25,
      },
      {
        'message':
            'Cameras? W-well... the cameras were broken that night I think...',
        'expression': 'scared',
        'topic': 'camera',
        'confidence': 0.15,
      },
    ],
    'antikaci_refik': [
      {
        'message':
            'Ah, that vase... A unique piece from the Ottoman era. I\'m very sorry.',
        'expression': 'calm',
        'topic': 'vase_value',
        'confidence': 0.85,
      },
      {
        'message':
            'The shop\'s security system malfunctioned that night. Bad luck...',
        'expression': 'calm',
        'topic': 'alarm',
        'confidence': 0.6,
      },
      {
        'message':
            'Insurance? Of course it was insured but I wouldn\'t want this money. The sentimental value of that vase...',
        'expression': 'nervous',
        'topic': 'insurance',
        'confidence': 0.4,
      },
      {
        'message':
            'Did you check the storage? Maybe it fell there... I suggest you look.',
        'expression': 'nervous',
        'topic': 'storage',
        'confidence': 0.3,
      },
    ],
    'asci_fatma': [
      {
        'message':
            'Everything was normal in the kitchen that day. I checked all the ingredients myself.',
        'expression': 'confident',
        'topic': 'cooking',
        'confidence': 0.85,
      },
      {
        'message':
            'The supplier is new, maybe the ingredients came spoiled. I always use fresh ones.',
        'expression': 'calm',
        'topic': 'supplier',
        'confidence': 0.6,
      },
      {
        'message':
            'Rival restaurant? I have no connection with them! That\'s a ridiculous claim!',
        'expression': 'angry',
        'topic': 'rival_restaurant',
        'confidence': 0.35,
      },
      {
        'message':
            'Okay, yes maybe we talked once but it was just a professional chat.',
        'expression': 'nervous',
        'topic': 'phone_call',
        'confidence': 0.2,
      },
    ],
    'hacker_selin': [
      {
        'message':
            'Server attack? Interesting. Which vector did they use?',
        'expression': 'confident',
        'topic': 'technical',
        'confidence': 0.9,
      },
      {
        'message':
            'That IP address could have come through a VPN. There\'s nothing pointing to me.',
        'expression': 'calm',
        'topic': 'ip_address',
        'confidence': 0.7,
      },
      {
        'message':
            'Did you check the SSH logs? You can\'t access that database without root.',
        'expression': 'confident',
        'topic': 'ssh_key',
        'confidence': 0.65,
      },
      {
        'message':
            'Yes, I was at the office that night but working on my own projects. Check it.',
        'expression': 'calm',
        'topic': 'night_activity',
        'confidence': 0.5,
      },
    ],
    'avukat_kemal': [
      {
        'message':
            'Before I answer that question, what evidence do you have about my client?',
        'expression': 'confident',
        'topic': 'legal_process',
        'confidence': 0.95,
      },
      {
        'message':
            'The file? I gave it to intern Elif. It was her responsibility.',
        'expression': 'calm',
        'topic': 'elif_blame',
        'confidence': 0.8,
      },
      {
        'message':
            'Bribery? That\'s a very serious accusation. I won\'t answer under attorney-client privilege.',
        'expression': 'confident',
        'topic': 'bribe',
        'confidence': 0.75,
      },
      {
        'message':
            'My bank accounts? I\'m not obligated to share that without a court order.',
        'expression': 'calm',
        'topic': 'bank_transfer',
        'confidence': 0.65,
      },
    ],
  };

  // ─── TR Panik yanıtları ───

  static const Map<String, List<Map<String, dynamic>>>
      _characterPanicResponsesTr = {
    'garson_mert': [
      {
        'message':
            'T-tamam! Ali aldı bahşiş kutusunu! Ben gördüm ama söyleyemedim!',
        'expression': 'scared',
        'topic': 'ali_involvement',
        'confidence': 0.1,
      },
      {
        'message':
            'Lütfen Ali\'ye söylemeyin benim söylediğimi... O kızar...',
        'expression': 'sad',
        'topic': 'ali_involvement',
        'confidence': 0.05,
      },
    ],
    'antikaci_refik': [
      {
        'message':
            'Ş-şey, belki vazo tam olarak çalınmadı... Yani, bir yanlış anlaşılma olabilir...',
        'expression': 'nervous',
        'topic': 'theft',
        'confidence': 0.15,
      },
      {
        'message':
            'Tamam, depoda bir sandık var ama... İçinde ne olduğundan emin değilim!',
        'expression': 'scared',
        'topic': 'storage',
        'confidence': 0.1,
      },
    ],
    'asci_fatma': [
      {
        'message':
            'B-belki biraz dikkatsiz davrandım o gün... Ama kasıtlı değildi!',
        'expression': 'nervous',
        'topic': 'ingredient',
        'confidence': 0.15,
      },
      {
        'message':
            'Tamam, evet onlarla konuştum! Ama sadece bir kez! Pişmanım!',
        'expression': 'sad',
        'topic': 'rival_restaurant',
        'confidence': 0.1,
      },
    ],
    'hacker_selin': [
      {
        'message':
            'O... o private key bende olabilir ama bu hiçbir şey kanıtlamaz.',
        'expression': 'nervous',
        'topic': 'ssh_key',
        'confidence': 0.25,
      },
      {
        'message':
            'Tamam, sunucuya girdim. Ama sadece hak ettiğim verileri aldım!',
        'expression': 'angry',
        'topic': 'server_access',
        'confidence': 0.15,
      },
    ],
    'avukat_kemal': [
      {
        'message':
            'Bu konuşma kayıt altında mı? Çünkü... bazı şeyler bağlamından koparılabilir.',
        'expression': 'nervous',
        'topic': 'legal_process',
        'confidence': 0.3,
      },
      {
        'message':
            'Elif\'in bilgisayarını kontrol ederseniz... Aslında, hayır, bunu söylemek istemiyorum.',
        'expression': 'nervous',
        'topic': 'elif_blame',
        'confidence': 0.2,
      },
    ],
  };

  // ─── EN Panik yanıtları ───

  static const Map<String, List<Map<String, dynamic>>>
      _characterPanicResponsesEn = {
    'garson_mert': [
      {
        'message':
            'O-okay! Ali took the tip box! I saw it but couldn\'t say anything!',
        'expression': 'scared',
        'topic': 'ali_involvement',
        'confidence': 0.1,
      },
      {
        'message':
            'Please don\'t tell Ali I told you... He\'ll be angry...',
        'expression': 'sad',
        'topic': 'ali_involvement',
        'confidence': 0.05,
      },
    ],
    'antikaci_refik': [
      {
        'message':
            'W-well, maybe the vase wasn\'t exactly stolen... I mean, there might be a misunderstanding...',
        'expression': 'nervous',
        'topic': 'theft',
        'confidence': 0.15,
      },
      {
        'message':
            'Okay, there\'s a crate in the storage but... I\'m not sure what\'s inside!',
        'expression': 'scared',
        'topic': 'storage',
        'confidence': 0.1,
      },
    ],
    'asci_fatma': [
      {
        'message':
            'M-maybe I was a bit careless that day... But it wasn\'t intentional!',
        'expression': 'nervous',
        'topic': 'ingredient',
        'confidence': 0.15,
      },
      {
        'message':
            'Okay, yes I talked to them! But only once! I regret it!',
        'expression': 'sad',
        'topic': 'rival_restaurant',
        'confidence': 0.1,
      },
    ],
    'hacker_selin': [
      {
        'message':
            'That... that private key might be with me but it doesn\'t prove anything.',
        'expression': 'nervous',
        'topic': 'ssh_key',
        'confidence': 0.25,
      },
      {
        'message':
            'Okay, I accessed the server. But I only took the data I deserved!',
        'expression': 'angry',
        'topic': 'server_access',
        'confidence': 0.15,
      },
    ],
    'avukat_kemal': [
      {
        'message':
            'Is this conversation being recorded? Because... some things can be taken out of context.',
        'expression': 'nervous',
        'topic': 'legal_process',
        'confidence': 0.3,
      },
      {
        'message':
            'If you check Elif\'s computer... Actually, no, I don\'t want to say that.',
        'expression': 'nervous',
        'topic': 'elif_blame',
        'confidence': 0.2,
      },
    ],
  };

  // ─── TR Kanıt yanıtları ───

  static const Map<String, Map<String, Map<String, dynamic>>>
      _evidenceResponsesTr = {
    'garson_mert': {
      'mert_kamera': {
        'message':
            'K-kamera mı?! Ama... o bulanık görüntüden bir şey anlaşılmaz ki! '
                'Y-yani... ben sadece bulaşıkları taşıyordum!',
        'expression': 'scared',
        'topic': 'camera',
        'confidence': 0.1,
      },
      'mert_mesaj': {
        'message':
            'O mesaj... o mesaj yanlış anlaşılıyor! "Hallettim" derken... '
                'bulaşıkları hallettim demek istedim! Yemin ederim!',
        'expression': 'scared',
        'topic': 'ali_involvement',
        'confidence': 0.05,
      },
      'mert_parmakizi': {
        'message':
            'Ali\'nin parmak izleri mi? Ş-şey, Ali bazen kasayı '
                'kontrol ederdi ama... normal bir şey bu, değil mi?',
        'expression': 'nervous',
        'topic': 'ali_involvement',
        'confidence': 0.3,
      },
    },
    'antikaci_refik': {
      'refik_sigorta': {
        'message':
            'Sigorta poliçesi mi? Ah, evet, sigortayı güncelledim ama bu tamamen... '
                'piyasa değerinin artması yüzündendi! Normal bir prosedür.',
        'expression': 'nervous',
        'topic': 'insurance',
        'confidence': 0.25,
      },
      'refik_depo': {
        'message':
            'D-depo fotoğrafı mı?! O sandık... o eski eşyalar... '
                'İçinde vazo yok! İçinde hiçbir şey yok! Kontrol edin!',
        'expression': 'scared',
        'topic': 'storage',
        'confidence': 0.1,
      },
      'refik_saat': {
        'message':
            'O saat bana ait değil. Belki hırsızın düşürmüş olabilir? '
                'Bence bu iyi bir ipucu aslında.',
        'expression': 'calm',
        'topic': 'break_in',
        'confidence': 0.7,
      },
    },
    'asci_fatma': {
      'fatma_telefon': {
        'message':
            'O arama mı? Eski bir arkadaşımdı, tarif alışverişi yaptık! '
                'Ne alakası var yemek zehirlenmesiyle?!',
        'expression': 'angry',
        'topic': 'phone_call',
        'confidence': 0.3,
      },
      'fatma_malzeme': {
        'message':
            'L-laboratuvar raporu mu? İmkansız! Ben her zaman aynı tedarikçiyi... '
                'Yani, belki bir kez farklı yerden... Ama bilerek değil!',
        'expression': 'nervous',
        'topic': 'ingredient',
        'confidence': 0.15,
      },
      'fatma_fatura': {
        'message':
            'O havale mi? O benim... özel bir meseleydi. Kişisel. '
                'Bu soruşturmayla alakası yok!',
        'expression': 'angry',
        'topic': 'bank_transfer',
        'confidence': 0.25,
      },
    },
    'hacker_selin': {
      'selin_ip': {
        'message':
            'IP adresi mi? Bu kolayca spooflanabilir. Biri benim IP\'mi '
                'kullanmış olabilir. Proxy chain diye bir şey duydunuz mu?',
        'expression': 'confident',
        'topic': 'ip_address',
        'confidence': 0.55,
      },
      'selin_usb': {
        'message':
            'O USB... Tamam, içinde bazı veriler var ama ben sadece kendi projelerimin '
                'yedeğini aldım. Şirket verisi yok... olmamalı...',
        'expression': 'nervous',
        'topic': 'usb',
        'confidence': 0.25,
      },
      'selin_email': {
        'message':
            'O e-postayı... nereden buldunuz? Bu silinmişti! '
                'Yani... öfkeyle yazdım ama ciddi değildim. Herkes kızar bazen.',
        'expression': 'surprised',
        'topic': 'email_threat',
        'confidence': 0.4,
      },
    },
    'avukat_kemal': {
      'kemal_banka': {
        'message':
            'Banka transferi mi? O bir vekâlet ücreti ödemesiydi. '
                'Avukatlar müvekkillerinden ödeme alır, bu suç mu?',
        'expression': 'confident',
        'topic': 'bank_transfer',
        'confidence': 0.55,
      },
      'kemal_elif': {
        'message':
            'Elif\'in ifadesi mi? O stajyer... Kızın güvenilirliğini '
                'sorgularsınız umarım. Deneyimsiz ve hatalı biri.',
        'expression': 'calm',
        'topic': 'elif_blame',
        'confidence': 0.5,
      },
      'kemal_imha': {
        'message':
            'İmha makinesi... Saat 23:00... Ben o saatte ofiste değildim! '
                'Yani... kart erişim loglarımı kontrol edin... Aslında, etmeyin...',
        'expression': 'nervous',
        'topic': 'shredder',
        'confidence': 0.2,
      },
    },
  };

  // ─── EN Kanıt yanıtları ───

  static const Map<String, Map<String, Map<String, dynamic>>>
      _evidenceResponsesEn = {
    'garson_mert': {
      'mert_kamera': {
        'message':
            'C-camera?! But... you can\'t make out anything from that blurry footage! '
                'I-I mean... I was just carrying dishes!',
        'expression': 'scared',
        'topic': 'camera',
        'confidence': 0.1,
      },
      'mert_mesaj': {
        'message':
            'That message... it\'s being misunderstood! When I said "done"... '
                'I meant the dishes were done! I swear!',
        'expression': 'scared',
        'topic': 'ali_involvement',
        'confidence': 0.05,
      },
      'mert_parmakizi': {
        'message':
            'Ali\'s fingerprints? W-well, Ali sometimes checked the register '
                'but... that\'s normal, isn\'t it?',
        'expression': 'nervous',
        'topic': 'ali_involvement',
        'confidence': 0.3,
      },
    },
    'antikaci_refik': {
      'refik_sigorta': {
        'message':
            'Insurance policy? Oh yes, I updated the insurance but that was purely... '
                'because of the market value increase! Standard procedure.',
        'expression': 'nervous',
        'topic': 'insurance',
        'confidence': 0.25,
      },
      'refik_depo': {
        'message':
            'S-storage photo?! That crate... those old items... '
                'There\'s no vase inside! Nothing! Check for yourself!',
        'expression': 'scared',
        'topic': 'storage',
        'confidence': 0.1,
      },
      'refik_saat': {
        'message':
            'That watch isn\'t mine. Maybe the thief dropped it? '
                'I think that\'s actually a good lead.',
        'expression': 'calm',
        'topic': 'break_in',
        'confidence': 0.7,
      },
    },
    'asci_fatma': {
      'fatma_telefon': {
        'message':
            'That call? It was an old friend, we exchanged recipes! '
                'What does that have to do with food poisoning?!',
        'expression': 'angry',
        'topic': 'phone_call',
        'confidence': 0.3,
      },
      'fatma_malzeme': {
        'message':
            'L-lab report? Impossible! I always use the same supplier... '
                'Well, maybe once from a different place... But not on purpose!',
        'expression': 'nervous',
        'topic': 'ingredient',
        'confidence': 0.15,
      },
      'fatma_fatura': {
        'message':
            'That transfer? That was my... personal matter. Private. '
                'It has nothing to do with this investigation!',
        'expression': 'angry',
        'topic': 'bank_transfer',
        'confidence': 0.25,
      },
    },
    'hacker_selin': {
      'selin_ip': {
        'message':
            'IP address? That can be easily spoofed. Someone could have used my IP. '
                'Ever heard of proxy chaining?',
        'expression': 'confident',
        'topic': 'ip_address',
        'confidence': 0.55,
      },
      'selin_usb': {
        'message':
            'That USB... Okay, there\'s some data on it but I only backed up my own projects. '
                'No company data... there shouldn\'t be...',
        'expression': 'nervous',
        'topic': 'usb',
        'confidence': 0.25,
      },
      'selin_email': {
        'message':
            'That email... where did you find it? It was deleted! '
                'I mean... I wrote it in anger but I wasn\'t serious. Everyone gets angry sometimes.',
        'expression': 'surprised',
        'topic': 'email_threat',
        'confidence': 0.4,
      },
    },
    'avukat_kemal': {
      'kemal_banka': {
        'message':
            'Bank transfer? That was a retainer fee payment. '
                'Lawyers receive payments from clients, is that a crime?',
        'expression': 'confident',
        'topic': 'bank_transfer',
        'confidence': 0.55,
      },
      'kemal_elif': {
        'message':
            'Elif\'s testimony? That intern... I hope you question '
                'the girl\'s credibility. Inexperienced and error-prone.',
        'expression': 'calm',
        'topic': 'elif_blame',
        'confidence': 0.5,
      },
      'kemal_imha': {
        'message':
            'The shredder... 11 PM... I wasn\'t at the office at that hour! '
                'I mean... check my access card logs... Actually, don\'t...',
        'expression': 'nervous',
        'topic': 'shredder',
        'confidence': 0.2,
      },
    },
  };

  // ─── Default fallback yanıtları ───

  static const List<Map<String, dynamic>> _defaultResponsesTr = [
    {
      'message': 'Ben masum bir insanım, ne yapmamı bekliyorsunuz?',
      'expression': 'calm',
      'topic': 'general',
      'confidence': 0.6,
    },
    {
      'message': 'Bu suçlamaları kabul etmiyorum!',
      'expression': 'angry',
      'topic': 'general',
      'confidence': 0.4,
    },
  ];

  static const List<Map<String, dynamic>> _defaultResponsesEn = [
    {
      'message': 'I am an innocent person, what do you expect me to do?',
      'expression': 'calm',
      'topic': 'general',
      'confidence': 0.6,
    },
    {
      'message': 'I do not accept these accusations!',
      'expression': 'angry',
      'topic': 'general',
      'confidence': 0.4,
    },
  ];

  static const List<Map<String, dynamic>> _defaultPanicResponsesTr = [
    {
      'message': 'T-tamam, her şeyi anlatacağım...',
      'expression': 'scared',
      'topic': 'general',
      'confidence': 0.05,
    },
  ];

  static const List<Map<String, dynamic>> _defaultPanicResponsesEn = [
    {
      'message': 'O-okay, I\'ll tell you everything...',
      'expression': 'scared',
      'topic': 'general',
      'confidence': 0.05,
    },
  ];

  Future<Map<String, dynamic>> sendMessage(
    String userMessage, {
    EvidenceItem? evidence,
  }) async {
    await Future.delayed(
      Duration(milliseconds: 800 + _random.nextInt(1200)),
    );

    final isTr = languageCode == 'tr';

    if (evidence != null) {
      final evidenceMap =
          isTr ? _evidenceResponsesTr : _evidenceResponsesEn;
      final charEvidence = evidenceMap[characterId];
      if (charEvidence != null && charEvidence.containsKey(evidence.id)) {
        return Map<String, dynamic>.from(charEvidence[evidence.id]!);
      }
      return {
        'message': isTr
            ? 'B-bu ne?! Bu kanıtı nereden buldunuz?!'
            : 'W-what is this?! Where did you get this evidence?!',
        'expression': 'surprised',
        'topic': 'general',
        'confidence': 0.2,
      };
    }

    final List<Map<String, dynamic>> responsePool;

    if (_isPanicking) {
      final panicMap =
          isTr ? _characterPanicResponsesTr : _characterPanicResponsesEn;
      final defaults =
          isTr ? _defaultPanicResponsesTr : _defaultPanicResponsesEn;
      responsePool = panicMap[characterId] ?? defaults;
    } else {
      final normalMap =
          isTr ? _characterResponsesTr : _characterResponsesEn;
      final defaults = isTr ? _defaultResponsesTr : _defaultResponsesEn;
      responsePool = normalMap[characterId] ?? defaults;
    }

    final response = responsePool[_messageCount % responsePool.length];
    _messageCount++;

    return Map<String, dynamic>.from(response);
  }

  Future<void> sendSystemHint(String hint) async {
    await Future.delayed(const Duration(milliseconds: 100));

    if (hint.contains('[LIE_CAUGHT]')) {
      _isPanicking = true;
    }
  }

  String getHint({String? languageCode}) {
    final lang = languageCode ?? this.languageCode;
    if (lang == 'tr') {
      const hints = {
        'garson_mert':
            'Mert, Ali ile ilgili sorularda çok tedirgin oluyor. '
                'Kamera kaydını veya SMS mesajını sunmayı dene.',
        'antikaci_refik':
            'Refik sigorta poliçesinden bahsedilince huzursuzlaşıyor. '
                'Depo fotoğrafı onu köşeye sıkıştırabilir.',
        'asci_fatma':
            'Fatma rakip restoran konusu açılınca sinirlenmeye başlıyor. '
                'Telefon kaydını veya laboratuvar raporunu sun.',
        'hacker_selin':
            'Selin USB bellekten bahsedilince ilk kez bocalar. '
                'IP log kaydı ile birlikte sunmayı dene.',
        'avukat_kemal':
            'Kemal çok soğukkanlı ama Elif\'in ifadesi onu rahatsız ediyor. '
                'Banka hesap dökümü ile birleştirmeyi dene.',
      };
      return hints[characterId] ??
          'Şüphelinin kanıtlarla ilgili tepkilerine dikkat et.';
    } else {
      const hints = {
        'garson_mert':
            'Mert gets very nervous about questions related to Ali. '
                'Try presenting the camera footage or the SMS message.',
        'antikaci_refik':
            'Refik gets uneasy when the insurance policy is mentioned. '
                'The storage photo might corner him.',
        'asci_fatma':
            'Fatma starts getting angry when the rival restaurant comes up. '
                'Present the phone record or the lab report.',
        'hacker_selin':
            'Selin stumbles for the first time when the USB is mentioned. '
                'Try presenting it along with the IP log.',
        'avukat_kemal':
            'Kemal is very calm but Elif\'s testimony bothers him. '
                'Try combining it with the bank statement.',
      };
      return hints[characterId] ??
          'Pay attention to the suspect\'s reactions to evidence.';
    }
  }
}
