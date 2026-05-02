#!/bin/bash
# Yalan Dedektifi - Yayın Build Script
# Kullanım: ./scripts/build_release.sh [android|ios|both]

set -e

GEMINI_KEY="AIzaSyASJSDIuPoL9l365TpA7Zvb35-jAoopmOw"
TARGET="${1:-both}"

cd "$(dirname "$0")/.."

echo "🧹 Temizlik yapılıyor..."
flutter clean
flutter pub get

if [[ "$TARGET" == "android" || "$TARGET" == "both" ]]; then
  echo ""
  echo "🤖 Android App Bundle (.aab) build başlıyor..."
  flutter build appbundle --release --dart-define=GEMINI_KEY=$GEMINI_KEY
  echo ""
  echo "✅ Android başarılı!"
  echo "   Konum: build/app/outputs/bundle/release/app-release.aab"
  ls -lh build/app/outputs/bundle/release/app-release.aab 2>/dev/null || true
fi

if [[ "$TARGET" == "ios" || "$TARGET" == "both" ]]; then
  echo ""
  echo "🍎 iOS Release build başlıyor..."
  flutter build ios --release --dart-define=GEMINI_KEY=$GEMINI_KEY
  echo ""
  echo "✅ iOS başarılı!"
  echo "   Şimdi Xcode'da Archive yapmanız gerekiyor:"
  echo "   1. open ios/Runner.xcworkspace"
  echo "   2. Üst menü: Product → Archive"
  echo "   3. Distribute App → App Store Connect → Upload"
fi

echo ""
echo "🎉 Tamamlandı!"
