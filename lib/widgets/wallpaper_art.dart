import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

Uint8List? decodeDataUrl(String url) {
  final comma = url.indexOf(',');
  if (comma < 0 || comma == url.length - 1) return null;
  try {
    return base64Decode(url.substring(comma + 1));
  } on FormatException {
    return null;
  }
}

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
    if (url.startsWith('data:image')) {
      final bytes = decodeDataUrl(url);
      if (bytes == null) {
        return const ColoredBox(color: SanctumColors.charcoal);
      }
      return Image.memory(
        bytes,
        fit: fit,
        errorBuilder: (_, __, ___) => const ColoredBox(color: SanctumColors.charcoal),
      );
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      final fallback = WallpaperArt.bundledFallback(url);
      return Image.network(
        url,
        fit: fit,
        // Offline or failed download: show the bundled copy of the same file when
        // one ships in the APK, otherwise a neutral placeholder.
        errorBuilder: (_, __, ___) => fallback == null
            ? const ColoredBox(color: SanctumColors.charcoal)
            : Image.asset(
                fallback,
                fit: fit,
                errorBuilder: (_, __, ___) => const ColoredBox(color: SanctumColors.charcoal),
              ),
      );
    }
    return const ColoredBox(color: SanctumColors.charcoal);
  }
}

ImageProvider wallpaperImageProvider(String url) {
  if (WallpaperArt.isAsset(url)) {
    return AssetImage(WallpaperArt.assetPath(url));
  }
  if (url.startsWith('data:image')) {
    final bytes = decodeDataUrl(url);
    if (bytes != null) return MemoryImage(bytes);
  }
  if (url.startsWith('http://') || url.startsWith('https://')) {
    return NetworkImage(url);
  }
  return const AssetImage('assets/logo.png');
}
