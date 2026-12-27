import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shiva_shared/shiva_shared.dart';

class CatalogueLoadResult {
  const CatalogueLoadResult({
    required this.catalogue,
    required this.source,
  });

  final Catalogue catalogue;
  final String source;
}

class CatalogueService {
  CatalogueService({
    Dio? dio,
    this.remoteUrl = 'https://lord-shiva-wallpapers.pages.dev/catalogue.json',
    this.assetPath = 'assets/catalogue/catalogue.json',
    Future<Directory> Function()? cacheDirectory,
    Future<String> Function(String asset)? assetLoader,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                responseType: ResponseType.json,
              ),
            ),
        _cacheDirectory = cacheDirectory,
        _assetLoader = assetLoader;

  final Dio _dio;
  final String remoteUrl;
  final String assetPath;
  final Future<Directory> Function()? _cacheDirectory;
  final Future<String> Function(String asset)? _assetLoader;

  Catalogue? _memory;
  String? _etag;

  Catalogue? get cached => _memory;

  Future<CatalogueLoadResult> load({bool refreshRemote = true}) async {
    final bundled = await _loadBundled();
    final disk = await _loadDisk();
    _memory = disk ?? bundled;

    if (!refreshRemote) {
      return CatalogueLoadResult(
        catalogue: _memory!,
        source: disk != null ? 'disk' : 'bundled',
      );
    }

    try {
      final remote = await _fetchRemote();
      if (remote != null) {
        _memory = remote;
        await _writeDisk(remote);
        return CatalogueLoadResult(catalogue: remote, source: 'remote');
      }
    } catch (_) {
      // Offline-first: keep bundled/disk catalogue.
    }

    return CatalogueLoadResult(
      catalogue: _memory!,
      source: disk != null ? 'disk' : 'bundled',
    );
  }

  Future<Catalogue> _loadBundled() async {
    final loader = _assetLoader;
    final raw = loader != null
        ? await loader(assetPath)
        : await rootBundle.loadString(assetPath);
    return _parse(raw);
  }

  Future<Catalogue?> _loadDisk() async {
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return null;
      return _parse(await file.readAsString());
    } catch (_) {
      return null;
    }
  }

  Future<Catalogue?> _fetchRemote() async {
    final response = await _dio.get<dynamic>(
      remoteUrl,
      options: Options(
        headers: {
          if (_etag != null) 'If-None-Match': _etag,
        },
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    if (response.statusCode == 304 && _memory != null) {
      return _memory;
    }
    if (response.statusCode != 200) return null;
    _etag = response.headers.value('etag');
    final data = response.data;
    if (data is String) return _parse(data);
    if (data is Map) {
      return _parse(jsonEncode(data));
    }
    return null;
  }

  Catalogue _parse(String raw) {
    final decoded = jsonDecode(raw);
    final result = CatalogueValidator.validateJson(decoded);
    if (!result.isValid) {
      throw FormatException(result.errors.join('; '));
    }
    return Catalogue.fromJson(decoded);
  }

  Future<void> _writeDisk(Catalogue catalogue) async {
    final file = await _cacheFile();
    await file.writeAsString(jsonEncode(catalogue.toJson()));
  }

  Future<File> _cacheFile() async {
    final cacheDirectory = _cacheDirectory;
    final dir = cacheDirectory != null
        ? await cacheDirectory()
        : await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'catalogue_cache.json'));
  }
}

class WallpaperArt {
  static bool isAsset(String url) => url.startsWith('asset://');

  static String assetPath(String url) =>
      url.startsWith('asset://') ? url.substring('asset://'.length) : url;

  static final RegExp _cloudBundled = RegExp(
    r'^https?://[^/]+/images/v2/(wallpapers|covers)/([A-Za-z0-9._-]+\.jpg)$',
  );

  /// Bundled asset that mirrors a cloud image under `/images/v2/`, or null for
  /// cloud-only images (for example admin uploads under `/media/`).
  static String? bundledFallback(String url) {
    final match = _cloudBundled.firstMatch(url);
    if (match == null) return null;
    return 'assets/${match.group(1)}/${match.group(2)}';
  }
}
