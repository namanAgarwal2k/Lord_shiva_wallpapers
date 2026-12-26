import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shiv_wallpaper/models/wallpaper.dart';
import 'package:shiv_wallpaper/services/wallpaper_catalogue_service.dart';

final wallpaperCatalogueServiceProvider =
    Provider<WallpaperCatalogueService>((ref) {
  return WallpaperCatalogueService();
});

final wallpaperCatalogueProvider =
    FutureProvider<WallpaperCatalogue>((ref) async {
  final service = ref.watch(wallpaperCatalogueServiceProvider);
  return service.fetchCatalogue();
});
