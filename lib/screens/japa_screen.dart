import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/ambient_glow.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class JapaScreen extends StatefulWidget {
  const JapaScreen({super.key});

  @override
  State<JapaScreen> createState() => _JapaScreenState();
}

class _JapaScreenState extends State<JapaScreen> {
  String _loop = 'om';
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    final wallpaper = app.catalogue!.wallpapers.first;
    final state = app.japa.state;
    return AmbientGlow(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.28,
            child: WallpaperArtImage(url: wallpaper.imageUrl),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  Text(
                    app.localeCode == 'hi' ? 'जप और मंत्र' : 'Japa & Mantra',
                    style: const TextStyle(
                      color: SanctumColors.gold,
                      fontSize: 24,
                      fontFamily: 'Georgia',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${app.t('streak')}: ${state.streakDays}',
                    style: const TextStyle(color: SanctumColors.ash),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      _loopChip('Om', 'om'),
                      _loopChip('Mahamrityunjaya', 'mahamrityunjaya'),
                      _loopChip('Tanpura', 'tanpura'),
                      _loopChip(app.localeCode == 'hi' ? 'घंटी' : 'Bell', 'bell'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () async {
                      if (_playing) {
                        await app.japa.stop();
                      } else {
                        await app.japa.playLoop(_loop);
                      }
                      setState(() => _playing = !_playing);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: SanctumColors.gold,
                      foregroundColor: SanctumColors.amoled,
                    ),
                    icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                    label: Text(_playing
                        ? (app.localeCode == 'hi' ? 'विराम' : 'Pause')
                        : (app.localeCode == 'hi' ? 'आरंभ' : 'Play')),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () async {
                      await app.japa.tapBead();
                      if (mounted) setState(() {});
                    },
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SanctumColors.charcoal.withOpacity(0.9),
                        border: Border.all(color: SanctumColors.gold, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: SanctumColors.gold.withOpacity(0.18),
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
                                fontSize: 56,
                                fontFamily: 'Georgia',
                              ),
                            ),
                            const Text('/ 108', style: TextStyle(color: SanctumColors.ash)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (state.bead >= 108)
                    Text(app.t('malaComplete'), style: const TextStyle(color: SanctumColors.gold)),
                  TextButton(
                    onPressed: () async {
                      await app.japa.reset();
                      if (mounted) setState(() {});
                    },
                    child: Text(app.localeCode == 'hi' ? 'रीसेट' : 'Reset'),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loopChip(String label, String key) {
    return ChoiceChip(
      label: Text(label),
      selected: _loop == key,
      onSelected: (_) async {
        setState(() => _loop = key);
        if (_playing) {
          await SanctumScope.of(context).japa.playLoop(key);
        }
      },
    );
  }
}
