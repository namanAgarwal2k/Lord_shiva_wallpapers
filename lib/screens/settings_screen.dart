import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/services/monetization_service.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/sanctum_surface.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return SanctumSurface(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(app.t('sanctumPass'), style: SanctumTheme.display(size: 26)),
              const SizedBox(height: 8),
              Text(
                app.monetization.hasPass
                    ? (app.localeCode == 'hi' ? 'पास सक्रिय है' : 'Pass is active')
                    : (app.localeCode == 'hi'
                        ? 'विज्ञापन-मुक्त दर्शन, 4K और बिना वॉटरमार्क कार्ड'
                        : 'Ad-free darshan, 4K unlocks, and watermark-free cards'),
                style: SanctumTheme.ui(color: SanctumColors.ash, size: 15),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  key: const Key('pass-status-badge'),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: app.monetization.hasPass
                        ? SanctumColors.gold.withOpacity(0.18)
                        : SanctumColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: SanctumColors.frame),
                  ),
                  child: Text(
                    app.monetization.hasPass
                        ? (app.localeCode == 'hi' ? 'सैंक्टम पास चालू' : 'Sanctum Pass on')
                        : (app.localeCode == 'hi' ? 'सैंक्टम पास बंद' : 'Sanctum Pass off'),
                    style: SanctumTheme.ui(
                      color: app.monetization.hasPass ? SanctumColors.gold : SanctumColors.ash,
                      size: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _sku(context, app, MonetizationIds.monthlySku, '₹49 / \$1.99', app.localeCode == 'hi' ? 'मासिक' : 'Monthly'),
              _sku(context, app, MonetizationIds.yearlySku, '₹299 / \$14.99', app.localeCode == 'hi' ? 'वार्षिक' : 'Yearly'),
              _sku(context, app, MonetizationIds.festivalSku, '₹29 / \$0.99', app.localeCode == 'hi' ? 'पर्व पास' : 'Festival Pass'),
              TextButton(
                onPressed: () async {
                  await app.monetization.restore();
                  app.refresh();
                  if (context.mounted) {
                    _toast(context, app.localeCode == 'hi' ? 'खरीदारी जाँची गई' : 'Purchases restored');
                  }
                },
                child: Text(app.t('restore')),
              ),
              const Divider(color: Color(0x55D4AF37)),
              SwitchListTile(
                key: const Key('settings-language'),
                contentPadding: EdgeInsets.zero,
                title: Text(app.t('language'), style: SanctumTheme.ui()),
                subtitle: Text(
                  app.localeCode == 'hi' ? 'हिंदी' : 'English',
                  style: SanctumTheme.ui(color: SanctumColors.ash, size: 14),
                ),
                value: app.localeCode == 'hi',
                onChanged: (hi) {
                  app.setLocale(hi ? 'hi' : 'en');
                  _toast(context, hi ? 'भाषा: हिंदी' : 'Language: English');
                },
              ),
              SwitchListTile(
                key: const Key('settings-somwar'),
                contentPadding: EdgeInsets.zero,
                title: Text(app.t('somwarAuto'), style: SanctumTheme.ui()),
                subtitle: Text(
                  app.autoWallpaper.somwarEnabled
                      ? (app.localeCode == 'hi' ? 'सोमवार अनुस्मारक चालू' : 'Monday reminder on')
                      : (app.localeCode == 'hi' ? 'सोमवार अनुस्मारक बंद' : 'Monday reminder off'),
                  style: SanctumTheme.ui(color: SanctumColors.ash, size: 14),
                ),
                value: app.autoWallpaper.somwarEnabled,
                onChanged: (value) async {
                  app.autoWallpaper.somwarEnabled = value;
                  app.refresh();
                  await app.autoWallpaper.setSomwar(value);
                  app.refresh();
                  if (context.mounted) {
                    _toast(
                      context,
                      value
                          ? (app.localeCode == 'hi' ? 'सोमवार ऑटो-वॉलपेपर चालू' : 'Somwar auto-wallpaper on')
                          : (app.localeCode == 'hi' ? 'सोमवार ऑटो-वॉलपेपर बंद' : 'Somwar auto-wallpaper off'),
                    );
                  }
                },
              ),
              SwitchListTile(
                key: const Key('settings-festival'),
                contentPadding: EdgeInsets.zero,
                title: Text(app.t('festivalAuto'), style: SanctumTheme.ui()),
                subtitle: Text(
                  app.autoWallpaper.festivalEnabled
                      ? (app.localeCode == 'hi' ? 'पर्व सूचना चालू' : 'Festival alerts on')
                      : (app.localeCode == 'hi' ? 'पर्व सूचना बंद' : 'Festival alerts off'),
                  style: SanctumTheme.ui(color: SanctumColors.ash, size: 14),
                ),
                value: app.autoWallpaper.festivalEnabled,
                onChanged: (value) async {
                  app.autoWallpaper.festivalEnabled = value;
                  app.refresh();
                  await app.autoWallpaper.setFestival(value);
                  app.refresh();
                  if (context.mounted) {
                    _toast(
                      context,
                      value
                          ? (app.localeCode == 'hi' ? 'पर्व सूचना चालू' : 'Festival alerts on')
                          : (app.localeCode == 'hi' ? 'पर्व सूचना बंद' : 'Festival alerts off'),
                    );
                  }
                },
              ),
              SwitchListTile(
                key: const Key('settings-haptics'),
                contentPadding: EdgeInsets.zero,
                title: Text(app.t('japaHaptics'), style: SanctumTheme.ui()),
                subtitle: Text(
                  app.japaHaptics
                      ? (app.localeCode == 'hi' ? 'जप कंपन चालू' : 'Japa haptics on')
                      : (app.localeCode == 'hi' ? 'जप कंपन बंद' : 'Japa haptics off'),
                  style: SanctumTheme.ui(color: SanctumColors.ash, size: 14),
                ),
                value: app.japaHaptics,
                onChanged: (value) async {
                  await app.setJapaHaptics(value);
                  if (context.mounted) {
                    _toast(
                      context,
                      value
                          ? (app.localeCode == 'hi' ? 'जप कंपन चालू' : 'Japa haptics on')
                          : (app.localeCode == 'hi' ? 'जप कंपन बंद' : 'Japa haptics off'),
                    );
                  }
                },
              ),
              SwitchListTile(
                key: const Key('settings-clock'),
                contentPadding: EdgeInsets.zero,
                title: Text(app.t('clockPreviewDefault'), style: SanctumTheme.ui()),
                subtitle: Text(
                  app.clockPreviewDefault
                      ? (app.localeCode == 'hi' ? 'पूर्वावलोकन डिफ़ॉल्ट चालू' : 'Preview default on')
                      : (app.localeCode == 'hi' ? 'पूर्वावलोकन डिफ़ॉल्ट बंद' : 'Preview default off'),
                  style: SanctumTheme.ui(color: SanctumColors.ash, size: 14),
                ),
                value: app.clockPreviewDefault,
                onChanged: (value) async {
                  await app.setClockPreviewDefault(value);
                  if (context.mounted) {
                    _toast(
                      context,
                      value
                          ? (app.localeCode == 'hi' ? 'लॉक-स्क्रीन घड़ी चालू' : 'Lock-screen clock on')
                          : (app.localeCode == 'hi' ? 'लॉक-स्क्रीन घड़ी बंद' : 'Lock-screen clock off'),
                    );
                  }
                },
              ),
              if (app.monetization.canToggleDemoPass)
                SwitchListTile(
                  key: const Key('settings-pass-demo'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(app.t('passDemo'), style: SanctumTheme.ui()),
                  subtitle: Text(
                    app.monetization.hasPass
                        ? (app.localeCode == 'hi' ? 'डेमो पास सक्रिय' : 'Demo pass active')
                        : (app.localeCode == 'hi' ? 'डेमो पास निष्क्रिय' : 'Demo pass inactive'),
                    style: SanctumTheme.ui(color: SanctumColors.ash, size: 14),
                  ),
                  value: app.monetization.hasPass,
                  onChanged: (value) async {
                    try {
                      await app.monetization.setDemoPass(value);
                      app.refresh();
                      if (context.mounted) {
                        _toast(
                          context,
                          value
                              ? (app.localeCode == 'hi' ? 'डेमो पास चालू' : 'Demo pass on')
                              : (app.localeCode == 'hi' ? 'डेमो पास बंद' : 'Demo pass off'),
                        );
                      }
                    } catch (error) {
                      if (context.mounted) _toast(context, '$error');
                    }
                  },
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(app.t('adFree'), style: SanctumTheme.ui()),
                subtitle: Text(app.t('watchToUnlock'), style: SanctumTheme.ui(color: SanctumColors.ash, size: 14)),
                trailing: const Icon(Icons.play_circle_outline, color: SanctumColors.gold),
                onTap: () async {
                  final ok = await app.monetization.unlockAdFreeDay();
                  app.refresh();
                  if (!context.mounted) return;
                  _toast(
                    context,
                    ok
                        ? (app.localeCode == 'hi' ? '24 घंटे विज्ञापन-मुक्त' : '24h ad-free darshan')
                        : app.t('adUnavailable'),
                  );
                },
              ),
              const Divider(color: Color(0x55D4AF37)),
              Text(app.t('privacy'), style: SanctumTheme.display(size: 20)),
              const SizedBox(height: 8),
              Text(
                app.localeCode == 'hi'
                    ? 'यह ऐप बिना लॉगिन चलता है। पसंद स्थानीय रूप से सहेजी जाती हैं। होम और गैलरी पर शांत बैनर दिख सकते हैं। जप और दर्शन पूर्वावलोकन विज्ञापन-मुक्त रहते हैं। कोई जबरन इंटरस्टिशियल नहीं है।'
                    : 'This app works without login. Preferences stay on device. Quiet banners may appear on Home and Gallery. Japa and wallpaper preview stay ad-free. There are no forced interstitials.',
                style: SanctumTheme.ui(color: SanctumColors.ash, size: 15, height: 1.45),
              ),
              if (app.monetization.showDemoBadge)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'DEMO_TEST_ONLY',
                    style: SanctumTheme.ui(color: SanctumColors.rudra, size: 13, letterSpacing: 1.2),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _sku(
    BuildContext context,
    SanctumController app,
    String sku,
    String price,
    String label,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: SanctumTheme.cardDecoration(radius: 16),
      child: ListTile(
        title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: SanctumTheme.ui()),
        subtitle: Text(price, maxLines: 1, overflow: TextOverflow.ellipsis, style: SanctumTheme.ui(color: SanctumColors.ash, size: 14)),
        trailing: FilledButton(
          onPressed: () async {
            try {
              await app.monetization.purchase(sku);
              app.refresh();
              if (context.mounted) {
                _toast(context, app.localeCode == 'hi' ? 'पास सक्रिय' : 'Pass activated');
              }
            } catch (error) {
              if (context.mounted) _toast(context, '$error');
            }
          },
          style: FilledButton.styleFrom(
            backgroundColor: SanctumColors.gold,
            foregroundColor: SanctumColors.amoled,
          ),
          child: Text(app.localeCode == 'hi' ? 'लें' : 'Choose'),
        ),
      ),
    );
  }
}
