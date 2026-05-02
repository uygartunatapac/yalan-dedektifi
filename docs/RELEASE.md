# 🚀 Yalan Dedektifi - Yayın Rehberi

Bu rehber, uygulamayı **Google Play Store** ve **App Store**'da yayına almak için adım adım talimatları içerir.

---

## ⚡ HIZLI ÖZET

| # | Adım | Süre | Yer |
|---|---|---|---|
| 1 | Gemini API billing | 5 dk | Google AI Studio |
| 2 | Privacy policy host (GitHub Pages) | 10 dk | GitHub |
| 3 | App Bundle (.aab) build | 5 dk | Terminal |
| 4 | Ekran görüntüleri çek | 30 dk | Telefon/Simulator |
| 5 | Google Play Console upload | 30 dk | Web |
| 6 | iOS Archive + Upload | 20 dk | Xcode |
| 7 | App Store Connect form doldur | 30 dk | Web |
| **Toplam aktif süre** | **~2 saat** | (incelemeler hariç) |

İnceleme süreleri:
- 🤖 Google Play: 1-3 gün
- 🍎 App Store: 24-48 saat

---

## 1️⃣ GEMİNİ API BİLLİNG (KRİTİK)

> ⚠️ Bu adımı **atlamayın**. Yayında ilk 50 kullanıcı sonrası ücretsiz kotanız tükenir, oyun çöker.

### Adımlar
1. https://aistudio.google.com/app/apikey adresine gidin
2. Mevcut API key'inizin yanındaki **proje adına** tıklayın
3. Açılan Google Cloud Console'da → **Billing** → **Link a billing account**
4. Yeni billing account oluşturun (kart ekleyin, $5 ön ödeme alınır)
5. Otomatik olarak **Tier 1**'e geçer:
   - Dakikada 1,000 istek (10 → 1,000)
   - Günde 10,000 istek

### Budget Alert (ZORUNLU - ekstra güvenlik)
1. Cloud Console → **Billing** → **Budgets & alerts**
2. **Create Budget** → Adı: "Yalan Dedektifi"
3. Aylık limit: **$50** (başlangıç için)
4. Threshold: %50, %90, %100 (e-mail uyarıları)
5. Save

---

## 2️⃣ PRIVACY POLICY HOSTING

Mağaza formları için **public bir URL** gerekli. En kolay: GitHub Pages.

### Adımlar
1. https://github.com/new → repo adı: `yalan-dedektifi`
2. Public, README ekleme
3. Terminal:
```bash
cd "/Users/serkantapac/yalan dedektifi"
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/<KULLANICI_ADIN>/yalan-dedektifi.git
git push -u origin main
```
4. GitHub repo → **Settings** → **Pages**
5. Source: `Deploy from a branch` → Branch: `main` / `/docs`
6. Save → 5 dakika içinde URL aktif:
   - `https://<KULLANICI_ADIN>.github.io/yalan-dedektifi/privacy-policy.html`

**Not:** Eğer GitHub'a yüklemek istemezseniz, `docs/` klasörünü sürükle-bırak ile https://app.netlify.com/drop adresine yükleyin.

---

## 3️⃣ ANDROID BUILD (.aab)

Play Store **App Bundle** formatı zorunlu (APK değil).

```bash
cd "/Users/serkantapac/yalan dedektifi"
flutter build appbundle --release \
  --dart-define=GEMINI_KEY=AIzaSyASJSDIuPoL9l365TpA7Zvb35-jAoopmOw
```

**Çıktı:** `build/app/outputs/bundle/release/app-release.aab` (~50 MB)

> ✅ Keystore zaten yapılandırıldı (`android/key.properties`). Build otomatik imzalanacak.

---

## 4️⃣ iOS BUILD (Archive)

### Xcode ile
1. Terminal'de:
```bash
cd "/Users/serkantapac/yalan dedektifi"
flutter build ios --release \
  --dart-define=GEMINI_KEY=AIzaSyASJSDIuPoL9l365TpA7Zvb35-jAoopmOw
open ios/Runner.xcworkspace
```

2. Xcode'da:
   - Üst seçici: **Any iOS Device (arm64)** olarak ayarla
   - **Signing & Capabilities** sekmesi:
     - Team: Apple Developer hesabınız
     - Automatically manage signing: ✅
     - Bundle ID: `com.yalandedektifi.yalan-dedektifi`
   - Menü: **Product** → **Archive**
   - Bekle (~5 dk)
   - Açılan Organizer penceresinde:
     - **Distribute App** → **App Store Connect** → **Upload**
     - Sonraki ekranlarda Next → Next → Upload

⏱️ App Store Connect'te işlenmesi 5-30 dk sürer.

---

## 5️⃣ EKRAN GÖRÜNTÜLERİ

### Google Play Gereksinimleri
- **Min 2, Max 8** ekran görüntüsü
- En az 320px, en fazla 3840px (kısa kenar)
- 16:9 (yatay) veya 9:16 (dikey)
- Phone screenshots zorunlu, Tablet opsiyonel
- **Feature Graphic**: 1024×500 px (zorunlu)

### App Store Gereksinimleri
- iPhone 6.7" (1290×2796): **Min 3** zorunlu
- iPhone 5.5" (1242×2208): Eski cihazlar için (opsiyonel ama tavsiye)

### En Kolay Yol: Çekim Listesi
Aşağıdaki **6 ekran** her iki mağaza için yeterli:

1. **Onboarding** - "AI ile yepyeni vakalar" sayfası
2. **Karakter seçim** - vaka kartları görünüyor
3. **Sorgu ekranı** - şüpheli + soru kutusu
4. **Kanıt sunma** - kanıt çubuğu açık
5. **Yalan yakalama** - mesaj uzun basılı + uyarı
6. **İtiraf ekranı** - confession dialog

### Çekim Yöntemleri

#### iOS (Simulator)
```bash
open -a Simulator
flutter run --release --dart-define=GEMINI_KEY=...
# Cmd+S → ekran görüntüsü Desktop'a kayıt
```

#### Android (Cihaz)
- Cihazda: Power + Volume Down (anlık ekran görüntüsü)
- Sonra Photos → Share → Mac'e gönder
- Veya `adb exec-out screencap -p > screenshot.png`

#### Otomatik (gelişmiş)
`flutter_screenshot_test` paketi ile test sırasında otomatik çekim mümkün ama manuel daha hızlı.

### Feature Graphic (1024×500)
Bu **mağaza vitrin görseli**. Canva veya Figma'da hızlı tasarlanabilir:
- Sol: Logo + "Yalan Dedektifi" yazısı
- Sağ: Telefon mockup + ekran görüntüsü
- Arka plan: koyu lacivert gradient (uygulama teması)

---

## 6️⃣ GOOGLE PLAY CONSOLE

### A. Hesap Açıldıysa Yeni Uygulama
1. https://play.google.com/console
2. **Create app** butonuna basın
3. Form:
   - App name: **Yalan Dedektifi**
   - Default language: **Turkish (Türkçe)**
   - App or game: **Game**
   - Free or paid: **Free**
   - Declarations: tüm kutuları onaylayın

### B. Mağaza Sayfası (Store presence → Main store listing)
- **App name:** Yalan Dedektifi
- **Short description:** (docs/store-listing-tr.md'den kopyala)
- **Full description:** (aynı dosyadan)
- **App icon:** `assets/app_icon.png` (zaten 1024×1024)
- **Feature graphic:** Yeni tasarladığın 1024×500 görsel
- **Phone screenshots:** Çektiğin 6 görsel

### C. Politikalar (Policy → App content)
- **Privacy Policy:** `https://<KULLANICI>.github.io/yalan-dedektifi/privacy-policy.html`
- **Ads:** Yes (AdMob entegre)
- **App access:** No special access
- **Content rating:** Quiz çöz (PEGI 12 / Teen muhtemelen)
- **Target audience:** 13+
- **News:** No
- **COVID:** No
- **Data safety:**
  - Personal info: No
  - Location: No
  - **Messages:** Yes - **In-app messages** sent to **Gemini API** for AI processing. Encrypted in transit. **Not stored**.
  - Device IDs: AdMob için (anonim)
  - **Diagnostics:** Crashlytics (sonra eklerseniz)

### D. App Releases (Release → Production → Create new release)
- App Bundle yükle: `build/app/outputs/bundle/release/app-release.aab`
- Release name: `1.0.0 (1)`
- Release notes (TR):
  ```
  🎉 İlk sürüm!
  - AI destekli sınırsız sorgu vakaları
  - Tekli ve ikili sorgu modları
  - Kanıt + yalan tespit sistemi
  - Türkçe & İngilizce dil desteği
  ```

### E. Review & Roll Out
- Errors/warnings'i kontrol et
- **Review release** → **Start rollout to Production**
- 1-3 gün inceleme sonrası live!

---

## 7️⃣ APP STORE CONNECT

### A. Yeni Uygulama Oluştur
1. https://appstoreconnect.apple.com → **My Apps** → **+** → **New App**
2. Form:
   - Platform: **iOS**
   - Name: **Yalan Dedektifi**
   - Primary Language: **Turkish**
   - Bundle ID: `com.yalandedektifi.yalan-dedektifi` (Xcode'dakinin aynısı)
   - SKU: `yalandedektifi-001` (kendi referansın)
   - User Access: Full Access

### B. App Information
- Subtitle: "AI Detective Game"
- Category: **Games** → Primary: **Puzzle**, Secondary: **Trivia**
- Content Rights: ✅ kendi içeriğin
- Age Rating: **12+** (mild horror, intense detective themes)

### C. Pricing & Availability
- **Free**
- Tüm ülkeler

### D. App Privacy
**Privacy Policy URL:** GitHub Pages URL'si

Data collection:
- **Diagnostics** (sonra Crashlytics eklersen)
- **Identifiers:** Device ID (AdMob için, **Used to Track You**: Hayır - sadece reklam yayını için, kullanıcı consent'i ile)
- **Other Data:** AI message content - "Used for: App functionality, NOT linked to user, NOT used for tracking"

### E. App Store Page
- **Promotional Text** (170 char): "AI ile her seferinde farklı vakalar! Şüphelileri sorgula, yalanları yakala, dehanı kanıtla."
- **Description** (4000 char): docs/store-listing-tr.md uzun açıklamadan
- **Keywords** (100 char, virgülle ayrılmış): `dedektif,yapay zeka,sorgu,yalan,gizem,polisiye,bulmaca,oyun,suç,AI`
- **Support URL:** GitHub Pages ana sayfa
- **Marketing URL:** opsiyonel
- **Screenshots:** 6.7" iPhone min 3 görsel
- **App Preview:** opsiyonel video

### F. Build Seç
- Build sekmesi → Yüklediğin Archive'ı seç (5-30 dk içinde görünür)

### G. App Review Information
- First Name / Last Name / Phone / Email
- Demo Account: **Not required** (login yok)
- **Notes:** 
  ```
  This is an AI-powered detective interrogation game.
  - Uses Google Gemini API for dynamic case generation
  - All AI requests are user-initiated
  - No login required
  - Players send text messages to AI suspect characters
  - Ads via Google AdMob (consent-based per ATT)
  - No user-generated content sharing
  - In-app purchases: None (rewarded ads for extra plays)
  
  Test:
  1. Skip onboarding
  2. Tap any classic case OR "Generate AI Case"
  3. Send messages to suspect, present evidence, watch confession
  ```

### H. Submit for Review
- **Submit for Review** butonuna bas
- 24-48 saat sonra approved/rejected mail'i gelir

---

## 🆘 SIK YAŞANAN HATALAR

### "Privacy Policy URL not accessible"
- GitHub Pages aktive olduktan sonra 5-10 dk bekle
- Tarayıcıda URL'yi açıp kontrol et

### "App Bundle not signed"
- `android/key.properties` mevcut mu? `keystoreFile` doğru path mi?
- `flutter clean && flutter build appbundle --release ...` ile yeniden dene

### "Build version already exists"
- `pubspec.yaml`'da version'u artır: `1.0.0+1` → `1.0.0+2`
- Yeniden build et

### App Store: "Missing app icon"
- `flutter_launcher_icons` zaten oluşturmuş olmalı
- Xcode'da Assets.xcassets → AppIcon dolu mu kontrol et

### App Store: "ITMS-90683: Missing Purpose String"
- Halihazırda Info.plist düzenli ama AdMob için ATT açıklaması ekli olmalı (zaten var)

---

## 📞 İLETİŞİM HATIRLATMASI

Mağaza formlarında geçecek e-mail adresi:
- Şu an `destek@yalandedektifi.com` (privacy-policy.html'de)
- **GERÇEK bir email kullanın** (gmail/outlook olabilir, kullanıcı oradan iletişime geçecek)
- Apple/Google "support email" alanına girilecek

---

## ✅ SON KONTROL CHECKLIST

Yayına basmadan önce:

### Kod
- [x] Gemini API key dart-define ile geçiriliyor
- [x] Android signed (.aab)
- [x] iOS bundle ID doğru
- [x] AdMob production ID'leri (test ID değil)
- [x] App icon her platformda ✓
- [x] Privacy policy hazır

### Mağaza
- [ ] Privacy policy public URL aktif
- [ ] Screenshots çekildi (min 3 + iPad opsiyonel)
- [ ] Feature graphic (Android için)
- [ ] App description (TR + EN)
- [ ] Keywords belirlendi
- [ ] Content rating yapıldı
- [ ] Data safety formu dolduruldu
- [ ] Support email gerçek

### Backend
- [ ] Gemini API billing açık
- [ ] Budget alert kuruldu
- [ ] Test cihazından son test yapıldı

---

İYİ YAYINLAR! 🚀
