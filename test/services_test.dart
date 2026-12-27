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
    expect(File('assets/audio/om_namah_shivaya.wav').existsSync(), isTrue);
    expect(File('assets/audio/temple_bell.wav').existsSync(), isTrue);
  });

  test('MonetizationService keeps DEMO_TEST_ONLY guard and unlocks after opt-in', () async {
    SharedPreferences.setMockInitialValues({});
    expect(kDemoTestOnly, isTrue);
    DemoGuard.assertReleaseSafe(isRelease: false);
    expect(
      () => DemoGuard.assertReleaseSafe(isRelease: true),
      throwsStateError,
    );
    expect(DemoGuard.releaseBlocksDemoIds(isRelease: true), isTrue);
    SharedPreferences.setMockInitialValues({'sanctum_pass_active': true});
    final restored = MonetizationService(enableAds: false);
    await restored.init();
    expect(restored.hasPass, isTrue);
    await restored.restoreWithAdsBlocked(true);
    expect(restored.hasPass, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('sanctum_pass_active'), isFalse);
    final service = MonetizationService(enableAds: false);
    await service.init();
    expect(service.isWallpaperUnlocked('shiva-006', isPremium: true), isFalse);
    expect(await service.unlockPremiumWallpaper('shiva-006'), isTrue);
    expect(service.watermarkRemoved, isFalse);
    expect(await service.unlockWatermarkFreeExport(), isTrue);
    expect(service.watermarkRemoved, isTrue);
    expect(service.canToggleDemoPass, isTrue);
    await service.setDemoPass(true);
    expect(service.hasPass, isTrue);
    await service.setDemoPass(false);
    expect(service.hasPass, isFalse);
  });

  test('AdConfig keeps official Google test IDs and AdService stays inert off-device', () async {
    expect(AdConfig.demoAppAndroid, 'ca-app-pub-3940256099942544~3347511713');
    expect(AdConfig.demoAppIos, 'ca-app-pub-3940256099942544~1458002511');
    expect(AdConfig.demoBannerAndroid, 'ca-app-pub-3940256099942544/6300978111');
    expect(AdConfig.demoBannerIos, 'ca-app-pub-3940256099942544/2934735716');
    expect(AdConfig.demoRewardedAndroid, 'ca-app-pub-3940256099942544/5224354917');
    expect(AdConfig.demoRewardedIos, 'ca-app-pub-3940256099942544/1712485313');
    final ads = AdService(enableAds: false);
    await ads.initialize();
    expect(ads.isReady, isFalse);
    expect(await ads.showRewarded(), isTrue);
  });

  test('24h ad-free hides banners without granting premium unlocks', () async {
    SharedPreferences.setMockInitialValues({
      'ad_free_until': DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
    });
    final service = MonetizationService(enableAds: true);
    await service.init();
    expect(service.adFreeDarshan, isTrue);
    expect(service.shouldShowAds, isFalse);
    expect(service.isWallpaperUnlocked('shiva-006', isPremium: true), isFalse);
    expect(await service.unlockPremiumWallpaper('shiva-006'), isFalse);
    expect(service.isWallpaperUnlocked('shiva-006', isPremium: true), isFalse);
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
  });
}
