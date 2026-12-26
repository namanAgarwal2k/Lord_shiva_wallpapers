import 'dart:convert';
import 'dart:io';

import 'package:shiva_shared/shiva_shared.dart';
import 'package:test/test.dart';

void main() {
  late Map<String, dynamic> starter;

  setUpAll(() {
    final file = File('../../assets/catalogue/catalogue.json');
    // Tests run from packages/shiva_shared.
    starter = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  });

  test('starter catalogue parses and validates', () {
    final catalogue = Catalogue.fromJson(starter);
    final result = CatalogueValidator.validateCatalogue(catalogue);
    expect(result.errors, isEmpty);
    expect(catalogue.schemaVersion, 2);
    expect(catalogue.wallpapers, isNotEmpty);
    expect(catalogue.dailyMantras.first.sanskrit, contains('शिवाय'));
  });

  test('round-trips JSON without losing bilingual fields', () {
    final catalogue = Catalogue.fromJson(starter);
    final encoded = catalogue.toJson();
    final again = Catalogue.fromJson(encoded);
    expect(again.wallpapers.first.title.hi, catalogue.wallpapers.first.title.hi);
    expect(again.dailyMantras.first.meaning.en, catalogue.dailyMantras.first.meaning.en);
  });

  test('rejects incomplete localized maps', () {
    final broken = jsonDecode(jsonEncode(starter)) as Map<String, dynamic>;
    (broken['wallpapers'] as List).first['title'] = {'en': 'Only English'};
    final result = CatalogueValidator.validateJson(broken);
    expect(result.isValid, isFalse);
  });

  test('bilingual helper prefers Hindi and falls back to English', () {
    expect(Bilingual.resolve({'en': 'Sanctum', 'hi': 'मंदिर'}, 'hi'), 'मंदिर');
    expect(Bilingual.resolve({'en': 'Sanctum', 'hi': 'मंदिर'}, 'en'), 'Sanctum');
    expect(SanctumCopy.t('tabGallery', 'hi'), 'गैलरी');
  });

  test('mantraForDate falls back across the bundled week', () {
    final catalogue = Catalogue.fromJson(starter);
    final mantra = catalogue.mantraForDate(DateTime(2026, 12, 27));
    expect(mantra.date, '2026-12-27');
    final later = catalogue.mantraForDate(DateTime(2028, 1, 1));
    expect(later.sanskrit, isNotEmpty);
  });
}
