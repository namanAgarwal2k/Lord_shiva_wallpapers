import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiv_wallpaper/services/ad_config.dart';
import 'package:shiv_wallpaper/services/ad_service.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/services/japa_audio_service.dart';
import 'package:shiv_wallpaper/services/monetization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('CatalogueService loads bundled starter pack offline', () async {
    SharedPreferences.setMockInitialValues({});
    final json = File('assets/catalogue/catalogue.json').readAsStringSync();
    final service = CatalogueService(
      assetLoader: (_) async => json,
      cacheDirectory: () async => Directory.systemTemp.createTempSync('catalogue-test'),
    );
    final result = await service.load(refreshRemote: false);
    expect(result.source, 'bundled');
    expect(result.catalogue.wallpapers.length, 24);
    expect(result.catalogue.collections.length, 6);
    expect(File('assets/wallpapers/shiva-001.jpg').existsSync(), isTrue);
    expect(File('assets/audio/om_namah_shivaya.mp3').existsSync(), isTrue);
    expect(File('assets/audio/shiva_tandav.mp3').existsSync(), isTrue);
  });

  test('MonetizationService gates premium wallpapers and status share behind rewarded ads', () async {
    SharedPreferences.setMockInitialValues({});
    final service = MonetizationService(enableAds: false);
    await service.init();
    expect(service.shouldShowAds, isFalse);
    expect(service.isWallpaperUnlocked('shiva-006', isPremium: true), isFalse);
    expect(await service.unlockPremiumWallpaper('shiva-006'), isTrue);
    expect(service.isWallpaperUnlocked('shiva-006', isPremium: true), isTrue);
    expect(await service.watchRewardedForStatusShare(), isTrue);
    expect(await service.showInterstitialAd(), isTrue);
  });

  test('AdConfig exposes unit IDs and AdService stays inert off-device', () async {
    expect(AdConfig.appAndroid, isNotEmpty);
    expect(AdConfig.bannerAndroid, isNotEmpty);
    expect(AdConfig.interstitialAndroid, isNotEmpty);
    expect(AdConfig.rewardedAndroid, isNotEmpty);
    final ads = AdService(enableAds: false);
    await ads.initialize();
    expect(ads.isReady, isFalse);
    expect(await ads.showInterstitial(), isTrue);
    expect(await ads.showRewarded(), isTrue);
  });

  test('Interstitial cooldown and view cadence throttle ads cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final service = MonetizationService(
      enableAds: true,
      interstitialCooldown: const Duration(seconds: 45),
      viewsPerInterstitial: 3,
    );
    await service.init();
    expect(service.shouldShowAds, isTrue);
    expect(await service.recordWallpaperViewAndMaybeShowInterstitial(), isFalse);
    expect(await service.recordWallpaperViewAndMaybeShowInterstitial(), isFalse);
    // 3rd view attempts interstitial (returns false off-device since AdService is not ready)
    expect(await service.recordWallpaperViewAndMaybeShowInterstitial(), isFalse);
  });

  test('JapaAudioService rolls over after bead 108 and tracks a mala', () async {
    SharedPreferences.setMockInitialValues({});
    final japa = JapaAudioService(enableAudio: false);
    await japa.init();
    for (var i = 0; i < 108; i++) {
      await japa.tapBead();
    }
    expect(japa.state.bead, 108);
    expect(japa.state.completedMalasToday, 1);
    await japa.tapBead();
    expect(japa.state.bead, 1);

    // Verify streak & bead persist across service restarts
    final japa2 = JapaAudioService(enableAudio: false);
    await japa2.init();
    expect(japa2.state.bead, 1);
    expect(japa2.state.streakDays, 1);
    expect(japa2.state.completedMalasToday, 1);
  });
}
