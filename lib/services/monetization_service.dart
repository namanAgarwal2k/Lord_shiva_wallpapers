import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiv_wallpaper/services/ad_config.dart';
import 'package:shiv_wallpaper/services/ad_service.dart';

const bool kDemoTestOnly =
    bool.fromEnvironment('DEMO_TEST_ONLY', defaultValue: true);
const bool kAllowDemoMonetization =
    bool.fromEnvironment('ALLOW_DEMO_MONETIZATION', defaultValue: false);

class MonetizationIds {
  static const demoRewardedAndroid = AdConfig.demoRewardedAndroid;
  static const demoRewardedIos = AdConfig.demoRewardedIos;
  static const demoAppAndroid = AdConfig.demoAppAndroid;
  static const demoAppIos = AdConfig.demoAppIos;
  static const demoBannerAndroid = AdConfig.demoBannerAndroid;
  static const demoBannerIos = AdConfig.demoBannerIos;

  static const liveRewardedAndroid = AdConfig.liveRewardedAndroid;
  static const liveRewardedIos = AdConfig.liveRewardedIos;

  static const monthlySku = 'sanctum_monthly';
  static const yearlySku = 'sanctum_yearly';
  static const festivalSku = 'sanctum_festival';
}

abstract class IRewardedAdService {
  Future<bool> showOptInRewarded();
}

abstract class ISanctumPassService {
  Future<bool> get isActive;
  Future<void> purchase(String sku);
  Future<void> restore();
}

class DemoGuard {
  static bool get usingDemoIds {
    if (kDemoTestOnly) return true;
    return AdConfig.liveAppAndroid == AdConfig.demoAppAndroid ||
        AdConfig.liveAppIos == AdConfig.demoAppIos ||
        AdConfig.liveRewardedAndroid == AdConfig.demoRewardedAndroid ||
        AdConfig.liveRewardedIos == AdConfig.demoRewardedIos ||
        AdConfig.liveBannerAndroid == AdConfig.demoBannerAndroid ||
        AdConfig.liveBannerIos == AdConfig.demoBannerIos;
  }

  static bool releaseBlocksDemoIds({required bool isRelease}) {
    return isRelease && usingDemoIds && !kAllowDemoMonetization;
  }

  static void assertReleaseSafe({required bool isRelease}) {
    if (releaseBlocksDemoIds(isRelease: isRelease)) {
      throw StateError(
        'Release builds refuse DEMO_TEST_ONLY AdMob/IAP IDs unless ALLOW_DEMO_MONETIZATION=true.',
      );
    }
  }
}

class MonetizationService implements IRewardedAdService, ISanctumPassService {
  MonetizationService({
    SharedPreferences? prefs,
    this.enableAds = true,
    AdService? ads,
  })  : _prefs = prefs,
        ads = ads ?? AdService(enableAds: enableAds);

  SharedPreferences? _prefs;
  final bool enableAds;
  final AdService ads;
  bool _passActive = false;
  DateTime? _adFreeUntil;
  final Set<String> _unlockedPremium = {};
  bool _watermarkRemoved = false;

  static const _passKey = 'sanctum_pass_active';
  static const _adFreeKey = 'ad_free_until';
  static const _unlockKey = 'unlocked_premium_ids';
  static const _watermarkKey = 'watermark_removed';

  bool get showDemoBadge => !kReleaseMode && DemoGuard.usingDemoIds;

  bool _adsBlocked = false;

  bool get adsBlocked => _adsBlocked;

  bool get shouldShowAds => enableAds && !_adsBlocked && !adFreeDarshan;

  String? get lastAdError => ads.lastError;

  Future<void> init() async {
    // Keep the catalogue usable even when a release build still has demo IDs.
    // Ads/IAP stay disabled until live IDs or ALLOW_DEMO_MONETIZATION are set.
    _adsBlocked = DemoGuard.releaseBlocksDemoIds(isRelease: kReleaseMode);
    _prefs ??= await SharedPreferences.getInstance();
    await _restorePass();
    final until = _prefs!.getString(_adFreeKey);
    _adFreeUntil = until == null ? null : DateTime.tryParse(until);
    _unlockedPremium.addAll(_prefs!.getStringList(_unlockKey) ?? const []);
    _watermarkRemoved = _prefs!.getBool(_watermarkKey) ?? false;
    if (enableAds && !_adsBlocked) {
      await ads.initialize();
    }
  }

  @override
  Future<bool> get isActive async => _passActive;

  bool get hasPass => _passActive;

  bool get adFreeDarshan {
    if (_passActive) return true;
    final until = _adFreeUntil;
    return until != null && until.isAfter(DateTime.now());
  }

  bool get watermarkRemoved => _passActive || _watermarkRemoved;

  bool isWallpaperUnlocked(String id, {required bool isPremium}) {
    if (!isPremium) return true;
    return _passActive || _unlockedPremium.contains(id);
  }

  Future<bool> unlockPremiumWallpaper(String id) async {
    if (isWallpaperUnlocked(id, isPremium: true)) return true;
    final watched = await showOptInRewarded();
    if (!watched) return false;
    _unlockedPremium.add(id);
    await _prefs?.setStringList(_unlockKey, _unlockedPremium.toList());
    return true;
  }

  Future<bool> unlockWatermarkFreeExport() async {
    if (watermarkRemoved) return true;
    final watched = await showOptInRewarded();
    if (!watched) return false;
    _watermarkRemoved = true;
    await _prefs?.setBool(_watermarkKey, true);
    return true;
  }

  Future<bool> unlockAdFreeDay() async {
    if (adFreeDarshan) return true;
    final watched = await showOptInRewarded();
    if (!watched) return false;
    _adFreeUntil = DateTime.now().add(const Duration(hours: 24));
    await _prefs?.setString(_adFreeKey, _adFreeUntil!.toIso8601String());
    return true;
  }

  @override
  Future<bool> showOptInRewarded() async {
    if (_passActive) return true;
    if (_adsBlocked) return false;
    if (!enableAds) {
      // Test/demo path: treat the opt-in as granted after the user asked.
      return true;
    }
    return ads.showRewarded();
  }

  @override
  Future<void> purchase(String sku) async {
    // Overnight demo/sandbox handler. Live StoreKit 2 / Play Billing IDs
    // are swapped during founder morning review.
    if (_adsBlocked) {
      throw StateError(
        'Sanctum Pass purchases stay disabled in release until live billing IDs or ALLOW_DEMO_MONETIZATION=true.',
      );
    }
    if (sku != MonetizationIds.monthlySku &&
        sku != MonetizationIds.yearlySku &&
        sku != MonetizationIds.festivalSku) {
      throw ArgumentError('Unknown Sanctum Pass SKU $sku');
    }
    _passActive = true;
    await _prefs?.setBool(_passKey, true);
  }

  @override
  Future<void> restore() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _restorePass();
  }

  Future<void> _restorePass() async {
    if (_adsBlocked) {
      _passActive = false;
      await _prefs?.setBool(_passKey, false);
      return;
    }
    _passActive = _prefs!.getBool(_passKey) ?? false;
  }

  @visibleForTesting
  Future<void> restoreWithAdsBlocked(bool blocked) async {
    _adsBlocked = blocked;
    _prefs ??= await SharedPreferences.getInstance();
    await _restorePass();
  }

  bool get canToggleDemoPass => !kReleaseMode || kAllowDemoMonetization;

  Future<void> setDemoPass(bool active) async {
    if (!canToggleDemoPass || _adsBlocked) {
      throw StateError(
        'Sanctum Pass can only be granted by a purchase or an explicit demo build.',
      );
    }
    _prefs ??= await SharedPreferences.getInstance();
    _passActive = active;
    await _prefs?.setBool(_passKey, active);
  }
}
