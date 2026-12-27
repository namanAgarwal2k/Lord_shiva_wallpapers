import 'dart:io';

import 'package:flutter/foundation.dart';

/// Central AdMob configuration.
///
/// Pass production IDs at build time via `--dart-define`:
/// - `ADMOB_APP_ANDROID` / `ADMOB_APP_IOS`
/// - `ADMOB_BANNER_ANDROID` / `ADMOB_BANNER_IOS`
/// - `ADMOB_INTERSTITIAL_ANDROID` / `ADMOB_INTERSTITIAL_IOS`
/// - `ADMOB_REWARDED_ANDROID` / `ADMOB_REWARDED_IOS`
///
/// Also update `com.google.android.gms.ads.APPLICATION_ID` in
/// `android/app/src/main/AndroidManifest.xml` with your live Android App ID.
class AdConfig {
  static const _defaultAppAndroid = 'ca-app-pub-5328933201523290~5706261473';
  static const _defaultAppIos = 'ca-app-pub-3940256099942544~1458002511';
  static const _defaultBannerAndroid = 'ca-app-pub-5328933201523290/5374573884';
  static const _defaultBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const _defaultInterstitialAndroid = 'ca-app-pub-5328933201523290/2099069206';
  static const _defaultInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';
  static const _defaultRewardedAndroid = 'ca-app-pub-5328933201523290/7145298043';
  static const _defaultRewardedIos = 'ca-app-pub-3940256099942544/1712485313';

  static const appAndroid = String.fromEnvironment(
    'ADMOB_APP_ANDROID',
    defaultValue: _defaultAppAndroid,
  );
  static const appIos = String.fromEnvironment(
    'ADMOB_APP_IOS',
    defaultValue: _defaultAppIos,
  );
  static const bannerAndroid = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
    defaultValue: _defaultBannerAndroid,
  );
  static const bannerIos = String.fromEnvironment(
    'ADMOB_BANNER_IOS',
    defaultValue: _defaultBannerIos,
  );
  static const interstitialAndroid = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ANDROID',
    defaultValue: _defaultInterstitialAndroid,
  );
  static const interstitialIos = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_IOS',
    defaultValue: _defaultInterstitialIos,
  );
  static const rewardedAndroid = String.fromEnvironment(
    'ADMOB_REWARDED_ANDROID',
    defaultValue: _defaultRewardedAndroid,
  );
  static const rewardedIos = String.fromEnvironment(
    'ADMOB_REWARDED_IOS',
    defaultValue: _defaultRewardedIos,
  );

  static bool get isIos => !kIsWeb && Platform.isIOS;

  static String get appId => isIos ? appIos : appAndroid;

  static String get bannerUnitId => isIos ? bannerIos : bannerAndroid;

  static String get interstitialUnitId =>
      isIos ? interstitialIos : interstitialAndroid;

  static String get rewardedUnitId => isIos ? rewardedIos : rewardedAndroid;
}
