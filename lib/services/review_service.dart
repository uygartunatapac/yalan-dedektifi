import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  static ReviewService get instance => _instance;

  static const _gamesPlayedKey = 'games_completed_count';
  static const _reviewShownKey = 'review_prompt_shown';
  static const _triggerAt = 3;

  Future<void> trackGameCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final shown = prefs.getBool(_reviewShownKey) ?? false;
      if (shown) return;

      final count = (prefs.getInt(_gamesPlayedKey) ?? 0) + 1;
      await prefs.setInt(_gamesPlayedKey, count);

      if (count >= _triggerAt) {
        await _requestReview();
        await prefs.setBool(_reviewShownKey, true);
      }
    } catch (e) {
      debugPrint('⚠️ ReviewService error: $e');
    }
  }

  Future<void> _requestReview() async {
    try {
      final inAppReview = InAppReview.instance;
      if (await inAppReview.isAvailable()) {
        await inAppReview.requestReview();
        debugPrint('⭐ In-app review requested');
      }
    } catch (e) {
      debugPrint('⚠️ Review request failed: $e');
    }
  }
}
