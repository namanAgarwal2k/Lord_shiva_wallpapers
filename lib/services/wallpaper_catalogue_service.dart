import 'package:dio/dio.dart';
import 'package:shiv_wallpaper/models/wallpaper.dart';

class WallpaperCatalogueService {
  static const String catalogueUrl =
      'https://lord-shiva-wallpapers.pages.dev/wallpapers.json';

  WallpaperCatalogueService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                responseType: ResponseType.json,
              ),
            );

  final Dio _dio;

  Future<WallpaperCatalogue> fetchCatalogue() async {
    final response = await _dio.get<dynamic>(catalogueUrl);
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw Exception('Catalogue request failed with status $statusCode');
    }

    final data = response.data;
    if (data is Map<String, dynamic>) {
      return WallpaperCatalogue.fromJson(data);
    }
    if (data is Map) {
      return WallpaperCatalogue.fromJson(Map<String, dynamic>.from(data));
    }
    throw const FormatException('Catalogue response was not a JSON object');
  }
}
