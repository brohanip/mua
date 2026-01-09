import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ads/ad_helper.dart';
import 'premium_service.dart';

class AdManager {
  AdManager._internal();
  static final AdManager instance = AdManager._internal();

  InterstitialAd? _interstitial;
  bool _loading = false;
  Completer<void>? _onClose;

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    await _loadInterstitialIfNeeded();
  }

  Future<void> _loadInterstitialIfNeeded() async {
    if (_interstitial != null || _loading) return;
    _loading = true;
    await InterstitialAd.load(
      adUnitId: AdHelper.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitial = ad;
          _loading = false;
          ad.setImmersiveMode(true);
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (Ad ad) {
              ad.dispose();
              _interstitial = null;
              _onClose?..complete();
              _onClose = null;
              _loadInterstitialIfNeeded();
            },
            onAdFailedToShowFullScreenContent: (Ad ad, AdError error) {
              ad.dispose();
              _interstitial = null;
              _onClose?..complete();
              _onClose = null;
              _loadInterstitialIfNeeded();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          _loading = false;
          _interstitial = null;
        },
      ),
    );
  }

  Future<void> showInterstitial() async {
    if (await PremiumService.instance.isPremium()) return;
    if (_interstitial != null) {
      _interstitial!.show();
      _interstitial = null;
      await _loadInterstitialIfNeeded();
    } else {
      await _loadInterstitialIfNeeded();
    }
  }

  Future<void> showInterstitialAndWait() async {
    if (await PremiumService.instance.isPremium()) return;
    if (_interstitial == null) {
      await _loadInterstitialIfNeeded();
      if (_interstitial == null) return; // give up silently
    }
    _onClose = Completer<void>();
    _interstitial!.show();
    _interstitial = null;
    await _onClose!.future;
    await _loadInterstitialIfNeeded();
  }
}


