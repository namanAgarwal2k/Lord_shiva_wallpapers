import 'package:flutter/material.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/screens/darshan_viewer.dart';
import 'package:shiv_wallpaper/screens/status_card_screen.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/ambient_glow.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class SanctumHome extends StatelessWidget {
  const SanctumHome({super.key});

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    final catalogue = app.catalogue!;
    final mantra = app.todayMantra;
    final wallpaper = app.wallpaperFor(mantra) ?? catalogue.wallpapers.first;
    final festival = catalogue.activeFestival;
    return AmbientGlow(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    SanctumCopy.t('appTitle', app.localeCode),
                    style: const TextStyle(
                      color: SanctumColors.gold,
                      fontSize: 26,
                      fontFamily: 'Georgia',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    app.source == 'bundled' ? app.t('offlineReady') : '4K Darshan & Mantra',
                    style: const TextStyle(color: SanctumColors.ash),
                  ),
                ],
              ),
            ),
          ),
          if (festival != null && _festivalIsActive(festival))
            SliverToBoxAdapter(child: _FestivalBanner(festival: festival, locale: app.localeCode)),
          SliverToBoxAdapter(
            child: _MantraCard(
              mantra: mantra,
              wallpaper: wallpaper,
              locale: app.localeCode,
              onShare: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => StatusCardScreen(mantra: mantra, wallpaper: wallpaper),
                  ),
                );
              },
            ),
          ),
          if (app.savedWallpapers.isNotEmpty)
            SliverToBoxAdapter(
              child: _Rail(
                title: app.localeCode == 'hi' ? 'सहेजे दर्शन' : 'Saved Darshan',
                items: app.savedWallpapers,
                locale: app.localeCode,
                heroPrefix: 'saved',
              ),
            ),
          for (final collection in [...catalogue.collections]..sort((a, b) => a.order.compareTo(b.order)))
            SliverToBoxAdapter(
              child: _Rail(
                title: collection.title.resolve(app.localeCode),
                items: catalogue.wallpapersIn(collection.id),
                locale: app.localeCode,
                heroPrefix: collection.id,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    );
  }
}

bool _festivalIsActive(FestivalBanner festival) {
  final now = DateTime.now();
  final start = DateTime.tryParse(festival.startsAt);
  final end = DateTime.tryParse(festival.endsAt);
  if (start != null && now.isBefore(start)) return false;
  if (end != null && now.isAfter(end)) return false;
  return true;
}

class _FestivalBanner extends StatelessWidget {
  const _FestivalBanner({required this.festival, required this.locale});

  final FestivalBanner festival;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final ends = DateTime.tryParse(festival.endsAt);
    final remaining = ends?.difference(DateTime.now());
    final countdown = remaining == null
        ? ''
        : remaining.isNegative
            ? (locale == 'hi' ? 'आज का पर्व' : 'Festival today')
            : '${remaining.inHours}h ${remaining.inMinutes.remainder(60)}m';
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SanctumColors.charcoal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SanctumColors.gold.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  festival.badge.resolve(locale),
                  style: const TextStyle(color: SanctumColors.gold, letterSpacing: 0.6),
                ),
                const SizedBox(height: 4),
                Text(
                  festival.title.resolve(locale),
                  style: const TextStyle(color: SanctumColors.ivory, fontSize: 18),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: SanctumColors.gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(countdown, style: const TextStyle(color: SanctumColors.gold, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _MantraCard extends StatelessWidget {
  const _MantraCard({
    required this.mantra,
    required this.wallpaper,
    required this.locale,
    required this.onShare,
  });

  final DailyMantraCard mantra;
  final WallpaperItem wallpaper;
  final String locale;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      decoration: BoxDecoration(
        color: SanctumColors.charcoal,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 210,
            child: WallpaperArtImage(url: wallpaper.imageUrl),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  SanctumCopy.t('dailyMantra', locale),
                  style: const TextStyle(color: SanctumColors.gold, fontSize: 12, letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                Text(
                  mantra.sanskrit,
                  softWrap: true,
                  style: const TextStyle(color: SanctumColors.ivory, fontSize: 22, fontFamily: 'Georgia'),
                ),
                const SizedBox(height: 4),
                Text(mantra.transliteration, style: const TextStyle(color: SanctumColors.ash)),
                const SizedBox(height: 8),
                Text(mantra.meaning.resolve(locale), style: const TextStyle(color: SanctumColors.ivory)),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: onShare,
                    style: FilledButton.styleFrom(
                      backgroundColor: SanctumColors.gold,
                      foregroundColor: SanctumColors.amoled,
                    ),
                    child: Text(SanctumCopy.t('shareStatus', locale)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.title,
    required this.items,
    required this.locale,
    required this.heroPrefix,
  });

  final String title;
  final List<WallpaperItem> items;
  final String locale;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text(title, style: const TextStyle(color: SanctumColors.ivory, fontSize: 18)),
          ),
          SizedBox(
            height: 210,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DarshanViewer(
                          wallpaper: item,
                          heroTag: 'darshan-$heroPrefix-${item.id}',
                        ),
                      ),
                    );
                  },
                  child: SizedBox(
                    width: 124,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Hero(
                            tag: 'darshan-$heroPrefix-${item.id}',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: WallpaperArtImage(url: item.imageUrl),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.title.resolve(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: SanctumColors.ash, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
