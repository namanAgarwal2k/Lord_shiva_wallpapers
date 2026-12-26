class Wallpaper {
  final String id;
  final String imageUrl;

  const Wallpaper({
    required this.id,
    required this.imageUrl,
  });

  factory Wallpaper.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final imageUrl = json['imageUrl'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Wallpaper is missing a valid id');
    }
    if (imageUrl is! String || imageUrl.isEmpty) {
      throw const FormatException('Wallpaper is missing a valid imageUrl');
    }
    return Wallpaper(id: id, imageUrl: imageUrl);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'imageUrl': imageUrl,
    };
  }
}

class WallpaperCatalogue {
  final int version;
  final String updatedAt;
  final List<Wallpaper> wallpapers;

  const WallpaperCatalogue({
    required this.version,
    required this.updatedAt,
    required this.wallpapers,
  });

  factory WallpaperCatalogue.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    final updatedAt = json['updatedAt'];
    final rawWallpapers = json['wallpapers'];

    if (version is! int) {
      throw const FormatException('Catalogue is missing a valid version');
    }
    if (updatedAt is! String || updatedAt.isEmpty) {
      throw const FormatException('Catalogue is missing a valid updatedAt');
    }
    if (rawWallpapers is! List) {
      throw const FormatException('Catalogue is missing a wallpapers list');
    }

    final wallpapers = <Wallpaper>[];
    for (final item in rawWallpapers) {
      if (item is Map<String, dynamic>) {
        wallpapers.add(Wallpaper.fromJson(item));
      } else if (item is Map) {
        wallpapers.add(Wallpaper.fromJson(Map<String, dynamic>.from(item)));
      } else {
        throw const FormatException('Catalogue contains an invalid wallpaper');
      }
    }

    return WallpaperCatalogue(
      version: version,
      updatedAt: updatedAt,
      wallpapers: wallpapers,
    );
  }
}
