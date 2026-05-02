# Google Play Data Safety Form Şablonu

Play Console'da **Policy → App content → Data safety** formu için hazır cevaplar.

---

## 1. Data Collection and Security

### Does your app collect or share any of the required user data types?
✅ **YES** - Veri topluyor (Gemini API'ye mesaj gönderiyor)

### Is all user data collected by your app encrypted in transit?
✅ **YES** - HTTPS kullanılıyor (Google Gemini API + AdMob)

### Do you provide a way for users to request that their data be deleted?
✅ **YES** - Veri lokal olarak depolanıyor; uygulama silindiğinde tüm veri kaybolur. Mesajlar sunucuda saklanmıyor.

---

## 2. Data Types

### Personal info
- ❌ **NOT collected**

### Financial info
- ❌ **NOT collected**

### Health and fitness
- ❌ **NOT collected**

### Messages
- ✅ **Other in-app messages** is COLLECTED
  - Purpose: **App functionality** (AI işleme)
  - Optional: NO (oyun için zorunlu)
  - Shared: YES, with **Google Gemini API** (third-party AI)
  - Processing: **Ephemeral** (silinmez ama saklanmaz)

### Photos and videos
- ❌ **NOT collected**

### Audio files
- ❌ **NOT collected**

### Files and docs
- ❌ **NOT collected**

### Calendar
- ❌ **NOT collected**

### Contacts
- ❌ **NOT collected**

### App activity
- ✅ **App interactions** (oyun içi etkileşim - lokal)
  - Purpose: **App functionality**
  - Optional: NO
  - Shared: NO

### Web browsing
- ❌ **NOT collected**

### App info and performance
- (Crashlytics eklerseniz BURAYA)
- ✅ **Crash logs** + **Diagnostics**
  - Purpose: **Analytics**
  - Optional: NO
  - Shared: YES, Firebase

### Device or other IDs
- ✅ **Device or other IDs** (AdMob için)
  - Purpose: **Advertising or marketing** + **Analytics**
  - Optional: YES (kullanıcı consent verirse)
  - Shared: YES, Google AdMob

---

## 3. Privacy Policy

URL: `https://<KULLANICI_ADIN>.github.io/yalan-dedektifi/privacy-policy.html`

---

## ÖZET TABLO (Google Play Console için kopyala)

| Veri Türü | Toplanıyor mu? | Paylaşılıyor mu? | Amaç |
|---|---|---|---|
| In-app messages | ✅ | ✅ Gemini API | App functionality |
| Device IDs | ✅ (consent ile) | ✅ AdMob | Reklam |
| Crash logs | ✅ (eklerseniz) | ✅ Firebase | Analytics |
| App interactions | ✅ (lokal) | ❌ | App functionality |

---

## KRİTİK NOT
> Bu formu yanlış doldurursan Google Play uygulamayı reddedebilir veya askıya alabilir. Yukarıdaki bilgileri **dikkatlice** kopyala.
