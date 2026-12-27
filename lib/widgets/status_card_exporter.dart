import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

enum StatusCardTemplate {
  classicSanctum,
  framedDarshan,
  bottomGlass,
  minimalMantra,
}

class StatusCardSpec {
  const StatusCardSpec({
    required this.mantra,
    required this.localeCode,
    required this.artwork,
    this.devoteeName,
    this.includeWatermark = true,
    this.template = StatusCardTemplate.classicSanctum,
    this.greetingLine = 'Har Har Mahadev',
    this.accentColor = SanctumColors.gold,
    this.showTransliteration = true,
    this.showMeaning = true,
    this.customSanskrit,
    this.customMeaning,
  });

  final DailyMantraCard mantra;
  final String localeCode;
  final ImageProvider artwork;
  final String? devoteeName;
  final bool includeWatermark;
  final StatusCardTemplate template;
  final String greetingLine;
  final Color accentColor;
  final bool showTransliteration;
  final bool showMeaning;
  final String? customSanskrit;
  final String? customMeaning;
}

class StatusCardExporter {
  static const width = 1080.0;
  static const height = 1920.0;

  static Widget buildCard(StatusCardSpec spec) {
    return SizedBox(
      width: width,
      height: height,
      child: switch (spec.template) {
        StatusCardTemplate.classicSanctum => _buildClassic(spec),
        StatusCardTemplate.framedDarshan => _buildFramed(spec),
        StatusCardTemplate.bottomGlass => _buildBottomGlass(spec),
        StatusCardTemplate.minimalMantra => _buildMinimal(spec),
      },
    );
  }

  static Widget _buildClassic(StatusCardSpec spec) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: spec.artwork, fit: BoxFit.cover),
        const _GradientBackdrop(topAlpha: 0x66, bottomAlpha: 0xE6),
        Padding(
          padding: const EdgeInsets.fromLTRB(72, 220, 72, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _OmMark(color: spec.accentColor, size: 72),
              const Spacer(),
              _VerseBlock(spec: spec, sanskritSize: 54),
              const Spacer(),
              _FooterBlock(spec: spec),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _buildFramed(StatusCardSpec spec) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: spec.artwork, fit: BoxFit.cover),
        const _GradientBackdrop(topAlpha: 0x7A, bottomAlpha: 0xEB),
        Padding(
          padding: const EdgeInsets.all(56),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: spec.accentColor.withValues(alpha: 0.7), width: 3),
              borderRadius: BorderRadius.circular(32),
            ),
            padding: const EdgeInsets.all(14),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: spec.accentColor.withValues(alpha: 0.35), width: 1.5),
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.fromLTRB(56, 110, 56, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _OmMark(color: spec.accentColor, size: 64),
                  const SizedBox(height: 18),
                  Text(
                    spec.mantra.date,
                    style: TextStyle(
                      color: spec.accentColor.withValues(alpha: 0.85),
                      fontSize: 24,
                      letterSpacing: 2.4,
                    ),
                  ),
                  const Spacer(),
                  _VerseBlock(spec: spec, sanskritSize: 50),
                  const Spacer(),
                  _FooterBlock(spec: spec),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _buildBottomGlass(StatusCardSpec spec) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: spec.artwork, fit: BoxFit.cover),
        const _GradientBackdrop(topAlpha: 0x22, bottomAlpha: 0xF0),
        Padding(
          padding: const EdgeInsets.fromLTRB(64, 140, 64, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _OmMark(color: spec.accentColor, size: 62),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(52, 52, 52, 48),
                decoration: BoxDecoration(
                  color: const Color(0xCC0D0E14),
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: spec.accentColor.withValues(alpha: 0.55),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 28),
                      decoration: BoxDecoration(
                        color: spec.accentColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    _VerseBlock(spec: spec, sanskritSize: 46),
                    const SizedBox(height: 36),
                    _FooterBlock(spec: spec),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _buildMinimal(StatusCardSpec spec) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: spec.artwork, fit: BoxFit.cover),
        const _GradientBackdrop(topAlpha: 0xB8, bottomAlpha: 0xBA),
        Padding(
          padding: const EdgeInsets.fromLTRB(72, 160, 72, 104),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _OmMark(color: spec.accentColor, size: 56),
              const SizedBox(height: 28),
              _VerseBlock(spec: spec, sanskritSize: 48),
              const Spacer(),
              _FooterBlock(spec: spec, showGreetingWithoutName: true),
            ],
          ),
        ),
      ],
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

class _GradientBackdrop extends StatelessWidget {
  const _GradientBackdrop({required this.topAlpha, required this.bottomAlpha});

  final int topAlpha;
  final int bottomAlpha;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromARGB(topAlpha, 5, 5, 8),
            Color.fromARGB(bottomAlpha, 5, 5, 8),
          ],
        ),
      ),
    );
  }
}

class _OmMark extends StatelessWidget {
  const _OmMark({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      'ॐ',
      style: SanctumTheme.display(color: color, size: size),
    );
  }
}

class _VerseBlock extends StatelessWidget {
  const _VerseBlock({required this.spec, required this.sanskritSize});

  final StatusCardSpec spec;
  final double sanskritSize;

  @override
  Widget build(BuildContext context) {
    final topLine = (spec.customSanskrit ?? '').trim().isNotEmpty
        ? spec.customSanskrit!.trim()
        : spec.mantra.sanskrit;
    final meaning = (spec.customMeaning ?? '').trim().isNotEmpty
        ? spec.customMeaning!.trim()
        : spec.mantra.meaning.resolve(spec.localeCode);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          topLine,
          textAlign: TextAlign.center,
          style: SanctumTheme.display(
            color: spec.accentColor,
            size: sanskritSize,
          ).copyWith(height: 1.35),
        ),
        if (spec.showTransliteration) ...[
          const SizedBox(height: 24),
          Text(
            spec.mantra.transliteration,
            textAlign: TextAlign.center,
            style: SanctumTheme.ui(
              color: SanctumColors.ivory,
              size: 32,
              letterSpacing: 0.6,
            ),
          ),
        ],
        if (spec.showMeaning) ...[
          const SizedBox(height: 24),
          Text(
            meaning,
            textAlign: TextAlign.center,
            style: SanctumTheme.ui(
              color: SanctumColors.ash,
              size: 30,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class _FooterBlock extends StatelessWidget {
  const _FooterBlock({
    required this.spec,
    this.showGreetingWithoutName = false,
  });

  final StatusCardSpec spec;
  final bool showGreetingWithoutName;

  @override
  Widget build(BuildContext context) {
    final stamp = (spec.devoteeName ?? '').trim();
    final greeting = spec.greetingLine.trim();
    String? line;
    if (stamp.isNotEmpty) {
      line = greeting.isNotEmpty ? '— $greeting • $stamp' : '— $stamp';
    } else if (showGreetingWithoutName && greeting.isNotEmpty) {
      line = greeting;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (line != null)
          Text(
            line,
            textAlign: TextAlign.center,
            style: SanctumTheme.ui(
              color: spec.accentColor,
              size: 28,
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
    );
  }
}
