import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsService {
  static InterstitialAd? _interstitial;
  static bool _initialized = false;

  // Google's official test interstitial unit IDs. Replace only after store setup.
  static const String _androidInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const String _iosInterstitial = 'ca-app-pub-3940256099942544/4411468910';

  static Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    await MobileAds.instance.initialize();
    _initialized = true;
    _loadInterstitial();
  }

  static String get _unitId => defaultTargetPlatform == TargetPlatform.iOS
      ? _iosInterstitial : _androidInterstitial;

  static void _loadInterstitial() {
    if (!_initialized || kIsWeb) return;
    InterstitialAd.load(
      adUnitId: _unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) {
          _interstitial = null;
          debugPrint('Interstitial failed: $error');
        },
      ),
    );
  }

  static Future<void> showInterstitial() async {
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    final completer = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete();
      },
    );
    ad.show();
    await completer.future;
  }
}
