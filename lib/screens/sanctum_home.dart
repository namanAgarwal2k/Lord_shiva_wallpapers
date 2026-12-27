import 'package:flutter/material.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/screens/darshan_viewer.dart';
import 'package:shiv_wallpaper/screens/status_card_screen.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/sanctum_surface.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_card.dart';

class SanctumHome extends StatelessWidget {
  const SanctumHome({super.key, this.onOpenJapa});

  final VoidCallback? onOpenJapa;

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    final catalogue = app.catalogue!;
    final mantra = app.todayMantra;
    final wallpaper = app.wallpaperFor(mantra) ?? catalogue.wallpapers.first;
    final festival = catalogue.activeFestival;
    return ListenableBuilder(
      listenable: app.japa,
      builder: (context, _) {
        final japa = app.japa.state;
        return SanctumSurface(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              SanctumCopy.t('appTitle', app.localeCode),
                              style: SanctumTheme.display(size: 26),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              app.t('homeSubtitle'),
                              style: SanctumTheme.ui(color: SanctumColors.ash, size: 15),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: onOpenJapa,
                        child: Container(
                          key: const Key('home-streak-pill'),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: SanctumColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: japa.streakDays > 0 ? SanctumColors.gold : SanctumColors.frame,
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                color: japa.streakDays > 0 ? SanctumColors.gold : SanctumColors.rudra,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${japa.streakDays}',
                                style: SanctumTheme.ui(
                                  color: SanctumColors.gold,
                                  size: 16,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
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
      },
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
      decoration: SanctumTheme.cardDecoration(radius: 24),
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
                  style: SanctumTheme.display(color: SanctumColors.ivory, size: 22),
                ),
                const SizedBox(height: 4),
                Text(mantra.transliteration, style: SanctumTheme.ui(color: SanctumColors.ash, size: 15)),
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
            child: Text(title, style: SanctumTheme.ui(size: 18, weight: FontWeight.w700)),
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
                          child: WallpaperCard(
                            url: item.imageUrl,
                            live: item.isLive,
                            heroTag: 'darshan-$heroPrefix-${item.id}',
                            radius: 16,
                            overlay: item.isPremium &&
                                    !SanctumScope.of(context)
                                        .monetization
                                        .isWallpaperUnlocked(item.id, isPremium: true)
                                ? const Align(
                                    alignment: Alignment.topRight,
                                    child: Padding(
                                      padding: EdgeInsets.all(6),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Color(0xCC161822),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(5),
                                          child: Icon(
                                            Icons.play_circle_outline,
                                            color: SanctumColors.gold,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.title.resolve(locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SanctumTheme.ui(color: SanctumColors.ash, size: 13),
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
