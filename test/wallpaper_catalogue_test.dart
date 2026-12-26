import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiv_wallpaper/models/wallpaper.dart';
import 'package:shiv_wallpaper/services/wallpaper_catalogue_service.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const sampleJson = <String, dynamic>{
    'version': 1,
    'updatedAt': '2026-12-26T17:42:04Z',
    'wallpapers': [
      {
        'id': 'shiva-001',
        'imageUrl':
            'https://lord-shiva-wallpapers.pages.dev/images/shiva-001.jpg',
      },
      {
        'id': 'shiva-002',
        'imageUrl':
            'https://lord-shiva-wallpapers.pages.dev/images/shiva-002.jpg',
      },
    ],
  };

  test('parses the live catalogue JSON shape', () {
    final catalogue = WallpaperCatalogue.fromJson(sampleJson);

    expect(catalogue.version, 1);
    expect(catalogue.updatedAt, '2026-12-26T17:42:04Z');
    expect(catalogue.wallpapers, hasLength(2));
    expect(catalogue.wallpapers.first.id, 'shiva-001');
    expect(
      catalogue.wallpapers.first.imageUrl,
      'https://lord-shiva-wallpapers.pages.dev/images/shiva-001.jpg',
    );
  });

  test('rejects a wallpaper without an imageUrl', () {
    expect(
      () => Wallpaper.fromJson(<String, dynamic>{'id': 'shiva-001'}),
      throwsFormatException,
    );
  });

  test('fetches and parses the catalogue with Dio', () async {
    final dio = Dio();
    dio.httpClientAdapter = _StubAdapter((options) async {
      expect(options.uri.toString(), WallpaperCatalogueService.catalogueUrl);
      return ResponseBody.fromString(
        jsonEncode(sampleJson),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    });

    final service = WallpaperCatalogueService(dio: dio);
    final catalogue = await service.fetchCatalogue();

    expect(catalogue.wallpapers.map((wallpaper) => wallpaper.id),
        <String>['shiva-001', 'shiva-002']);
  });
}
