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
  final _boundaryKey = GlobalKey();
  final _name = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    final watermark = !app.monetization.watermarkRemoved;
    return Scaffold(
      backgroundColor: SanctumColors.charcoal,
      appBar: AppBar(title: Text(app.t('shareStatus'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: FittedBox(
              child: RepaintBoundary(
                key: _boundaryKey,
                child: StatusCardExporter.buildCard(
                  StatusCardSpec(
                    mantra: widget.mantra,
                    localeCode: app.localeCode,
                    artwork: wallpaperImageProvider(widget.wallpaper.imageUrl),
                    devoteeName: _name.text,
                    includeWatermark: watermark,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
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
          if (watermark)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(app.t('watermarkNote'), style: const TextStyle(color: SanctumColors.ash)),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : () => _export(app, removeWatermark: false),
            style: FilledButton.styleFrom(
              backgroundColor: SanctumColors.gold,
              foregroundColor: SanctumColors.amoled,
            ),
            child: Text(app.t('shareStatus')),
          ),
          if (watermark)
            TextButton(
              onPressed: _busy
                  ? null
                  : () async {
                      final ok = await app.monetization.unlockWatermarkFreeExport();
                      if (!mounted) return;
                      if (ok) {
                        setState(() {});
                      } else {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text(app.t('adUnavailable'))),
                        );
                      }
                    },
              child: Text(app.t('watchToUnlock')),
            ),
        ],
      ),
    );
  }

  Future<void> _export(SanctumController app, {required bool removeWatermark}) async {
    setState(() => _busy = true);
    try {
      if (removeWatermark) {
        await app.monetization.unlockWatermarkFreeExport();
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final bytes = await StatusCardExporter.exportPng(_boundaryKey);
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, 'shiva-status-${widget.mantra.date}.png'));
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: widget.mantra.sanskrit,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
