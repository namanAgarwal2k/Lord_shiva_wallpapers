import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/services/image_cache_service.dart';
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
        errorBuilder: (_, __, ___) => const _OfflinePlaceholder(),
      );
    }
    if (url.startsWith('data:image')) {
      final bytes = decodeDataUrl(url);
      if (bytes == null) {
        return const _OfflinePlaceholder();
      }
      return Image.memory(
        bytes,
        fit: fit,
        errorBuilder: (_, __, ___) => const _OfflinePlaceholder(),
      );
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return _CachedNetworkArt(url: url, fit: fit);
    }
    return const _OfflinePlaceholder();
  }
}

class _CachedNetworkArt extends StatefulWidget {
  const _CachedNetworkArt({required this.url, required this.fit});

  final String url;
  final BoxFit fit;

  @override
  State<_CachedNetworkArt> createState() => _CachedNetworkArtState();
}

class _CachedNetworkArtState extends State<_CachedNetworkArt> {
  Future<Uint8List>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _CachedNetworkArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _load();
    }
  }

  void _load() {
    if (ImageCacheService.instance.getCachedSync(widget.url) != null) {
      _future = null;
      return;
    }
    _future = ImageCacheService.instance.loadNetworkBytes(widget.url);
  }

  @override
  Widget build(BuildContext context) {
    final mem = ImageCacheService.instance.getCachedSync(widget.url);
    if (mem != null) {
      return Image.memory(
        mem,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) =>
            _fallbackOrOffline(WallpaperArt.bundledFallback(widget.url)),
      );
    }
    final fallback = WallpaperArt.bundledFallback(widget.url);
    return FutureBuilder<Uint8List>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Image.memory(
            snapshot.data!,
            fit: widget.fit,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => _fallbackOrOffline(fallback),
          );
        }
        if (snapshot.hasError) {
          return _fallbackOrOffline(fallback);
        }
        return const ColoredBox(
          color: SanctumColors.charcoal,
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: SanctumColors.gold,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _fallbackOrOffline(String? fallback) {
    if (fallback != null) {
      return Image.asset(
        fallback,
        fit: widget.fit,
        errorBuilder: (_, __, ___) => const _OfflinePlaceholder(),
      );
    }
    return _OfflinePlaceholder(
      onRetry: () => setState(_load),
    );
  }
}

class _OfflinePlaceholder extends StatelessWidget {
  const _OfflinePlaceholder({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onRetry,
      child: const ColoredBox(
        color: SanctumColors.charcoal,
        child: Center(
          child: Icon(
            Icons.cloud_off_rounded,
            color: SanctumColors.ash,
            size: 28,
          ),
        ),
      ),
    );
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
