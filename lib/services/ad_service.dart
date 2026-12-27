import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shiv_wallpaper/services/ad_config.dart';

/// Loads official AdMob banners/rewarded videos. Safe to construct in tests:
/// set [enableAds] to false so Mobile Ads is never initialized.
class AdService {
  AdService({this.enableAds = true});

  final bool enableAds;
  RewardedAd? _rewarded;
  bool _initialized = false;
  bool _loadingRewarded = false;
  Completer<void>? _preloadWait;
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
    } catch (error) {
      lastError = error.toString();
      _initialized = false;
    }
  }

  Future<void> preloadRewarded() async {
    if (!isReady || _rewarded != null) return;
    if (_loadingRewarded) {
      await _preloadWait?.future;
      return;
    }
    _loadingRewarded = true;
    final loaded = Completer<void>();
    _preloadWait = loaded;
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
      if (identical(_preloadWait, loaded)) {
        _preloadWait = null;
      }
    }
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
  }
}
