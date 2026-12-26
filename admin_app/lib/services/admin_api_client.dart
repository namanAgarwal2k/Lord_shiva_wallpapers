import 'package:dio/dio.dart';
import 'package:shiva_shared/shiva_shared.dart';

class AdminApiClient {
  AdminApiClient({
    required this.baseUrl,
    required this.token,
    Dio? dio,
  }) : _dio = dio ?? Dio();

  final String baseUrl;
  final String token;
  final Dio _dio;

  Options get _auth => Options(headers: {'Authorization': 'Bearer $token'});

  String _url(String path) => '${baseUrl.replaceAll(RegExp(r'/$'), '')}$path';

  Future<Catalogue> fetchCatalogue() async {
    final response = await _dio.get<dynamic>(_url('/catalogue.json'));
    return Catalogue.fromJson(response.data);
  }

  Future<List<DraftItem>> fetchDrafts() async {
    final response = await _dio.get<dynamic>(_url('/api/admin/drafts'), options: _auth);
    final data = response.data as Map;
    final drafts = (data['drafts'] as List? ?? const []);
    return drafts.map(DraftItem.fromJson).toList();
  }

  Future<DraftItem> generateDrop(String mood) async {
    final response = await _dio.post<dynamic>(
      _url('/api/admin/ai/generate'),
      data: {'mood': mood},
      options: _auth,
    );
    return DraftItem.fromJson((response.data as Map)['draft']);
  }

  Future<void> approve(String id) async {
    await _dio.post<dynamic>(_url('/api/admin/drafts/$id/approve'), options: _auth);
  }

  Future<void> reject(String id) async {
    await _dio.post<dynamic>(_url('/api/admin/drafts/$id/reject'), options: _auth);
  }

  Future<void> uploadWallpaper(Map<String, dynamic> payload) async {
    await _dio.post<dynamic>(_url('/api/admin/upload'), data: payload, options: _auth);
  }

  Future<void> updateFestival(FestivalBanner festival) async {
    await _dio.put<dynamic>(
      _url('/api/admin/festival'),
      data: festival.toJson(),
      options: _auth,
    );
  }
}
