import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/screens/sanctum_shell.dart';
import 'package:shiv_wallpaper/services/ad_service.dart';
import 'package:shiv_wallpaper/services/monetization_service.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  final ads = AdService();
  await ads.initialize();
  final controller = SanctumController(
    monetizationService: MonetizationService(ads: ads),
  );
  runApp(SanctumApp(controller: controller));
  await controller.bootstrap();
}

class SanctumApp extends StatelessWidget {
  const SanctumApp({super.key, required this.controller});

  final SanctumController controller;

  @override
  Widget build(BuildContext context) {
    return SanctumScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Lord Shiva Wallpapers',
            theme: SanctumTheme.dark(),
            home: const SanctumShell(),
          );
        },
      ),
    );
  }
}
