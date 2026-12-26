import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/services/monetization_service.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          app.t('sanctumPass'),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: SanctumColors.gold,
            fontSize: 24,
            fontFamily: 'Georgia',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          app.monetization.hasPass
              ? (app.localeCode == 'hi' ? 'पास सक्रिय है' : 'Pass is active')
              : (app.localeCode == 'hi'
                  ? 'विज्ञापन-मुक्त दर्शन, 4K और बिना वॉटरमार्क कार्ड'
                  : 'Ad-free darshan, 4K unlocks, and watermark-free cards'),
          style: const TextStyle(color: SanctumColors.ash),
        ),
        const SizedBox(height: 16),
        _sku(context, app, MonetizationIds.monthlySku, '₹49 / \$1.99', app.localeCode == 'hi' ? 'मासिक' : 'Monthly'),
        _sku(context, app, MonetizationIds.yearlySku, '₹299 / \$14.99', app.localeCode == 'hi' ? 'वार्षिक' : 'Yearly'),
        _sku(context, app, MonetizationIds.festivalSku, '₹29 / \$0.99', app.localeCode == 'hi' ? 'पर्व पास' : 'Festival Pass'),
        TextButton(
          onPressed: () async {
            await app.monetization.restore();
            app.refresh();
          },
          child: Text(app.t('restore')),
        ),
        const Divider(color: Color(0x33D4AF37)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(app.t('language')),
          subtitle: Text(app.localeCode == 'hi' ? 'हिंदी' : 'English'),
          value: app.localeCode == 'hi',
          activeColor: SanctumColors.gold,
          onChanged: (hi) => app.setLocale(hi ? 'hi' : 'en'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(app.t('somwarAuto')),
          value: app.autoWallpaper.somwarEnabled,
          activeColor: SanctumColors.gold,
          onChanged: (value) async {
            await app.autoWallpaper.setSomwar(value);
            app.refresh();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(app.t('festivalAuto')),
          value: app.autoWallpaper.festivalEnabled,
          activeColor: SanctumColors.gold,
          onChanged: (value) async {
            await app.autoWallpaper.setFestival(value);
            app.refresh();
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(app.t('adFree')),
          subtitle: Text(app.t('watchToUnlock')),
          trailing: const Icon(Icons.play_circle_outline, color: SanctumColors.gold),
          onTap: () async {
            await app.monetization.unlockAdFreeDay();
            app.refresh();
          },
        ),
        const Divider(color: Color(0x33D4AF37)),
        Text(app.t('privacy'), style: const TextStyle(color: SanctumColors.gold, fontSize: 18)),
        const SizedBox(height: 8),
        Text(
          app.localeCode == 'hi'
              ? 'यह ऐप बिना लॉगिन चलता है। पसंद स्थानीय रूप से सहेजी जाती हैं। कोई बैनर या जबरन इंटरस्टिशियल नहीं है।'
              : 'This app works without login. Preferences stay on device. There are no banner ads and no forced interstitials.',
          style: const TextStyle(color: SanctumColors.ash, height: 1.4),
        ),
        if (app.monetization.showDemoBadge)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'DEMO_TEST_ONLY',
              style: TextStyle(color: SanctumColors.rudra, letterSpacing: 1.2),
            ),
          ),
      ],
    );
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
      decoration: BoxDecoration(
        color: SanctumColors.charcoal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SanctumColors.gold.withOpacity(0.25)),
      ),
      child: ListTile(
        title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: SanctumColors.ivory)),
        subtitle: Text(price, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: SanctumColors.ash)),
        trailing: FilledButton(
          onPressed: () async {
            await app.monetization.purchase(sku);
            app.refresh();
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
