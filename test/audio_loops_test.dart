import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/services/image_cache_service.dart';

void main() {
  test('bundled cover thumbnails exist and cloud cover fallback resolves', () {
    const covers = [
      'assets/covers/adiyogi-minimal.jpg',
      'assets/covers/amoled-pure-black.jpg',
      'assets/covers/jyotirlinga-twelve.jpg',
      'assets/covers/kailash-cosmic.jpg',
      'assets/covers/live-darshan.jpg',
      'assets/covers/trishul-damaru.jpg',
    ];
    for (final path in covers) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: '$path should exist');
      expect(file.lengthSync(), greaterThan(1024));
    }
    expect(
      WallpaperArt.bundledFallback(
        'https://lord-shiva-wallpapers.pages.dev/images/v2/covers/adiyogi-minimal.jpg',
      ),
      'assets/covers/adiyogi-minimal.jpg',
    );
    expect(
      WallpaperArt.bundledFallback(
        'https://lord-shiva-wallpapers.pages.dev/images/v2/wallpapers/shiva-001.jpg',
      ),
      isNull,
    );
  });

  test('ImageCacheService returns null for uncached URL', () async {
    final temp = Directory.systemTemp.createTempSync('img-cache-test');
    final cache = ImageCacheService(cacheDirectory: () async => temp);
    final file = await cache.getCachedFile('https://example.com/nonexistent.jpg');
    expect(file, isNull);
  });
}
