import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/main.dart';
import 'package:shiv_wallpaper/services/auto_wallpaper_service.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/services/japa_audio_service.dart';
import 'package:shiv_wallpaper/services/monetization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SanctumController> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final catalogueJson = File('assets/catalogue/catalogue.json').readAsStringSync();
    final controller = SanctumController(
      catalogueService: CatalogueService(
        assetLoader: (_) async => catalogueJson,
        cacheDirectory: () async => Directory.systemTemp.createTempSync('sanctum-settings'),
      ),
      monetizationService: MonetizationService(enableAds: false),
      japaAudioService: JapaAudioService(enableAudio: false),
      autoWallpaperService: AutoWallpaperService(enablePlatform: false),
    );
    await tester.runAsync(() => controller.bootstrap(refreshRemote: false));
    await tester.pumpWidget(SanctumApp(controller: controller));
    await tester.pump();
    await tester.tap(find.text('Pass'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return controller;
  }

  testWidgets('Settings language switch re-renders Pass and other tabs', (tester) async {
    await pumpApp(tester);
    expect(find.text('Shiva Sanctum Pass'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-language')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('शिव सैंक्टम पास'), findsOneWidget);
    expect(find.text('हिंदी'), findsWidgets);
    expect(find.text('मंदिर'), findsOneWidget);
    expect(find.text('गैलरी'), findsOneWidget);
  });

  testWidgets('Settings toggles flip switches, badges, and persist', (tester) async {
    final controller = await pumpApp(tester);

    await _tapSetting(tester, 'settings-somwar');
    expect(controller.autoWallpaper.somwarEnabled, isTrue);
    expect(find.text('Monday reminder on'), findsOneWidget);

    await _tapSetting(tester, 'settings-festival');
    expect(controller.autoWallpaper.festivalEnabled, isTrue);
    expect(find.text('Festival alerts on'), findsOneWidget);

    await _tapSetting(tester, 'settings-haptics');
    expect(controller.japaHaptics, isFalse);
    expect(find.text('Japa haptics off'), findsOneWidget);

    await _tapSetting(tester, 'settings-clock');
    expect(controller.clockPreviewDefault, isFalse);
    expect(find.text('Preview default off'), findsOneWidget);

    await _tapSetting(tester, 'settings-pass-demo');
    expect(controller.monetization.hasPass, isTrue);
    expect(find.text('Demo pass active'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('pass-status-badge')),
      -240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump();
    expect(find.text('Sanctum Pass on'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('auto_somwar'), isTrue);
    expect(prefs.getBool('auto_festival'), isTrue);
    expect(prefs.getBool('japa_haptics'), isFalse);
    expect(prefs.getBool('lock_clock_preview'), isFalse);
    expect(prefs.getBool('sanctum_pass_active'), isTrue);
  });
}

Future<void> _tapSetting(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.scrollUntilVisible(finder, 240, scrollable: find.byType(Scrollable).last);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
