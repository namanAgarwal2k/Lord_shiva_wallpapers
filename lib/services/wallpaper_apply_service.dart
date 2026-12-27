import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum WallpaperTarget { home, lock, both }

class WallpaperApplyService {
  static const _channel = MethodChannel('com.sudoStudio.shiv_wallpaper/wallpaper');

  Future<File> materialize(Uint8List bytes, String id) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, '$id.png'));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<void> applyAndroid(File file, WallpaperTarget target) async {
    final location = switch (target) {
      WallpaperTarget.home => 1,
      WallpaperTarget.lock => 2,
      WallpaperTarget.both => 3,
    };
    await _channel.invokeMethod('setWallpaper', {
      'path': file.path,
      'location': location,
    });
  }

  Future<bool> applyLiveAndroid(File file) async {
    final applied = await _channel.invokeMethod<bool>('setLiveWallpaper', {
      'path': file.path,
    });
    return applied ?? false;
  }

  Future<void> saveToPhotos(File file) async {
    await _channel.invokeMethod('saveToPhotos', {'path': file.path});
  }

  bool get isAndroid => Platform.isAndroid;
  bool get isIOS => Platform.isIOS;
}
