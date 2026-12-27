import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/live_darshan.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class WallpaperCard extends StatelessWidget {
  const WallpaperCard({
    super.key,
    required this.url,
    this.live = false,
    this.heroTag,
    this.radius = 18,
    this.overlay,
  });

  final String url;
  final bool live;
  final String? heroTag;
  final double radius;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final art = live
        ? LiveDarshan(url: url, compact: true)
        : WallpaperArtImage(url: url);
    final framed = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: SanctumColors.frame, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x73000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: Stack(
          fit: StackFit.expand,
          children: [
            art,
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: SanctumColors.gold.withOpacity(0.34)),
                borderRadius: BorderRadius.circular(radius - 1),
              ),
            ),
            if (overlay != null) overlay!,
          ],
        ),
      ),
    );
    if (heroTag == null) return framed;
    return Hero(tag: heroTag!, child: framed);
  }
}
