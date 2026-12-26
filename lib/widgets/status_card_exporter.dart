import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

class StatusCardSpec {
  const StatusCardSpec({
    required this.mantra,
    required this.localeCode,
    required this.artwork,
    this.devoteeName,
    this.includeWatermark = true,
  });

  final DailyMantraCard mantra;
  final String localeCode;
  final ImageProvider artwork;
  final String? devoteeName;
  final bool includeWatermark;
}

class StatusCardExporter {
  static const width = 1080.0;
  static const height = 1920.0;

  static Widget buildCard(StatusCardSpec spec) {
    final meaning = spec.mantra.meaning.resolve(spec.localeCode);
    final stamp = (spec.devoteeName ?? '').trim();
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: spec.artwork, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66050508), Color(0xE6050508)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(72, 220, 72, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'ॐ',
                  style: TextStyle(
                    color: SanctumColors.gold,
                    fontSize: 72,
                    fontFamily: 'Georgia',
                  ),
                ),
                const Spacer(),
                Text(
                  spec.mantra.sanskrit,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SanctumColors.gold,
                    fontSize: 54,
                    height: 1.35,
                    fontFamily: 'Georgia',
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  spec.mantra.transliteration,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SanctumColors.ivory,
                    fontSize: 32,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  meaning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SanctumColors.ash,
                    fontSize: 30,
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                if (stamp.isNotEmpty)
                  Text(
                    '— Har Har Mahadev • $stamp',
                    style: const TextStyle(
                      color: SanctumColors.gold,
                      fontSize: 28,
                    ),
                  ),
                if (spec.includeWatermark)
                  const Padding(
                    padding: EdgeInsets.only(top: 18),
                    child: Text(
                      'Lord Shiva Wallpapers',
                      style: TextStyle(
                        color: Color(0x88A8AAB8),
                        fontSize: 22,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Future<Uint8List> exportPng(GlobalKey boundaryKey) async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }
}
