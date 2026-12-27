import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/services/auto_wallpaper_service.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/services/favorites_service.dart';
import 'package:shiv_wallpaper/services/japa_audio_service.dart';
import 'package:shiv_wallpaper/services/monetization_service.dart';
import 'package:shiv_wallpaper/services/wallpaper_apply_service.dart';

class SanctumController extends ChangeNotifier {
  SanctumController({
    CatalogueService? catalogueService,
    MonetizationService? monetizationService,
    JapaAudioService? japaAudioService,
    AutoWallpaperService? autoWallpaperService,
    WallpaperApplyService? wallpaperApplyService,
    FavoritesService? favoritesService,
  })  : catalogueService = catalogueService ?? CatalogueService(),
        monetization = monetizationService ?? MonetizationService(),
        japa = japaAudioService ?? JapaAudioService(),
        autoWallpaper = autoWallpaperService ?? AutoWallpaperService(),
        wallpaperApply = wallpaperApplyService ?? WallpaperApplyService(),
        favorites = favoritesService ?? FavoritesService();

  final CatalogueService catalogueService;
  final MonetizationService monetization;
  final JapaAudioService japa;
  final AutoWallpaperService autoWallpaper;
  final WallpaperApplyService wallpaperApply;
  final FavoritesService favorites;

  Catalogue? catalogue;
  String localeCode = 'en';
  String source = 'bundled';
  bool ready = false;
  String? error;
  bool japaHaptics = true;
  bool clockPreviewDefault = true;

  String t(String key) => SanctumCopy.t(key, localeCode);

  Future<void> bootstrap({bool refreshRemote = true}) async {
    try {
      await monetization.init();
      await japa.init();
      await autoWallpaper.init();
      await favorites.init();
      final prefs = await SharedPreferences.getInstance();
      localeCode = prefs.getString('sanctum_locale') ?? 'en';
      japaHaptics = prefs.getBool('japa_haptics') ?? true;
      clockPreviewDefault = prefs.getBool('lock_clock_preview') ?? true;
      japa.hapticsEnabled = japaHaptics;
      final loaded = await catalogueService.load(refreshRemote: refreshRemote);
      catalogue = loaded.catalogue;
      source = loaded.source;
      ready = true;
    } catch (err) {
      error = err.toString();
      ready = true;
    }
    notifyListeners();
  }

  void setLocale(String code) {
    localeCode = code;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('sanctum_locale', code);
    });
  }

  void refresh() => notifyListeners();

  Future<void> setJapaHaptics(bool enabled) async {
    japaHaptics = enabled;
    japa.hapticsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('japa_haptics', enabled);
  }

  Future<void> setClockPreviewDefault(bool enabled) async {
    clockPreviewDefault = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lock_clock_preview', enabled);
  }

  DailyMantraCard get todayMantra =>
      catalogue!.mantraForDate(DateTime.now());

  WallpaperItem? wallpaperFor(DailyMantraCard mantra) =>
      catalogue?.wallpaperById(mantra.wallpaperId);

  Future<void> toggleFavorite(String id) async {
    await favorites.toggle(id);
    notifyListeners();
  }

  List<WallpaperItem> get savedWallpapers {
    final items = catalogue?.wallpapers ?? const <WallpaperItem>[];
    return items.where((item) => favorites.contains(item.id)).toList();
  }
}

class SanctumScope extends InheritedNotifier<SanctumController> {
  const SanctumScope({
    super.key,
    required SanctumController controller,
    required super.child,
  }) : super(notifier: controller);

  static SanctumController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SanctumScope>();
    assert(scope != null, 'SanctumScope missing');
    return scope!.notifier!;
  }
}
