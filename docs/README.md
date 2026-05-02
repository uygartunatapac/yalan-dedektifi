# Yalan Dedektifi - GitHub Pages Deploy

Bu klasör, mağazaya verilecek **public URL'leri** içerir (Privacy Policy, Terms vs.).

## GitHub Pages ile Yayına Alma (5 dakika)

### 1. GitHub Repo Oluştur (boşsa)

```bash
cd "/Users/serkantapac/yalan dedektifi"
git init
git add .
git commit -m "Initial commit"
```

### 2. GitHub'da Repo Oluştur ve Push

1. https://github.com/new → adı: `yalan-dedektifi-docs` (veya `yalan-dedektifi`)
2. Public repo, README/license eklenmesin
3. Push:

```bash
git branch -M main
git remote add origin https://github.com/<KULLANICI_ADIN>/yalan-dedektifi.git
git push -u origin main
```

### 3. GitHub Pages Aktive Et

1. Repo → **Settings** → **Pages**
2. **Source**: `Deploy from a branch`
3. **Branch**: `main` / `docs` klasörü
4. **Save**

5-10 dakika içinde şu URL'ler aktif olur:

```
https://<KULLANICI_ADIN>.github.io/yalan-dedektifi/
https://<KULLANICI_ADIN>.github.io/yalan-dedektifi/privacy-policy.html
```

### 4. Mağaza Formlarına Bu URL'yi Yaz

- **Google Play Console** → App content → Privacy Policy
- **App Store Connect** → App Information → Privacy Policy URL

## Alternatif: Netlify Drop (1 dakika)

GitHub kullanmak istemezsen:

1. https://app.netlify.com/drop
2. Bu `docs` klasörünü sürükle bırak
3. Anında URL alır: `https://random-name.netlify.app/privacy-policy.html`
