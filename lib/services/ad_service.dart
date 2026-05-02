import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  static AdService get instance => _instance;

  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoading = false;
  bool _isInitialized = false;

  static const _consentKey = 'ad_consent_status';
  bool _consentGiven = false;
  bool _consentAsked = false;

  bool get consentGiven => _consentGiven;
  bool get consentAsked => _consentAsked;

  // ─── Gerçek (Production) Reklam ID'leri ───
  // Build komutuyla geçirilir: --dart-define=AD_BANNER_ANDROID=ca-app-pub-XXX/YYY
  static const String _prodBannerAndroid = String.fromEnvironment(
      'AD_BANNER_ANDROID', defaultValue: 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX');
  static const String _prodBannerIos = String.fromEnvironment(
      'AD_BANNER_IOS', defaultValue: 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX');
  static const String _prodRewardedAndroid = String.fromEnvironment(
      'AD_REWARDED_ANDROID', defaultValue: 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX');
  static const String _prodRewardedIos = String.fromEnvironment(
      'AD_REWARDED_IOS', defaultValue: 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX');

  // ─── Test Reklam ID'leri (Google'ın resmi test ID'leri) ───
  static const String _testBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testRewardedIos = 'ca-app-pub-3940256099942544/1712485313';

  static bool _isPlaceholder(String id) => id.contains('XXXX');

  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      final prod = _prodBannerAndroid;
      return _isPlaceholder(prod) ? _testBannerAndroid : prod;
    } else if (Platform.isIOS) {
      final prod = _prodBannerIos;
      return _isPlaceholder(prod) ? _testBannerIos : prod;
    }
    return '';
  }

  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      final prod = _prodRewardedAndroid;
      return _isPlaceholder(prod) ? _testRewardedAndroid : prod;
    } else if (Platform.isIOS) {
      final prod = _prodRewardedIos;
      return _isPlaceholder(prod) ? _testRewardedIos : prod;
    }
    return '';
  }

  // ─── Consent ───

  Future<void> loadConsentStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final status = prefs.getString(_consentKey);
      if (status != null) {
        _consentAsked = true;
        _consentGiven = status == 'accepted';
      }
    } catch (_) {}
  }

  Future<void> setConsentStatus(bool accepted) async {
    _consentAsked = true;
    _consentGiven = accepted;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_consentKey, accepted ? 'accepted' : 'declined');
    } catch (_) {}

    if (_isInitialized) {
      final config = RequestConfiguration(
        tagForChildDirectedTreatment:
            TagForChildDirectedTreatment.unspecified,
        maxAdContentRating: MaxAdContentRating.pg,
      );
      MobileAds.instance.updateRequestConfiguration(config);
    }
  }

  // ─── SDK Initialization ───

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await loadConsentStatus();
      await MobileAds.instance.initialize();
      _isInitialized = true;
      debugPrint('🎬 AdMob SDK başlatıldı.');
      loadRewardedAd();
    } catch (e) {
      debugPrint('⚠️ AdMob başlatma hatası: $e');
    }
  }

  bool get isInitialized => _isInitialized;

  // ─── Banner Ad ───

  BannerAd createBannerAd({VoidCallback? onLoaded, VoidCallback? onFailed}) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('✅ Banner reklam yüklendi.');
          onLoaded?.call();
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('❌ Banner yüklenemedi: ${error.message}');
          ad.dispose();
          onFailed?.call();
        },
      ),
    );
  }

  // ─── Rewarded Ad ───

  void loadRewardedAd() {
    if (_rewardedAd != null || _isRewardedAdLoading) return;

    _isRewardedAdLoading = true;
    debugPrint('📥 Ödüllü reklam yükleniyor...');

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedAdLoading = false;
          debugPrint('✅ Ödüllü reklam yüklendi ve hazır.');

          _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              debugPrint('📤 Reklam kapatıldı.');
              ad.dispose();
              _rewardedAd = null;
              loadRewardedAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('❌ Reklam gösterilemedi: ${error.message}');
              ad.dispose();
              _rewardedAd = null;
              loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _isRewardedAdLoading = false;
          debugPrint('❌ Ödüllü reklam yüklenemedi: ${error.message}');
          // 30 saniye sonra tekrar dene
          Future.delayed(const Duration(seconds: 30), () {
            loadRewardedAd();
          });
        },
      ),
    );
  }

  bool get isRewardedAdReady => _rewardedAd != null;

  Future<void> showRewardedAd({
    required Function(int amount) onUserEarnedReward,
    VoidCallback? onAdNotReady,
  }) async {
    if (_rewardedAd == null) {
      debugPrint('⚠️ Ödüllü reklam henüz hazır değil.');
      onAdNotReady?.call();
      loadRewardedAd();
      return;
    }

    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        debugPrint(
          '🎁 Kullanıcı ödül kazandı: ${reward.amount} ${reward.type}',
        );
        onUserEarnedReward(reward.amount.toInt());
      },
    );
  }

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}
