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
  bool _loaded = false;
  bool _requested = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBanner();
  }

  @override
  void dispose() {
    _banner?.dispose();
    _banner = null;
    super.dispose();
  }

  Future<void> _syncBanner() async {
    final app = SanctumScope.of(context);
    final ads = app.monetization.ads;
    if (!app.monetization.shouldShowAds || !ads.isReady) {
      if (_banner != null || _loaded || _requested) {
        _disposeBanner();
        if (mounted) setState(() {});
      }
      return;
    }
    if (_requested || _failed) return;
    _requested = true;
    final width = (MediaQuery.sizeOf(context).width - (_horizontalPadding * 2))
        .truncate()
        .clamp(1, 10000);
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (!mounted) return;
    if (size == null) {
      _failed = true;
      return;
    }
    late final BannerAd banner;
    banner = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || !identical(_banner, ad)) return;
          setState(() {
            _banner = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          if (!identical(_banner, ad)) return;
          ad.dispose();
          _banner = null;
          if (!mounted) return;
          setState(() {
            _loaded = false;
            _failed = true;
          });
        },
      ),
    );
    _banner = banner;
    await banner.load();
  }

  void _disposeBanner() {
    _banner?.dispose();
    _banner = null;
    _loaded = false;
    _requested = false;
    _failed = false;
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
