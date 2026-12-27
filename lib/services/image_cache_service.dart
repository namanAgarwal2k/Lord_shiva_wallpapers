import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persistent disk cache for remote wallpaper and cover images.
class ImageCacheService {
  ImageCacheService({
    Dio? dio,
    Future<Directory> Function()? cacheDirectory,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
                responseType: ResponseType.bytes,
              ),
            ),
        _cacheDirectory = cacheDirectory;

  static final ImageCacheService instance = ImageCacheService();

  final Dio _dio;
  final Future<Directory> Function()? _cacheDirectory;
  final Map<String, Uint8List> _memory = {};
  final Map<String, Future<Uint8List>> _inflight = {};

  Uint8List? getCachedSync(String url) => _memory[url];

  Future<Directory> _dir() async {
    final base = await (_cacheDirectory?.call() ?? getApplicationSupportDirectory());
    final dir = Directory(p.join(base.path, 'wallpaper_cache'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _cacheKey(String url) {
    // 64-bit FNV-1a hash + sanitized basename for readable, collision-safe filenames.
    var hash = 0xcbf29ce484222325;
    for (final unit in url.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
    }
    final hex = hash.toRadixString(16).padLeft(16, '0');
    final tail = Uri.tryParse(url)?.pathSegments.lastOrNull ?? 'img';
    final safeTail = tail.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return '${hex}_$safeTail';
  }

  Future<File?> getCachedFile(String url) async {
    try {
      final dir = await _dir();
      final file = File(p.join(dir.path, _cacheKey(url)));
      if (await file.exists() && await file.length() > 0) {
        return file;
      }
    } catch (_) {}
    return null;
  }

  /// Returns cached bytes if available in memory or on disk, otherwise downloads and caches.
  Future<Uint8List> loadNetworkBytes(String url) {
    final mem = _memory[url];
    if (mem != null) return SynchronousFuture<Uint8List>(mem);
    final existing = _inflight[url];
    if (existing != null) return existing;
    final future = _loadInternal(url);
    _inflight[url] = future;
    future.whenComplete(() => _inflight.remove(url));
    return future;
  }

  Future<Uint8List> _loadInternal(String url) async {
    final cached = await getCachedFile(url);
    if (cached != null) {
      final bytes = await cached.readAsBytes();
      _memory[url] = bytes;
      return bytes;
    }
    final response = await _dio.get<List<int>>(url);
    final data = response.data;
    if (response.statusCode == null ||
        response.statusCode! < 200 ||
        response.statusCode! >= 300 ||
        data == null ||
        data.isEmpty) {
      throw StateError('Image download failed (${response.statusCode}).');
    }
    final bytes = Uint8List.fromList(data);
    _memory[url] = bytes;
    try {
      final dir = await _dir();
      final file = File(p.join(dir.path, _cacheKey(url)));
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {}
    return bytes;
  }
}
