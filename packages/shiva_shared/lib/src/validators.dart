import 'models.dart';

class CatalogueValidationResult {
  const CatalogueValidationResult(this.errors);

  final List<String> errors;

  bool get isValid => errors.isEmpty;
}

class CatalogueValidator {
  const CatalogueValidator._();

  static final _hex = RegExp(r'^#[0-9A-Fa-f]{6}$');
  static final _date = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');
  static const allowedTypes = {'static_hd', 'static_4k', 'live_parallax'};

  static CatalogueValidationResult validateJson(Object? json) {
    final errors = <String>[];
    try {
      final catalogue = Catalogue.fromJson(json);
      errors.addAll(validateCatalogue(catalogue).errors);
    } on FormatException catch (error) {
      errors.add(error.message);
    } catch (error) {
      errors.add(error.toString());
    }
    return CatalogueValidationResult(errors);
  }

  static CatalogueValidationResult validateCatalogue(Catalogue catalogue) {
    final errors = <String>[];
    if (catalogue.schemaVersion != 2) {
      errors.add('schemaVersion must be 2');
    }
    if (catalogue.updatedAt.trim().isEmpty) {
      errors.add('updatedAt is required');
    }
    if (catalogue.collections.isEmpty) {
      errors.add('collections must not be empty');
    }
    if (catalogue.wallpapers.isEmpty) {
      errors.add('wallpapers must not be empty');
    }
    if (catalogue.dailyMantras.isEmpty) {
      errors.add('dailyMantras must not be empty');
    }

    final collectionIds = <String>{};
    for (final collection in catalogue.collections) {
      if (!collectionIds.add(collection.id)) {
        errors.add('duplicate collection id ${collection.id}');
      }
      _requireLocalized(errors, 'collection.${collection.id}.title', collection.title);
      _requireLocalized(
        errors,
        'collection.${collection.id}.subtitle',
        collection.subtitle,
      );
    }

    final wallpaperIds = <String>{};
    for (final wallpaper in catalogue.wallpapers) {
      if (!wallpaperIds.add(wallpaper.id)) {
        errors.add('duplicate wallpaper id ${wallpaper.id}');
      }
      _requireLocalized(errors, 'wallpaper.${wallpaper.id}.title', wallpaper.title);
      if (!collectionIds.contains(wallpaper.collectionId)) {
        errors.add(
          'wallpaper ${wallpaper.id} references missing collection ${wallpaper.collectionId}',
        );
      }
      if (!allowedTypes.contains(wallpaperTypeToJson(wallpaper.type))) {
        errors.add('wallpaper ${wallpaper.id} has invalid type');
      }
    }

    for (final mantra in catalogue.dailyMantras) {
      if (!_date.hasMatch(mantra.date)) {
        errors.add('mantra ${mantra.id} has invalid date');
      }
      _requireLocalized(errors, 'mantra.${mantra.id}.meaning', mantra.meaning);
      if (!wallpaperIds.contains(mantra.wallpaperId)) {
        errors.add(
          'mantra ${mantra.id} references missing wallpaper ${mantra.wallpaperId}',
        );
      }
    }

    final festival = catalogue.activeFestival;
    if (festival != null) {
      _requireLocalized(errors, 'festival.badge', festival.badge);
      _requireLocalized(errors, 'festival.title', festival.title);
      if (!_hex.hasMatch(festival.accentHex)) {
        errors.add('festival accentHex must be #RRGGBB');
      }
      if (!collectionIds.contains(festival.featuredCollectionId)) {
        errors.add('festival featuredCollectionId is unknown');
      }
    }

    return CatalogueValidationResult(errors);
  }

  static void _requireLocalized(
    List<String> errors,
    String field,
    LocalizedText text,
  ) {
    if (text.en.trim().isEmpty || text.hi.trim().isEmpty) {
      errors.add('$field must include non-empty en and hi');
    }
  }
}
