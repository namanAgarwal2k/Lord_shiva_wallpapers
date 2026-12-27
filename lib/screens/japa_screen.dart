import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/services/japa_audio_service.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/ambient_glow.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class JapaScreen extends StatelessWidget {
  const JapaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    final wallpaper = app.catalogue!.wallpapers.first;
    return ListenableBuilder(
      listenable: app.japa,
      builder: (context, _) {
        final state = app.japa.state;
        final track = app.japa.currentTrack;
        final hi = app.localeCode == 'hi';
        return AmbientGlow(
          child: Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                child: Opacity(
                  opacity: 0.25,
                  child: WallpaperArtImage(url: wallpaper.imageUrl),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            Text(
                              hi ? 'जप और मंत्र' : 'Japa & Mantra',
                              style: SanctumTheme.display(size: 26),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: SanctumColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: SanctumColors.gold.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: SanctumColors.gold,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '${app.t('streak')}: ${state.streakDays}  •  ${hi ? 'आज की माला' : 'Malas today'}: ${state.completedMalasToday}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SanctumTheme.ui(color: SanctumColors.gold, size: 13, weight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 44,
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.white,
                              Colors.white,
                              Color(0x55FFFFFF),
                            ],
                            stops: [0.0, 0.86, 1.0],
                          ).createShader(bounds),
                          blendMode: BlendMode.dstIn,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: JapaAudioService.tracks.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final item = JapaAudioService.tracks[index];
                              final label = hi ? item.titleHi : item.titleEn;
                              return ChoiceChip(
                                label: Text(label),
                                selected: app.japa.currentLoop == item.key,
                                onSelected: (_) => app.japa.selectLoop(item.key),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          decoration: SanctumTheme.cardDecoration(radius: 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                track.sanskrit,
                                textAlign: TextAlign.center,
                                style: SanctumTheme.display(
                                  color: SanctumColors.gold,
                                  size: track.sanskrit.length <= 20 ? 24 : 18,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                track.transliteration,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: SanctumTheme.ui(
                                  color: SanctumColors.ivory,
                                  size: 14,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                hi ? track.meaningHi : track.meaningEn,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: SanctumTheme.ui(
                                  color: SanctumColors.ash,
                                  size: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => app.japa.tapBead(haptics: app.japaHaptics),
                          child: Ink(
                            width: 210,
                            height: 210,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: SanctumColors.charcoal.withValues(alpha: 0.9),
                              border: Border.all(color: SanctumColors.gold, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: SanctumColors.gold.withValues(alpha: 0.18),
                                  blurRadius: 28,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${state.bead}',
                                    style: const TextStyle(
                                      color: SanctumColors.gold,
                                      fontSize: 54,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Text('/ 108', style: TextStyle(color: SanctumColors.ash)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (state.bead >= 108)
                        Text(app.t('malaComplete'), style: const TextStyle(color: SanctumColors.gold)),
                      TextButton(
                        onPressed: () => app.japa.reset(),
                        child: Text(hi ? 'रीसेट' : 'Reset'),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
