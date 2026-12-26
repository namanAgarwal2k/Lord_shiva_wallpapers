import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

class WallpaperArtImage extends StatelessWidget {
  const WallpaperArtImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
  });

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (WallpaperArt.isAsset(url)) {
      return Image.asset(
        WallpaperArt.assetPath(url),
        fit: fit,
        errorBuilder: (_, __, ___) => const ColoredBox(color: SanctumColors.charcoal),
      );
    }
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, __, ___) => const ColoredBox(color: SanctumColors.charcoal),
    );
  }
}

ImageProvider wallpaperImageProvider(String url) {
  if (WallpaperArt.isAsset(url)) {
    return AssetImage(WallpaperArt.assetPath(url));
  }
  return NetworkImage(url);
}
