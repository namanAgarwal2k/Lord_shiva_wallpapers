import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/screens/gallery_screen.dart';
import 'package:shiv_wallpaper/screens/japa_screen.dart';
import 'package:shiv_wallpaper/screens/sanctum_home.dart';
import 'package:shiv_wallpaper/screens/settings_screen.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/sanctum_banner_ad.dart';
import 'package:shiv_wallpaper/widgets/sanctum_surface.dart';
import 'package:shiv_wallpaper/widgets/shimmer.dart';

class SanctumShell extends StatefulWidget {
  const SanctumShell({super.key});

  @override
  State<SanctumShell> createState() => _SanctumShellState();
}

class _SanctumShellState extends State<SanctumShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    if (!app.ready) {
      return const Scaffold(
        backgroundColor: SanctumColors.amoled,
        body: SanctumShimmer(),
      );
    }
    if (app.catalogue == null) {
      return Scaffold(
        backgroundColor: SanctumColors.amoled,
        body: Center(
          child: Text(app.error ?? 'Unable to load sanctum', style: const TextStyle(color: SanctumColors.ash)),
        ),
      );
    }

    final pages = const [
      SanctumHome(),
      GalleryScreen(),
      JapaScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: SanctumColors.amoled,
      body: SanctumSurface(child: SafeArea(child: pages[_index])),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_index == 0 || _index == 1) const SanctumBannerAd(),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            destinations: [
              NavigationDestination(icon: const Icon(Icons.temple_hindu_outlined), label: app.t('tabSanctum')),
              NavigationDestination(icon: const Icon(Icons.grid_view_rounded), label: app.t('tabGallery')),
              NavigationDestination(icon: const Icon(Icons.self_improvement), label: app.t('tabJapa')),
              NavigationDestination(icon: const Icon(Icons.workspace_premium_outlined), label: app.t('tabSettings')),
            ],
          ),
        ],
      ),
    );
  }
}
