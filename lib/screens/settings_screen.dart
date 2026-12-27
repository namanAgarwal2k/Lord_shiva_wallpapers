import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/app_scope.dart';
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
              Text(app.t('settingsTitle'), style: SanctumTheme.display(size: 26)),
              const SizedBox(height: 12),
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
              const Divider(color: Color(0x55D4AF37)),
              Text(app.t('privacy'), style: SanctumTheme.display(size: 20)),
              const SizedBox(height: 8),
              Text(
                app.localeCode == 'hi'
                    ? 'यह ऐप बिना लॉगिन चलता है। पसंद स्थानीय रूप से सहेजी जाती हैं। होम, गैलरी और सेटिंग्स पर बैनर दिख सकते हैं, और प्रीमियम वॉलपेपर व स्टेटस कार्ड अनलॉक के लिए वैकल्पिक रिवॉर्डेड विज्ञापन हैं। जप और वॉलपेपर पूर्वावलोकन विज्ञापन-मुक्त रहते हैं।'
                    : 'This app works without login. Preferences stay on device. Banners appear on Home, Gallery, and Settings, and rewarded video ads unlock premium wallpapers and status card sharing. Japa and wallpaper preview stay ad-free.',
                style: SanctumTheme.ui(color: SanctumColors.ash, size: 15, height: 1.45),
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
}
