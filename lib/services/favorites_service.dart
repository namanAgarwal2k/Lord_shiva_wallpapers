import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  FavoritesService({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;
  final Set<String> _ids = {};

  Set<String> get ids => Set.unmodifiable(_ids);

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _ids
      ..clear()
      ..addAll(_prefs!.getStringList('saved_darshan_ids') ?? const []);
  }

  bool contains(String id) => _ids.contains(id);

  Future<void> toggle(String id) async {
    if (!_ids.add(id)) {
      _ids.remove(id);
    }
    await _prefs?.setStringList('saved_darshan_ids', _ids.toList());
  }
}
