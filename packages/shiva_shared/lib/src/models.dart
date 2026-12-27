import 'l10n.dart';

typedef JsonMap = Map<String, dynamic>;

JsonMap _asMap(Object? value, String field) {
  if (value is JsonMap) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Expected object for $field');
}

String _asString(Object? value, String field) {
  if (value is String && value.trim().isNotEmpty) return value;
  throw FormatException('Expected non-empty string for $field');
}

String? _asNullableString(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Expected string or null');
}

bool _asBool(Object? value, String field) {
  if (value is bool) return value;
  throw FormatException('Expected bool for $field');
}

int _asInt(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Expected int for $field');
}

List<String> _asStringList(Object? value, String field) {
  if (value is! List) throw FormatException('Expected list for $field');
  return value.map((item) => item.toString()).toList(growable: false);
}

class LocalizedText {
  const LocalizedText({required this.en, required this.hi});

  final String en;
  final String hi;

  factory LocalizedText.fromJson(Object? json, {String field = 'localized'}) {
    final map = _asMap(json, field);
    return LocalizedText(
      en: _asString(map['en'], '$field.en'),
      hi: _asString(map['hi'], '$field.hi'),
    );
  }

  JsonMap toJson() => {'en': en, 'hi': hi};

  String resolve(String localeCode) =>
      Bilingual.resolve({'en': en, 'hi': hi}, localeCode);

  Map<String, String> asMap() => {'en': en, 'hi': hi};
}

enum WallpaperType { staticHd, static4k, liveParallax }

WallpaperType wallpaperTypeFromJson(String raw) {
  switch (raw) {
    case 'static_hd':
      return WallpaperType.staticHd;
    case 'static_4k':
      return WallpaperType.static4k;
    case 'live_parallax':
      return WallpaperType.liveParallax;
    default:
      throw FormatException('Unsupported wallpaper type: $raw');
  }
}

String wallpaperTypeToJson(WallpaperType type) {
  switch (type) {
    case WallpaperType.staticHd:
      return 'static_hd';
    case WallpaperType.static4k:
      return 'static_4k';
    case WallpaperType.liveParallax:
      return 'live_parallax';
  }
}

class FestivalBanner {
  const FestivalBanner({
    required this.id,
    required this.badge,
    required this.title,
    required this.accentHex,
    required this.featuredCollectionId,
    required this.startsAt,
    required this.endsAt,
  });

  final String id;
  final LocalizedText badge;
  final LocalizedText title;
  final String accentHex;
  final String featuredCollectionId;
  final String startsAt;
  final String endsAt;

  factory FestivalBanner.fromJson(Object? json) {
    final map = _asMap(json, 'activeFestival');
    return FestivalBanner(
      id: _asString(map['id'], 'activeFestival.id'),
      badge: LocalizedText.fromJson(map['badge'], field: 'activeFestival.badge'),
      title: LocalizedText.fromJson(map['title'], field: 'activeFestival.title'),
      accentHex: _asString(map['accentHex'], 'activeFestival.accentHex'),
      featuredCollectionId: _asString(
        map['featuredCollectionId'],
        'activeFestival.featuredCollectionId',
      ),
      startsAt: _asString(map['startsAt'], 'activeFestival.startsAt'),
      endsAt: _asString(map['endsAt'], 'activeFestival.endsAt'),
    );
  }

  JsonMap toJson() => {
        'id': id,
        'badge': badge.toJson(),
        'title': title.toJson(),
        'accentHex': accentHex,
        'featuredCollectionId': featuredCollectionId,
        'startsAt': startsAt,
        'endsAt': endsAt,
      };

  FestivalBanner copyWith({
    String? id,
    LocalizedText? badge,
    LocalizedText? title,
    String? accentHex,
    String? featuredCollectionId,
    String? startsAt,
    String? endsAt,
  }) {
    return FestivalBanner(
      id: id ?? this.id,
      badge: badge ?? this.badge,
      title: title ?? this.title,
      accentHex: accentHex ?? this.accentHex,
      featuredCollectionId: featuredCollectionId ?? this.featuredCollectionId,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
    );
  }
}

class CollectionItem {
  const CollectionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.coverUrl,
    required this.order,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText subtitle;
  final String coverUrl;
  final int order;

  factory CollectionItem.fromJson(Object? json) {
    final map = _asMap(json, 'collection');
    return CollectionItem(
      id: _asString(map['id'], 'collection.id'),
      title: LocalizedText.fromJson(map['title'], field: 'collection.title'),
      subtitle:
          LocalizedText.fromJson(map['subtitle'], field: 'collection.subtitle'),
      coverUrl: _asString(map['coverUrl'], 'collection.coverUrl'),
      order: _asInt(map['order'], 'collection.order'),
    );
  }

  JsonMap toJson() => {
        'id': id,
        'title': title.toJson(),
        'subtitle': subtitle.toJson(),
        'coverUrl': coverUrl,
        'order': order,
      };
}

class WallpaperItem {
  const WallpaperItem({
    required this.id,
    required this.title,
    required this.collectionId,
    required this.imageUrl,
    required this.ultraHdUrl,
    required this.liveMotionUrl,
    required this.type,
    required this.depthReady,
    required this.amoledPureBlack,
    required this.isPremium,
    required this.tags,
    required this.createdAt,
  });

  final String id;
  final LocalizedText title;
  final String collectionId;
  final String imageUrl;
  final String? ultraHdUrl;
  final String? liveMotionUrl;
  final WallpaperType type;
  final bool depthReady;
  final bool amoledPureBlack;
  final bool isPremium;
  final List<String> tags;
  final String createdAt;

  bool get isLive => type == WallpaperType.liveParallax;
  bool get isFourK => type == WallpaperType.static4k || type == WallpaperType.liveParallax;

  factory WallpaperItem.fromJson(Object? json) {
    final map = _asMap(json, 'wallpaper');
    return WallpaperItem(
      id: _asString(map['id'], 'wallpaper.id'),
      title: LocalizedText.fromJson(map['title'], field: 'wallpaper.title'),
      collectionId: _asString(map['collectionId'], 'wallpaper.collectionId'),
      imageUrl: _asString(map['imageUrl'], 'wallpaper.imageUrl'),
      ultraHdUrl: _asNullableString(map['ultraHdUrl']),
      liveMotionUrl: _asNullableString(map['liveMotionUrl']),
      type: wallpaperTypeFromJson(_asString(map['type'], 'wallpaper.type')),
      depthReady: _asBool(map['depthReady'], 'wallpaper.depthReady'),
      amoledPureBlack: _asBool(map['amoledPureBlack'], 'wallpaper.amoledPureBlack'),
      isPremium: _asBool(map['isPremium'], 'wallpaper.isPremium'),
      tags: _asStringList(map['tags'], 'wallpaper.tags'),
      createdAt: _asString(map['createdAt'], 'wallpaper.createdAt'),
    );
  }

  JsonMap toJson() => {
        'id': id,
        'title': title.toJson(),
        'collectionId': collectionId,
        'imageUrl': imageUrl,
        'ultraHdUrl': ultraHdUrl,
        'liveMotionUrl': liveMotionUrl,
        'type': wallpaperTypeToJson(type),
        'depthReady': depthReady,
        'amoledPureBlack': amoledPureBlack,
        'isPremium': isPremium,
        'tags': tags,
        'createdAt': createdAt,
      };
}

class DailyMantraCard {
  const DailyMantraCard({
    required this.id,
    required this.date,
    required this.sanskrit,
    required this.transliteration,
    required this.meaning,
    required this.wallpaperId,
  });

  final String id;
  final String date;
  final String sanskrit;
  final String transliteration;
  final LocalizedText meaning;
  final String wallpaperId;

  factory DailyMantraCard.fromJson(Object? json) {
    final map = _asMap(json, 'dailyMantra');
    return DailyMantraCard(
      id: _asString(map['id'], 'dailyMantra.id'),
      date: _asString(map['date'], 'dailyMantra.date'),
      sanskrit: _asString(map['sanskrit'], 'dailyMantra.sanskrit'),
      transliteration:
          _asString(map['transliteration'], 'dailyMantra.transliteration'),
      meaning: LocalizedText.fromJson(map['meaning'], field: 'dailyMantra.meaning'),
      wallpaperId: _asString(map['wallpaperId'], 'dailyMantra.wallpaperId'),
    );
  }

  JsonMap toJson() => {
        'id': id,
        'date': date,
        'sanskrit': sanskrit,
        'transliteration': transliteration,
        'meaning': meaning.toJson(),
        'wallpaperId': wallpaperId,
      };
}

class Catalogue {
  const Catalogue({
    required this.schemaVersion,
    required this.updatedAt,
    required this.activeFestival,
    required this.collections,
    required this.wallpapers,
    required this.dailyMantras,
  });

  final int schemaVersion;
  final String updatedAt;
  final FestivalBanner? activeFestival;
  final List<CollectionItem> collections;
  final List<WallpaperItem> wallpapers;
  final List<DailyMantraCard> dailyMantras;

  factory Catalogue.fromJson(Object? json) {
    final map = _asMap(json, 'catalogue');
    final collections = (map['collections'] as List? ?? const [])
        .map(CollectionItem.fromJson)
        .toList(growable: false);
    final wallpapers = (map['wallpapers'] as List? ?? const [])
        .map(WallpaperItem.fromJson)
        .toList(growable: false);
    final mantras = (map['dailyMantras'] as List? ?? const [])
        .map(DailyMantraCard.fromJson)
        .toList(growable: false);
    return Catalogue(
      schemaVersion: _asInt(map['schemaVersion'], 'schemaVersion'),
      updatedAt: _asString(map['updatedAt'], 'updatedAt'),
      activeFestival: map['activeFestival'] == null
          ? null
          : FestivalBanner.fromJson(map['activeFestival']),
      collections: collections,
      wallpapers: wallpapers,
      dailyMantras: mantras,
    );
  }

  JsonMap toJson() => {
        'schemaVersion': schemaVersion,
        'updatedAt': updatedAt,
        if (activeFestival != null) 'activeFestival': activeFestival!.toJson(),
        'collections': collections.map((item) => item.toJson()).toList(),
        'wallpapers': wallpapers.map((item) => item.toJson()).toList(),
        'dailyMantras': dailyMantras.map((item) => item.toJson()).toList(),
      };

  WallpaperItem? wallpaperById(String id) {
    for (final item in wallpapers) {
      if (item.id == id) return item;
    }
    return null;
  }

  DailyMantraCard mantraForDate(DateTime date) {
    final key =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    for (final mantra in dailyMantras) {
      if (mantra.date == key) return mantra;
    }
    if (dailyMantras.isEmpty) {
      throw StateError('Catalogue has no daily mantras');
    }
    return dailyMantras[date.difference(DateTime(date.year)).inDays %
        dailyMantras.length];
  }

  List<WallpaperItem> wallpapersIn(String collectionId) => wallpapers
      .where((item) => item.collectionId == collectionId)
      .toList(growable: false);

  Catalogue copyWith({
    int? schemaVersion,
    String? updatedAt,
    FestivalBanner? activeFestival,
    List<CollectionItem>? collections,
    List<WallpaperItem>? wallpapers,
    List<DailyMantraCard>? dailyMantras,
  }) {
    return Catalogue(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      updatedAt: updatedAt ?? this.updatedAt,
      activeFestival: activeFestival ?? this.activeFestival,
      collections: collections ?? this.collections,
      wallpapers: wallpapers ?? this.wallpapers,
      dailyMantras: dailyMantras ?? this.dailyMantras,
    );
  }
}

class DraftItem {
  const DraftItem({
    required this.id,
    required this.kind,
    required this.status,
    required this.createdAt,
    required this.source,
    this.wallpaper,
    this.mantra,
    this.previewUrl,
    this.notes,
  });

  final String id;
  final String kind;
  final String status;
  final String createdAt;
  final String source;
  final WallpaperItem? wallpaper;
  final DailyMantraCard? mantra;
  final String? previewUrl;
  final String? notes;

  factory DraftItem.fromJson(Object? json) {
    final map = _asMap(json, 'draft');
    return DraftItem(
      id: _asString(map['id'], 'draft.id'),
      kind: _asString(map['kind'], 'draft.kind'),
      status: _asString(map['status'], 'draft.status'),
      createdAt: _asString(map['createdAt'], 'draft.createdAt'),
      source: (map['source'] as String?) ?? 'manual',
      wallpaper: map['wallpaper'] == null
          ? null
          : WallpaperItem.fromJson(map['wallpaper']),
      mantra:
          map['mantra'] == null ? null : DailyMantraCard.fromJson(map['mantra']),
      previewUrl: map['previewUrl'] as String?,
      notes: map['notes'] as String?,
    );
  }

  JsonMap toJson() => {
        'id': id,
        'kind': kind,
        'status': status,
        'createdAt': createdAt,
        'source': source,
        if (wallpaper != null) 'wallpaper': wallpaper!.toJson(),
        if (mantra != null) 'mantra': mantra!.toJson(),
        if (previewUrl != null) 'previewUrl': previewUrl,
        if (notes != null) 'notes': notes,
      };
}
