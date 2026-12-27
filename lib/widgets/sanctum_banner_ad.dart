import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/services/ad_config.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

/// Anchored adaptive banner in a dark sanctum frame. Collapses to zero height
/// while loading, after a failure, or whenever Sanctum Pass / ad-free is on.
class SanctumBannerAd extends StatefulWidget {
  const SanctumBannerAd({super.key});

  @override
  State<SanctumBannerAd> createState() => _SanctumBannerAdState();
}

class _SanctumBannerAdState extends State<SanctumBannerAd> {
  static const _horizontalPadding = 8.0;

  BannerAd? _banner;
  Timer? _retry;
  bool _loaded = false;
  bool _requested = false;
  bool _failed = false;
  int _failures = 0;
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBanner();
  }

  @override
  void dispose() {
    _generation += 1;
    _retry?.cancel();
    _banner?.dispose();
    _banner = null;
    super.dispose();
  }

  Future<void> _syncBanner() async {
    final app = SanctumScope.of(context);
    final ads = app.monetization.ads;
    if (!app.monetization.shouldShowAds || !ads.isReady) {
      if (_banner != null || _loaded || _requested || _failed || _retry != null) {
        _disposeBanner();
        if (mounted) setState(() {});
      }
      return;
    }
    if (_requested || _failed) return;
    final generation = ++_generation;
    _requested = true;
    final width = (MediaQuery.sizeOf(context).width - (_horizontalPadding * 2))
        .truncate()
        .clamp(1, 10000);
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || generation != _generation) return;
    if (size == null) {
      _scheduleRetry();
      return;
    }
    late final BannerAd banner;
    banner = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || generation != _generation || !identical(_banner, ad)) {
            return;
          }
          _retry?.cancel();
          _retry = null;
          setState(() {
            _banner = ad as BannerAd;
            _loaded = true;
            _failed = false;
            _failures = 0;
          });
        },
        onAdFailedToLoad: (ad, error) {
          if (generation != _generation || !identical(_banner, ad)) return;
          ad.dispose();
          _banner = null;
          if (!mounted) return;
          setState(() {
            _loaded = false;
          });
          _scheduleRetry();
        },
      ),
    );
    _banner = banner;
    await banner.load();
  }

  void _scheduleRetry() {
    _failed = true;
    _requested = false;
    _failures += 1;
    _retry?.cancel();
    final seconds = (15 * _failures).clamp(15, 60);
    final generation = _generation;
    _retry = Timer(Duration(seconds: seconds), () {
      if (!mounted || generation != _generation) return;
      _failed = false;
      _syncBanner();
    });
  }

  void _disposeBanner() {
    _generation += 1;
    _retry?.cancel();
    _retry = null;
    _banner?.dispose();
    _banner = null;
    _loaded = false;
    _requested = false;
    _failed = false;
    _failures = 0;
  }

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    if (!app.monetization.shouldShowAds || !_loaded || _banner == null) {
      return const SizedBox.shrink();
    }
    final banner = _banner!;
    return Container(
      key: const Key('sanctum-banner-ad'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(_horizontalPadding, 6, _horizontalPadding, 6),
      decoration: const BoxDecoration(
        color: SanctumColors.surface,
        border: Border(
          top: BorderSide(color: SanctumColors.frame, width: 1.2),
        ),
      ),
      child: Center(
        child: SizedBox(
          width: banner.size.width.toDouble(),
          height: banner.size.height.toDouble(),
          child: AdWidget(ad: banner),
        ),
      ),
    );
  }
}
