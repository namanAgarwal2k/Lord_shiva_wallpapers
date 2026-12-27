import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/status_card_exporter.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class StatusCardScreen extends StatefulWidget {
  const StatusCardScreen({
    super.key,
    required this.mantra,
    required this.wallpaper,
  });

  final DailyMantraCard mantra;
  final WallpaperItem wallpaper;

  @override
  State<StatusCardScreen> createState() => _StatusCardScreenState();
}

class _StatusCardScreenState extends State<StatusCardScreen> {
  static const _greetingPresets = <String>[
    'Har Har Mahadev',
    'Om Namah Shivaya',
    'Shubh Somwar',
    'Jai Bholenath',
    'ॐ नमः शिवाय',
  ];

  static const _accentPalette = <Color>[
    SanctumColors.gold,
    SanctumColors.rudra,
    SanctumColors.ivory,
    Color(0xFF7FB3D5),
  ];

  final _boundaryKey = GlobalKey();
  final _name = TextEditingController();
  final _greeting = TextEditingController(text: 'Har Har Mahadev');
  late final TextEditingController _topLine;
  late final TextEditingController _meaningLine;
  late DailyMantraCard _selectedMantra;
  late WallpaperItem _selectedWallpaper;
  bool _meaningInitialized = false;

  StatusCardTemplate _template = StatusCardTemplate.classicSanctum;
  Color _accent = SanctumColors.gold;
  bool _showTransliteration = true;
  bool _showMeaning = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _selectedMantra = widget.mantra;
    _selectedWallpaper = widget.wallpaper;
    _topLine = TextEditingController(text: widget.mantra.sanskrit);
    _meaningLine = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_meaningInitialized) {
      final locale = SanctumScope.of(context).localeCode;
      _meaningLine.text = _selectedMantra.meaning.resolve(locale);
      _meaningInitialized = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _greeting.dispose();
    _topLine.dispose();
    _meaningLine.dispose();
    super.dispose();
  }

  String _templateLabel(SanctumController app, StatusCardTemplate tpl) {
    return switch (tpl) {
      StatusCardTemplate.classicSanctum => app.t('tplClassic'),
      StatusCardTemplate.framedDarshan => app.t('tplFramed'),
      StatusCardTemplate.bottomGlass => app.t('tplBottom'),
      StatusCardTemplate.minimalMantra => app.t('tplMinimal'),
    };
  }

  void _selectMantra(DailyMantraCard mantra, String localeCode) {
    setState(() {
      _selectedMantra = mantra;
      _topLine.text = mantra.sanskrit;
      _meaningLine.text = mantra.meaning.resolve(localeCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    final wallpapers = app.catalogue?.wallpapers ?? [widget.wallpaper];
    final mantras = app.catalogue?.dailyMantras ?? [widget.mantra];

    return Scaffold(
      backgroundColor: SanctumColors.charcoal,
      appBar: AppBar(title: Text(app.t('shareStatus'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: FittedBox(
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: StatusCardExporter.buildCard(
                    StatusCardSpec(
                      mantra: _selectedMantra,
                      localeCode: app.localeCode,
                      artwork: wallpaperImageProvider(_selectedWallpaper.imageUrl),
                      devoteeName: _name.text,
                      includeWatermark: false,
                      template: _template,
                      greetingLine: _greeting.text,
                      accentColor: _accent,
                      showTransliteration: _showTransliteration,
                      showMeaning: _showMeaning,
                      customSanskrit: _topLine.text,
                      customMeaning: _meaningLine.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            app.t('cardTemplate'),
            style: const TextStyle(color: SanctumColors.ash, fontSize: 13),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: StatusCardTemplate.values.map((tpl) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_templateLabel(app, tpl)),
                    selected: _template == tpl,
                    onSelected: (_) => setState(() => _template = tpl),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            app.t('cardBackground'),
            style: const TextStyle(color: SanctumColors.ash, fontSize: 13),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: wallpapers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = wallpapers[index];
                final selected = item.id == _selectedWallpaper.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedWallpaper = item),
                  child: Container(
                    width: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? SanctumColors.gold : SanctumColors.frame,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: WallpaperArtImage(url: item.imageUrl),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (mantras.length > 1) ...[
            Text(
              app.t('cardMantra'),
              style: const TextStyle(color: SanctumColors.ash, fontSize: 13),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: mantras.map((m) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(m.transliteration),
                      selected: _selectedMantra.id == m.id,
                      onSelected: (_) => _selectMantra(m, app.localeCode),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _topLine,
            onChanged: (_) => setState(() {}),
            maxLines: 2,
            style: const TextStyle(color: SanctumColors.ivory),
            decoration: InputDecoration(
              labelText: app.t('cardTopLine'),
              labelStyle: const TextStyle(color: SanctumColors.ash),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: SanctumColors.frame),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: SanctumColors.gold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _meaningLine,
            onChanged: (_) => setState(() {}),
            maxLines: 2,
            style: const TextStyle(color: SanctumColors.ivory),
            decoration: InputDecoration(
              labelText: app.t('cardMeaningLine'),
              labelStyle: const TextStyle(color: SanctumColors.ash),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: SanctumColors.frame),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: SanctumColors.gold),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            app.t('blessingLine'),
            style: const TextStyle(color: SanctumColors.ash, fontSize: 13),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _greetingPresets.map((preset) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(preset),
                    selected: _greeting.text == preset,
                    onSelected: (_) => setState(() => _greeting.text = preset),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _greeting,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: SanctumColors.ivory),
            decoration: InputDecoration(
              labelText: app.t('blessingLine'),
              labelStyle: const TextStyle(color: SanctumColors.ash),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: SanctumColors.frame),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: SanctumColors.gold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: SanctumColors.ivory),
            decoration: InputDecoration(
              labelText: app.t('devoteeName'),
              labelStyle: const TextStyle(color: SanctumColors.ash),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: SanctumColors.gold),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                app.t('accentColor'),
                style: const TextStyle(color: SanctumColors.ash, fontSize: 13),
              ),
              const SizedBox(width: 14),
              ..._accentPalette.map((color) {
                final selected = _accent == color;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _accent = color),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? SanctumColors.ivory : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: Text(app.t('showTransliteration')),
                selected: _showTransliteration,
                onSelected: (v) => setState(() => _showTransliteration = v),
              ),
              FilterChip(
                label: Text(app.t('showMeaning')),
                selected: _showMeaning,
                onSelected: (v) => setState(() => _showMeaning = v),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                const Icon(Icons.play_circle_outline, color: SanctumColors.gold, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    app.t('watchToUnlock'),
                    style: const TextStyle(color: SanctumColors.gold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : () => _export(app),
            style: FilledButton.styleFrom(
              backgroundColor: SanctumColors.gold,
              foregroundColor: SanctumColors.amoled,
            ),
            icon: const Icon(Icons.play_circle_outline),
            label: Text(app.t('shareStatus')),
          ),
        ],
      ),
    );
  }

  Future<void> _export(SanctumController app) async {
    setState(() => _busy = true);
    try {
      final unlocked = await app.monetization.watchRewardedForStatusShare();
      if (!mounted) return;
      if (!unlocked) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text(app.t('adUnavailable'))),
        );
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final bytes = await StatusCardExporter.exportPng(_boundaryKey);
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, 'shiva-status-${_selectedMantra.date}.png'));
      await file.writeAsBytes(bytes, flush: true);
      final shareText = _topLine.text.trim().isNotEmpty
          ? _topLine.text.trim()
          : _selectedMantra.sanskrit;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: shareText,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
