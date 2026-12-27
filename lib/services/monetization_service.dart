import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiv_wallpaper/services/ad_service.dart';

abstract class IRewardedAdService {
  Future<bool> showOptInRewarded();
}

class MonetizationService implements IRewardedAdService {
  MonetizationService({
    SharedPreferences? prefs,
    this.enableAds = true,
    AdService? ads,
    Duration interstitialCooldown = const Duration(seconds: 45),
    int viewsPerInterstitial = 3,
  })  : _prefs = prefs,
        ads = ads ?? AdService(enableAds: enableAds),
        _interstitialCooldown = interstitialCooldown,
        _viewsPerInterstitial = viewsPerInterstitial;

  SharedPreferences? _prefs;
  final bool enableAds;
  final AdService ads;
  final Duration _interstitialCooldown;
  final int _viewsPerInterstitial;

  final Set<String> _unlockedPremium = {};
  DateTime? _lastInterstitialAt;
  int _wallpaperViewCount = 0;

  static const _unlockKey = 'unlocked_premium_ids';

  bool get shouldShowAds => enableAds;

  String? get lastAdError => ads.lastError;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _unlockedPremium.addAll(_prefs!.getStringList(_unlockKey) ?? const []);
    if (enableAds) {
      await ads.initialize();
    }
  }

  bool isWallpaperUnlocked(String id, {required bool isPremium}) {
    if (!isPremium) return true;
    return _unlockedPremium.contains(id);
  }

  Future<bool> unlockPremiumWallpaper(String id) async {
    if (isWallpaperUnlocked(id, isPremium: true)) return true;
    final watched = await showOptInRewarded();
    if (!watched) return false;
    _unlockedPremium.add(id);
    await _prefs?.setStringList(_unlockKey, _unlockedPremium.toList());
    return true;
  }

  /// Gates each Status Card share behind a rewarded video ad.
  Future<bool> watchRewardedForStatusShare() async {
    return showOptInRewarded();
  }

  Future<bool> showInterstitialAd({bool respectCooldown = true}) async {
    if (!shouldShowAds) return true;
    final now = DateTime.now();
    if (respectCooldown && _lastInterstitialAt != null) {
      if (now.difference(_lastInterstitialAt!) < _interstitialCooldown) {
        return false;
      }
    }
    final shown = await ads.showInterstitial();
    if (shown) {
      _lastInterstitialAt = DateTime.now();
    }
    return shown;
  }

  Future<bool> recordWallpaperViewAndMaybeShowInterstitial() async {
    if (!shouldShowAds) return false;
    _wallpaperViewCount += 1;
    if (_wallpaperViewCount % _viewsPerInterstitial != 0) {
      return false;
    }
    return showInterstitialAd(respectCooldown: true);
  }

  @override
  Future<bool> showOptInRewarded() async {
    if (!enableAds) {
      return true;
    }
    return ads.showRewarded();
  }
}
