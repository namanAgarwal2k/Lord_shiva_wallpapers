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

  testWidgets('Quiet Sanctum renders offline home and switches to Hindi', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final catalogueJson = File('assets/catalogue/catalogue.json').readAsStringSync();
    final controller = SanctumController(
      catalogueService: CatalogueService(
        assetLoader: (_) async => catalogueJson,
        cacheDirectory: () async => Directory.systemTemp.createTempSync('sanctum-cache'),
      ),
      monetizationService: MonetizationService(enableAds: false),
      japaAudioService: JapaAudioService(enableAudio: false),
      autoWallpaperService: AutoWallpaperService(enablePlatform: false),
    );
    await tester.runAsync(() => controller.bootstrap(refreshRemote: false));
    await tester.pumpWidget(SanctumApp(controller: controller));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Shiv Wallpaper & Jaap Counter'), findsOneWidget);
    expect(find.text('Sanctum'), findsOneWidget);
    expect(find.text(controller.todayMantra.sanskrit), findsWidgets);

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('मंदिर'), findsOneWidget);
    expect(find.text('गैलरी'), findsOneWidget);

    await tester.tap(find.text('गैलरी'));
    await tester.pump();
    expect(find.byKey(const Key('sanctum-banner-ad')), findsNothing);
    await tester.tap(find.text('जप'));
    await tester.pump();
    expect(find.byKey(const Key('sanctum-banner-ad')), findsNothing);
  });
}
