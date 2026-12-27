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
  BannerAd? _banner;
  bool _loaded = false;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBanner();
  }

  @override
  void dispose() {
    _banner?.dispose();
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
    if (_requested) return;
    _requested = true;
    final width = MediaQuery.sizeOf(context).width.truncate();
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (!mounted) return;
    if (size == null) {
      _requested = false;
      return;
    }
    final banner = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _banner = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _banner = null;
            _loaded = false;
            _requested = false;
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
  }

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncBanner();
    });
    if (!app.monetization.shouldShowAds) {
      return const SizedBox.shrink();
    }
    if (!_loaded || _banner == null) {
      return const SizedBox.shrink();
    }
    final banner = _banner!;
    return Container(
      key: const Key('sanctum-banner-ad'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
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
