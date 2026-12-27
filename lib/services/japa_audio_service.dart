import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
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

class JapaMantraTrack {
  const JapaMantraTrack({
    required this.key,
    required this.asset,
    required this.titleEn,
    required this.titleHi,
    required this.sanskrit,
    required this.transliteration,
    required this.meaningEn,
    required this.meaningHi,
  });

  final String key;
  final String asset;
  final String titleEn;
  final String titleHi;
  final String sanskrit;
  final String transliteration;
  final String meaningEn;
  final String meaningHi;
}

class JapaAudioService extends ChangeNotifier {
  JapaAudioService({
    AudioPlayer? player,
    SharedPreferences? prefs,
    this.enableAudio = true,
  })  : _player = player,
        _prefs = prefs;

  StreamSubscription<void>? _completeSub;
  AudioPlayer? _player;
  SharedPreferences? _prefs;
  final bool enableAudio;

  int _bead = 0;
  int _completedMalasToday = 0;
  int _streakDays = 0;
  String? _lastCompletedDate;
  String _loop = 'om';
  bool _isPlaying = false;
  bool hapticsEnabled = true;

  static const List<JapaMantraTrack> tracks = [
    JapaMantraTrack(
      key: 'om_chant',
      asset: 'audio/om_chant.ogg',
      titleEn: 'Om (ॐ)',
      titleHi: 'ॐ नाद',
      sanskrit: 'ॐ',
      transliteration: 'Om (Aum)',
      meaningEn: 'The primordial cosmic vibration of stillness and unity.',
      meaningHi: 'सृष्टि का मूल नाद और परम शांति का प्रतीक।',
    ),
    JapaMantraTrack(
      key: 'om',
      asset: 'audio/om_namah_shivaya.mp3',
      titleEn: 'Om Namah Shivaya',
      titleHi: 'ॐ नमः शिवाय',
      sanskrit: 'ॐ नमः शिवाय',
      transliteration: 'Om Namah Shivaya',
      meaningEn: 'I bow in stillness to the auspicious inner Self.',
      meaningHi: 'मैं मंगलमय परम शिव को नमन करता हूँ।',
    ),
    JapaMantraTrack(
      key: 'mahamrityunjaya',
      asset: 'audio/om_namah_shivaya.mp3',
      titleEn: 'Mahamrityunjaya',
      titleHi: 'महामृत्युंजय मंत्र',
      sanskrit: 'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्।\nउर्वारुकमिव बन्धनान् मृत्योर्मुक्षीय मामृतात्॥',
      transliteration: 'Om Tryambakam Yajamahe Sugandhim Pushtivardhanam',
      meaningEn: 'We worship the three-eyed Lord who nourishes life and liberates us.',
      meaningHi: 'हम त्रिनेत्र भगवान शिव की आराधना करते हैं जो जीवन को पोषित व मुक्त करते हैं।',
    ),
    JapaMantraTrack(
      key: 'mahadev',
      asset: 'audio/om_namah_shivaya.mp3',
      titleEn: 'Har Har Mahadev',
      titleHi: 'हर हर महादेव',
      sanskrit: 'हर हर महादेव शम्भो काशी विश्वनाथ गंगे',
      transliteration: 'Har Har Mahadev Shambho',
      meaningEn: 'Hail the Great Lord Shiva, remover of sorrow and giver of grace.',
      meaningHi: 'दुःख हरने वाले और कृपा करने वाले महादेव की जय।',
    ),
    JapaMantraTrack(
      key: 'rudram',
      asset: 'audio/rudram_ghanam.mp3',
      titleEn: 'Sri Rudram',
      titleHi: 'श्री रुद्रम्',
      sanskrit: 'ॐ नमो भगवते रुद्राय',
      transliteration: 'Om Namo Bhagavate Rudraya',
      meaningEn: 'Salutations to Lord Rudra, the supreme transformer.',
      meaningHi: 'परम कल्याणकारी भगवान रुद्र को मेरा नमन।',
    ),
    JapaMantraTrack(
      key: 'panchakshar',
      asset: 'audio/shiva_panchakshar.mp3',
      titleEn: 'Panchakshar',
      titleHi: 'पंचाक्षर',
      sanskrit: 'नागेन्द्रहाराय त्रिलोचनाय भस्माङ्गरागाय महेश्वराय।',
      transliteration: 'Nagendraharaya Trilochanaya Bhasmangaragaya',
      meaningEn: 'Bow to Maheshwara, adorned with serpents, three eyes, and sacred ash.',
      meaningHi: 'नागहार, त्रिनेत्र और भस्म से सुशोभित महेश्वर को प्रणाम।',
    ),
    JapaMantraTrack(
      key: 'shadakshar',
      asset: 'audio/shiva_shadakshar.mp3',
      titleEn: 'Shadakshar',
      titleHi: 'षडक्षर',
      sanskrit: 'ॐकारं बिन्दुसंयुक्तं नित्यं ध्यायन्ति योगिनः।',
      transliteration: 'Omkaram Bindusamyuktam Nityam Dhyayanti Yoginah',
      meaningEn: 'Yogis meditate upon Omkara, the fulfiller of wishes and liberation.',
      meaningHi: 'योगीजन नित्य बिन्दु-संयुक्त ओंकार का ध्यान करते हैं।',
    ),
    JapaMantraTrack(
      key: 'rudra',
      asset: 'audio/rudra_ashtakam.mp3',
      titleEn: 'Rudra Ashtakam',
      titleHi: 'रुद्राष्टकम्',
      sanskrit: 'नमामीशमीशान निर्वाणरूपं विभुं व्यापकं ब्रह्मवेदस्वरूपम्।',
      transliteration: 'Namamishami Shana Nirvanarupam',
      meaningEn: 'I bow to Ishana, the form of liberation, all-pervading and eternal.',
      meaningHi: 'मैं मोक्षस्वरूप, सर्वव्यापक ईशान भगवान शिव को नमन करता हूँ।',
    ),
    JapaMantraTrack(
      key: 'tandav',
      asset: 'audio/shiva_tandav.mp3',
      titleEn: 'Shiva Tandav',
      titleHi: 'शिव तांडव',
      sanskrit: 'जटाटवीगलज्जलप्रवाहपावितस्थले',
      transliteration: 'Jatatavigalajjala Pravahapavitasthale',
      meaningEn: 'He whose neck is consecrated by the Ganga flowing from His matted locks.',
      meaningHi: 'जिनकी जटाओं से प्रवाहित गंगा उनका कंठ पावन करती हैं।',
    ),
    JapaMantraTrack(
      key: 'prarthana',
      asset: 'audio/shiva_prarthana.mp3',
      titleEn: 'Karpura Gauram',
      titleHi: 'कर्पूरगौरं',
      sanskrit: 'कर्पूरगौरं करुणावतारं संसारसारं भुजगेन्द्रहारम्।',
      transliteration: 'Karpura Gauram Karunavataram',
      meaningEn: 'Pure as camphor, embodiment of compassion, essence of the cosmos.',
      meaningHi: 'कपूर जैसे गौर, करुणा के अवतार और संसार के सार को नमन।',
    ),
  ];

  static final Map<String, String> loops = {
    for (final t in tracks) t.key: t.asset,
  };

  static JapaMantraTrack trackFor(String key) {
    return tracks.firstWhere(
      (t) => t.key == key,
      orElse: () => tracks.first,
    );
  }

  JapaState get state => JapaState(
        bead: _bead,
        completedMalasToday: _completedMalasToday,
        streakDays: _streakDays,
        lastCompletedDate: _lastCompletedDate,
      );

  bool get isPlaying => _isPlaying;
  String get currentLoop => _loop;
  JapaMantraTrack get currentTrack => trackFor(_loop);

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _bead = _prefs!.getInt('japa_bead') ?? 0;
    _completedMalasToday = _prefs!.getInt('japa_malas_today') ?? 0;
    _streakDays = _prefs!.getInt('japa_streak') ?? 0;
    _lastCompletedDate = _prefs!.getString('japa_last_date');
    _rollDayIfNeeded();
    if (enableAudio) {
      _player ??= AudioPlayer();
      await _player!.setReleaseMode(ReleaseMode.release);
      await _player!.setVolume(1.0);
      _completeSub ??= _player!.onPlayerComplete.listen((_) {
        _onChantComplete();
      });
    }
  }

  Future<void> selectLoop(String key) async {
    _loop = key;
    notifyListeners();
    if (_isPlaying) {
      await playLoop(key);
    }
  }

  Future<void> playLoop(String key) async {
    _loop = key;
    _isPlaying = true;
    notifyListeners();
    if (!enableAudio) return;
    await _playCurrentOnce();
  }

  Future<void> _playCurrentOnce() async {
    if (!enableAudio || !_isPlaying) return;
    final asset = loops[_loop] ?? tracks.first.asset;
    await _player?.stop();
    await _player?.setReleaseMode(ReleaseMode.release);
    await _player?.setVolume(1.0);
    await _player?.play(AssetSource(asset));
  }

  Future<void> _onChantComplete() async {
    if (!_isPlaying) return;
    await tapBead(haptics: hapticsEnabled);
    if (!_isPlaying) return;
    if (_bead >= 108) {
      _isPlaying = false;
      notifyListeners();
      return;
    }
    await _playCurrentOnce();
  }

  Future<void> pause() async {
    if (!_isPlaying) return;
    _isPlaying = false;
    notifyListeners();
    if (!enableAudio) return;
    await _player?.pause();
  }

  Future<void> stop() async {
    _isPlaying = false;
    notifyListeners();
    if (!enableAudio) return;
    await _player?.stop();
  }

  Future<JapaState> tapBead({bool haptics = true}) async {
    _rollDayIfNeeded();
    if (_bead >= 108) {
      _bead = 0;
    }
    _bead += 1;
    if (_bead == 108) {
      await _completeMala();
    }
    notifyListeners();
    if (haptics) {
      try {
        await HapticFeedback.selectionClick();
        if (_bead == 108) {
          await HapticFeedback.heavyImpact();
        }
      } catch (_) {}
    }
    await _persist();
    return state;
  }

  Future<void> reset() async {
    _bead = 0;
    notifyListeners();
    await _persist();
  }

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
    if (_lastCompletedDate != null && _streakDays > 0) {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final yesterdayKey =
          '${yesterday.year.toString().padLeft(4, '0')}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
      if (_lastCompletedDate != today && _lastCompletedDate != yesterdayKey) {
        _streakDays = 0;
        _prefs?.setInt('japa_streak', 0);
      }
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

  @override
  void dispose() {
    _completeSub?.cancel();
    _player?.dispose();
    super.dispose();
  }
}
