import 'dart:io';

import 'package:flutter/foundation.dart';

/// Central AdMob IDs. Official Google test IDs stay the defaults while
/// [kDemoTestOnly] is true. Swap production IDs with the dart-defines listed
/// in `docs/STORE_RELEASE_KIT.md`.
class AdConfig {
  static const demoAppAndroid = 'ca-app-pub-3940256099942544~3347511713';
  static const demoAppIos = 'ca-app-pub-3940256099942544~1458002511';
  static const demoBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const demoBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const demoRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const demoRewardedIos = 'ca-app-pub-3940256099942544/1712485313';

  static const liveAppAndroid = String.fromEnvironment(
    'ADMOB_APP_ANDROID',
    defaultValue: demoAppAndroid,
  );
  static const liveAppIos = String.fromEnvironment(
    'ADMOB_APP_IOS',
    defaultValue: demoAppIos,
  );
  static const liveBannerAndroid = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
    defaultValue: demoBannerAndroid,
  );
  static const liveBannerIos = String.fromEnvironment(
    'ADMOB_BANNER_IOS',
    defaultValue: demoBannerIos,
  );
  static const liveRewardedAndroid = String.fromEnvironment(
    'ADMOB_REWARDED_ANDROID',
    defaultValue: demoRewardedAndroid,
  );
  static const liveRewardedIos = String.fromEnvironment(
    'ADMOB_REWARDED_IOS',
    defaultValue: demoRewardedIos,
  );

  static bool get isIos => !kIsWeb && Platform.isIOS;

  static String get appId => isIos ? liveAppIos : liveAppAndroid;

  static String get bannerUnitId => isIos ? liveBannerIos : liveBannerAndroid;

  static String get rewardedUnitId =>
      isIos ? liveRewardedIos : liveRewardedAndroid;

  static bool get usingDemoIds {
    return liveAppAndroid == demoAppAndroid &&
        liveAppIos == demoAppIos &&
        liveBannerAndroid == demoBannerAndroid &&
        liveBannerIos == demoBannerIos &&
        liveRewardedAndroid == demoRewardedAndroid &&
        liveRewardedIos == demoRewardedIos;
  }
}
