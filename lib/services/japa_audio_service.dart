import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JapaState {
  const JapaState({
    required this.bead,
    required this.completedMalasToday,
    required this.streakDays,
    required this.lastCompletedDate,
  });

  final int bead;
  final int completedMalasToday;
  final int streakDays;
  final String? lastCompletedDate;

  bool get isComplete => bead >= 108;
}

class JapaAudioService {
  JapaAudioService({
    AudioPlayer? player,
    SharedPreferences? prefs,
    this.enableAudio = true,
  })  : _player = player,
        _prefs = prefs;

  AudioPlayer? _player;
  SharedPreferences? _prefs;
  final bool enableAudio;

  int _bead = 0;
  int _completedMalasToday = 0;
  int _streakDays = 0;
  String? _lastCompletedDate;
  String _loop = 'om';
  bool hapticsEnabled = true;

  static const loops = {
    'om': 'audio/om_namah_shivaya.wav',
    'mahamrityunjaya': 'audio/mahamrityunjaya.wav',
    'tanpura': 'audio/himalayan_tanpura.wav',
    'bell': 'audio/temple_bell.wav',
  };

  JapaState get state => JapaState(
        bead: _bead,
        completedMalasToday: _completedMalasToday,
        streakDays: _streakDays,
        lastCompletedDate: _lastCompletedDate,
      );

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _bead = _prefs!.getInt('japa_bead') ?? 0;
    _completedMalasToday = _prefs!.getInt('japa_malas_today') ?? 0;
    _streakDays = _prefs!.getInt('japa_streak') ?? 0;
    _lastCompletedDate = _prefs!.getString('japa_last_date');
    _rollDayIfNeeded();
    if (enableAudio) {
      _player ??= AudioPlayer();
      await _player!.setReleaseMode(ReleaseMode.loop);
    }
  }

  Future<void> playLoop(String key) async {
    _loop = key;
    if (!enableAudio) return;
    final asset = loops[key] ?? loops['om']!;
    await _player?.stop();
    await _player?.play(AssetSource(asset));
  }

  Future<void> stop() async {
    await _player?.stop();
  }

  Future<JapaState> tapBead({bool haptics = true}) async {
    _rollDayIfNeeded();
    if (_bead >= 108) {
      _bead = 0;
    }
    _bead += 1;
    if (haptics) {
      await HapticFeedback.selectionClick();
    }
    if (_bead == 108) {
      if (haptics) {
        await HapticFeedback.heavyImpact();
      }
      await _completeMala();
    }
    await _persist();
    return state;
  }

  Future<void> reset() async {
    _bead = 0;
    await _persist();
  }

  String get currentLoop => _loop;

  Future<void> _completeMala() async {
    final today = _todayKey();
    _completedMalasToday += 1;
    if (_lastCompletedDate != today) {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final yesterdayKey =
          '${yesterday.year.toString().padLeft(4, '0')}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
      _streakDays = _lastCompletedDate == yesterdayKey ? _streakDays + 1 : 1;
      _lastCompletedDate = today;
    }
  }

  void _rollDayIfNeeded() {
    final today = _todayKey();
    final stored = _prefs?.getString('japa_day');
    if (stored != today) {
      _completedMalasToday = 0;
      _prefs?.setString('japa_day', today);
    }
  }

  Future<void> _persist() async {
    await _prefs?.setInt('japa_bead', _bead);
    await _prefs?.setInt('japa_malas_today', _completedMalasToday);
    await _prefs?.setInt('japa_streak', _streakDays);
    if (_lastCompletedDate != null) {
      await _prefs?.setString('japa_last_date', _lastCompletedDate!);
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
