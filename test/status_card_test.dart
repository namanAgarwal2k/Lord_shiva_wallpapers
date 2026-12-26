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
                artwork: AssetImage('assets/wallpapers/shiva-001.jpg'),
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
}
