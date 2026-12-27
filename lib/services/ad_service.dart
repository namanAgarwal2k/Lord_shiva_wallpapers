import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shiv_wallpaper/services/ad_config.dart';

/// Loads official AdMob banners, interstitials, and rewarded videos. Safe to
/// construct in tests: set [enableAds] to false so Mobile Ads is never initialized.
class AdService {
  AdService({this.enableAds = true});

  final bool enableAds;
  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  bool _initialized = false;
  bool _loadingRewarded = false;
  bool _loadingInterstitial = false;
  Completer<void>? _rewardedWait;
  Completer<void>? _interstitialWait;
  String? lastError;

  bool get isReady => enableAds && _initialized && _supportsMobileAds;

  bool get _supportsMobileAds {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  Future<void> initialize() async {
    if (!enableAds || !_supportsMobileAds || _initialized) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      unawaited(preloadRewarded());
      unawaited(preloadInterstitial());
    } catch (error) {
      lastError = error.toString();
      _initialized = false;
    }
  }

  Future<void> preloadRewarded() async {
    if (!isReady || _rewarded != null) return;
    if (_loadingRewarded) {
      await _rewardedWait?.future;
      return;
    }
    _loadingRewarded = true;
    final loaded = Completer<void>();
    _rewardedWait = loaded;
    try {
      await RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _rewarded = ad;
            lastError = null;
            if (!loaded.isCompleted) loaded.complete();
          },
          onAdFailedToLoad: (error) {
            _rewarded = null;
            lastError = error.message;
            if (!loaded.isCompleted) loaded.complete();
          },
        ),
      );
      await loaded.future;
    } catch (error) {
      lastError = error.toString();
      _rewarded = null;
      if (!loaded.isCompleted) loaded.complete();
    } finally {
      _loadingRewarded = false;
      if (identical(_rewardedWait, loaded)) {
        _rewardedWait = null;
      }
    }
  }

  Future<void> preloadInterstitial() async {
    if (!isReady || _interstitial != null) return;
    if (_loadingInterstitial) {
      await _interstitialWait?.future;
      return;
    }
    _loadingInterstitial = true;
    final loaded = Completer<void>();
    _interstitialWait = loaded;
    try {
      await InterstitialAd.load(
        adUnitId: AdConfig.interstitialUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitial = ad;
            lastError = null;
            if (!loaded.isCompleted) loaded.complete();
          },
          onAdFailedToLoad: (error) {
            _interstitial = null;
            lastError = error.message;
            if (!loaded.isCompleted) loaded.complete();
          },
        ),
      );
      await loaded.future;
    } catch (error) {
      lastError = error.toString();
      _interstitial = null;
      if (!loaded.isCompleted) loaded.complete();
    } finally {
      _loadingInterstitial = false;
      if (identical(_interstitialWait, loaded)) {
        _interstitialWait = null;
      }
    }
  }

  Future<bool> showInterstitial() async {
    if (!enableAds) return true;
    if (!isReady) {
      lastError = 'Ads are not available on this device.';
      return false;
    }
    if (_interstitial == null) {
      await preloadInterstitial();
    }
    final ad = _interstitial;
    if (ad == null) {
      lastError ??= 'The interstitial ad could not load.';
      return false;
    }
    _interstitial = null;
    final finished = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (shown) {
        shown.dispose();
        preloadInterstitial();
        if (!finished.isCompleted) finished.complete(true);
      },
      onAdFailedToShowFullScreenContent: (shown, error) {
        shown.dispose();
        lastError = error.message;
        preloadInterstitial();
        if (!finished.isCompleted) finished.complete(false);
      },
    );
    try {
      await ad.show();
    } catch (error) {
      lastError = error.toString();
      ad.dispose();
      preloadInterstitial();
      return false;
    }
    return finished.future;
  }

  Future<bool> showRewarded() async {
    if (!enableAds) return true;
    if (!isReady) {
      lastError = 'Ads are not available on this device.';
      return false;
    }
    if (_rewarded == null) {
      await preloadRewarded();
    }
    final ad = _rewarded;
    if (ad == null) {
      lastError ??= 'The rewarded video could not load.';
      return false;
    }
    _rewarded = null;
    final finished = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (shown) {
        shown.dispose();
        preloadRewarded();
        if (!finished.isCompleted) finished.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (shown, error) {
        shown.dispose();
        lastError = error.message;
        preloadRewarded();
        if (!finished.isCompleted) finished.complete(false);
      },
    );
    try {
      await ad.show(onUserEarnedReward: (_, __) {
        earned = true;
      });
    } catch (error) {
      lastError = error.toString();
      ad.dispose();
      preloadRewarded();
      return false;
    }
    return finished.future;
  }

  void dispose() {
    _rewarded?.dispose();
    _rewarded = null;
    _interstitial?.dispose();
    _interstitial = null;
  }
}
