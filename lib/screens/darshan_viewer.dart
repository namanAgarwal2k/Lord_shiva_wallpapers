import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/services/catalogue_service.dart';
import 'package:shiv_wallpaper/services/wallpaper_apply_service.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/live_darshan.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class DarshanViewer extends StatefulWidget {
  const DarshanViewer({super.key, required this.wallpaper, this.heroTag});

  final WallpaperItem wallpaper;
  final String? heroTag;

  @override
  State<DarshanViewer> createState() => _DarshanViewerState();
}

class _DarshanViewerState extends State<DarshanViewer> {
  bool _clockPreview = true;
  bool _clockReady = false;
  bool _adShownInSession = false;
  Offset _parallax = Offset.zero;
  StreamSubscription<AccelerometerEvent>? _sensor;

  @override
  void initState() {
    super.initState();
    if (widget.wallpaper.isLive) {
      _sensor = accelerometerEventStream().listen((event) {
        if (!mounted) return;
        setState(() {
          _parallax = Offset(
            (event.x / 18).clamp(-1.0, 1.0),
            (event.y / 18).clamp(-1.0, 1.0),
          );
        });
      });
    }
  }

  @override
  void dispose() {
    _sensor?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    if (!_clockReady) {
      _clockPreview = app.clockPreviewDefault;
      _clockReady = true;
    }
    final title = widget.wallpaper.title.resolve(app.localeCode);
    final saved = app.favorites.contains(widget.wallpaper.id);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_adShownInSession) {
          app.monetization.recordWallpaperViewAndMaybeShowInterstitial();
        }
      },
      child: Scaffold(
      backgroundColor: SanctumColors.amoled,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: widget.heroTag ?? 'darshan-${widget.wallpaper.id}',
            child: widget.wallpaper.isLive
                ? LiveDarshan(url: widget.wallpaper.imageUrl, parallax: _parallax)
                : WallpaperArtImage(url: widget.wallpaper.imageUrl),
          ),
          if (_clockPreview) const _LockClockOverlay(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: SanctumColors.ivory),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: SanctumColors.ivory,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: app.t('lockPreview'),
                        onPressed: () => setState(() => _clockPreview = !_clockPreview),
                        icon: Icon(
                          _clockPreview ? Icons.schedule : Icons.schedule_outlined,
                          color: SanctumColors.gold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => app.toggleFavorite(widget.wallpaper.id),
                        icon: Icon(
                          saved ? Icons.bookmark : Icons.bookmark_border,
                          color: SanctumColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      if (widget.wallpaper.depthReady)
                        _chip('Depth-Ready'),
                      if (widget.wallpaper.isFourK) _chip('4K'),
                      if (widget.wallpaper.isLive) _chip('Live'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _actions(context, app),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: SanctumColors.charcoal.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SanctumColors.gold.withOpacity(0.4)),
      ),
      child: Text(label, style: const TextStyle(color: SanctumColors.gold, fontSize: 12)),
    );
  }

  Widget _actions(BuildContext context, SanctumController app) {
    final locked = widget.wallpaper.isPremium &&
        !app.monetization.isWallpaperUnlocked(widget.wallpaper.id, isPremium: true);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SanctumColors.charcoal.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          if (locked)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_circle_outline, color: SanctumColors.gold, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    app.t('watchToUnlock'),
                    style: const TextStyle(color: SanctumColors.gold, fontSize: 13),
                  ),
                ],
              ),
            ),
          if (Platform.isAndroid)
            Row(
              children: [
                Expanded(child: _action(app.t('home'), () => _apply(app, WallpaperTarget.home))),
                const SizedBox(width: 8),
                Expanded(child: _action(app.t('lock'), () => _apply(app, WallpaperTarget.lock))),
                const SizedBox(width: 8),
                Expanded(child: _action(app.t('both'), () => _apply(app, WallpaperTarget.both))),
              ],
            ),
          if (Platform.isAndroid && widget.wallpaper.isLive)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _action(app.t('setLiveWallpaper'), () => _applyLive(app)),
            ),
          if (!Platform.isAndroid)
            _action(app.t('savePhotos'), () => _saveIos(app)),
          if (Platform.isIOS)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                app.t('iosGuide'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: SanctumColors.ash, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _action(String label, VoidCallback onTap) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: SanctumColors.gold,
        foregroundColor: SanctumColors.amoled,
      ),
      child: Text(label),
    );
  }

  Future<Uint8List> _bytes() async {
    final url = widget.wallpaper.ultraHdUrl ?? widget.wallpaper.imageUrl;
    if (WallpaperArt.isAsset(url)) {
      final data = await rootBundle.load(WallpaperArt.assetPath(url));
      return data.buffer.asUint8List();
    }
    if (url.startsWith('data:image')) {
      final comma = url.indexOf(',');
      if (comma < 0) {
        throw StateError('Wallpaper data URL is malformed.');
      }
      return Uint8List.fromList(base64Decode(url.substring(comma + 1)));
    }
    final client = HttpClient();
    try {
      return await _download(client, url);
    } catch (_) {
      // Offline: fall back to the bundled copy of this cloud image when present.
      final fallback = WallpaperArt.bundledFallback(url);
      if (fallback == null) rethrow;
      final data = await rootBundle.load(fallback);
      return data.buffer.asUint8List();
    } finally {
      client.close(force: true);
    }
  }

  Future<Uint8List> _download(HttpClient client, String url) async {
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Wallpaper download failed (${response.statusCode}).');
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  Future<({bool allowed, bool watchedRewarded})> _gateWallpaperAction(
    SanctumController app,
  ) async {
    if (widget.wallpaper.isPremium &&
        !app.monetization.isWallpaperUnlocked(widget.wallpaper.id, isPremium: true)) {
      final ok = await app.monetization.unlockPremiumWallpaper(widget.wallpaper.id);
      if (!ok) {
        _adFailed(app);
        return (allowed: false, watchedRewarded: false);
      }
      if (mounted) setState(() {});
      _adShownInSession = true;
      return (allowed: true, watchedRewarded: true);
    }
    return (allowed: true, watchedRewarded: false);
  }

  Future<void> _apply(SanctumController app, WallpaperTarget target) async {
    final gate = await _gateWallpaperAction(app);
    if (!gate.allowed) return;
    try {
      final file = await app.wallpaperApply.materialize(await _bytes(), widget.wallpaper.id);
      await app.wallpaperApply.applyAndroid(file, target);
      if (!gate.watchedRewarded) {
        _adShownInSession = true;
        await app.monetization.showInterstitialAd();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.t('setWallpaper'))),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _applyLive(SanctumController app) async {
    final gate = await _gateWallpaperAction(app);
    if (!gate.allowed) return;
    try {
      final file = await app.wallpaperApply.materialize(await _bytes(), widget.wallpaper.id);
      final applied = await app.wallpaperApply.applyLiveAndroid(file);
      if (applied && !gate.watchedRewarded) {
        await app.monetization.showInterstitialAd();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            applied
                ? app.t('setLiveWallpaper')
                : (app.localeCode == 'hi'
                    ? 'लाइव वॉलपेपर नहीं बदला गया'
                    : 'Live wallpaper was not changed'),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _saveIos(SanctumController app) async {
    final gate = await _gateWallpaperAction(app);
    if (!gate.allowed) return;
    try {
      final file = await app.wallpaperApply.materialize(await _bytes(), widget.wallpaper.id);
      await app.wallpaperApply.saveToPhotos(file);
      if (!gate.watchedRewarded) {
        _adShownInSession = true;
        await app.monetization.showInterstitialAd();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(app.t('savePhotos'))));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  void _adFailed(SanctumController app) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(app.t('adUnavailable'))),
    );
  }
}

class _LockClockOverlay extends StatelessWidget {
  const _LockClockOverlay();

  @override
  Widget build(BuildContext context) {
    final now = TimeOfDay.now();
    final hour = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final minute = now.minute.toString().padLeft(2, '0');
    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0, -0.62),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$hour:$minute',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 72,
                fontWeight: FontWeight.w300,
                letterSpacing: 1.5,
                shadows: [Shadow(blurRadius: 18, color: Colors.black)],
              ),
            ),
            Text(
              MaterialLocalizations.of(context).formatMediumDate(DateTime.now()),
              style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
