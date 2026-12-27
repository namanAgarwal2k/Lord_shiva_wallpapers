import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/widgets/status_card_exporter.dart';

void main() {
  testWidgets('Status card renders Sanskrit, meaning, name stamp, and watermark', (tester) async {
    const mantra = DailyMantraCard(
      id: 'mantra-2026-12-27',
      date: '2026-12-27',
      sanskrit: 'ॐ नमः शिवाय',
      transliteration: 'Om Namah Shivaya',
      meaning: LocalizedText(
        en: 'I bow in stillness to the auspicious inner Self.',
        hi: 'मैं मंगलमय परम शिव को नमन करता हूँ।',
      ),
      wallpaperId: 'shiva-001',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FittedBox(
            child: StatusCardExporter.buildCard(
              const StatusCardSpec(
                mantra: mantra,
                localeCode: 'en',
                artwork: AssetImage('assets/covers/adiyogi-minimal.jpg'),
                devoteeName: 'Aarav',
                includeWatermark: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('ॐ नमः शिवाय'), findsOneWidget);
    expect(find.text('Om Namah Shivaya'), findsOneWidget);
    expect(find.textContaining('Aarav'), findsOneWidget);
    expect(find.text('Lord Shiva Wallpapers'), findsOneWidget);
  });

  testWidgets('Status card supports all templates, custom blessing line, and line toggles', (tester) async {
    const mantra = DailyMantraCard(
      id: 'mantra-2026-12-27',
      date: '2026-12-27',
      sanskrit: 'ॐ नमः शिवाय',
      transliteration: 'Om Namah Shivaya',
      meaning: LocalizedText(
        en: 'I bow in stillness to the auspicious inner Self.',
        hi: 'मैं मंगलमय परम शिव को नमन करता हूँ।',
      ),
      wallpaperId: 'shiva-001',
    );

    for (final template in StatusCardTemplate.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FittedBox(
              child: StatusCardExporter.buildCard(
                StatusCardSpec(
                  mantra: mantra,
                  localeCode: 'en',
                  artwork: const AssetImage('assets/covers/adiyogi-minimal.jpg'),
                  template: template,
                  greetingLine: 'Shubh Somwar',
                  devoteeName: 'Meera',
                  showTransliteration: false,
                  showMeaning: false,
                  includeWatermark: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('ॐ नमः शिवाय'), findsOneWidget);
      expect(find.text('Om Namah Shivaya'), findsNothing);
      expect(find.text('I bow in stillness to the auspicious inner Self.'), findsNothing);
      expect(find.text('— Shubh Somwar • Meera'), findsOneWidget);
      expect(find.text('Lord Shiva Wallpapers'), findsNothing);
    }
  });

  testWidgets('Status card renders custom top line and meaning line overrides', (tester) async {
    const mantra = DailyMantraCard(
      id: 'mantra-2026-12-27',
      date: '2026-12-27',
      sanskrit: 'ॐ नमः शिवाय',
      transliteration: 'Om Namah Shivaya',
      meaning: LocalizedText(
        en: 'I bow in stillness to the auspicious inner Self.',
        hi: 'मैं मंगलमय परम शिव को नमन करता हूँ।',
      ),
      wallpaperId: 'shiva-001',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FittedBox(
            child: StatusCardExporter.buildCard(
              const StatusCardSpec(
                mantra: mantra,
                localeCode: 'en',
                artwork: AssetImage('assets/covers/adiyogi-minimal.jpg'),
                customSanskrit: 'हर हर महादेव',
                customMeaning: 'May Lord Shiva bless your Somwar.',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('हर हर महादेव'), findsOneWidget);
    expect(find.text('May Lord Shiva bless your Somwar.'), findsOneWidget);
    expect(find.text('ॐ नमः शिवाय'), findsNothing);
    expect(find.text('I bow in stillness to the auspicious inner Self.'), findsNothing);
  });
}
