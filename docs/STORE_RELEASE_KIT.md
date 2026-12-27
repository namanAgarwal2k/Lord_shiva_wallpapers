# Lord Shiva Wallpapers v2 — Store Release Kit

Private Admin APK (`com.sudostudio.shivaadmin`) is **sideload-only** and must never be uploaded to Google Play or the App Store.

## Play Store listing (English)

**Title:** Lord Shiva Wallpapers: 4K Darshan  
**Short description:** AMOLED Shiva darshan, daily mantra cards, Somwar auto-wallpaper, and 108 japa.  
**Full description:**

Lord Shiva Wallpapers is a quiet daily sanctuary. Browse temple-grade AMOLED darshan of Adiyogi, Kailash, the 12 Jyotirlingas, Dhyana, Trishul, and Somwar. Preview how a wallpaper sits behind the lock-screen clock, set Home / Lock / Both, share a 9:16 mantra status card, and sit for a 108-bead japa with offline ambient audio.

Quiet anchored banners on Home and Gallery only. No banners on wallpaper preview or Japa. No forced interstitials. Optional rewarded unlocks and Shiva Sanctum Pass.

## Play Store listing (Hindi)

**शीर्षक:** भगवान शिव वॉलपेपर: 4K दर्शन  
**संक्षिप्त विवरण:** एमोलेड शिव दर्शन, दैनिक मंत्र कार्ड, सोमवार ऑटो-वॉलपेपर और 108 जप।  
**पूर्ण विवरण:**

भगवान शिव वॉलपेपर एक शांत दैनिक साधना है। आदियोगी, कैलाश, १२ ज्योतिर्लिंग, ध्यान, त्रिशूल और सोमवार के एमोलेड दर्शन देखें। लॉक-स्क्रीन घड़ी पूर्वावलोकन करें, होम/लॉक/दोनों पर वॉलपेपर लगाएँ, 9:16 मंत्र स्टेटस कार्ड साझा करें, और ऑफ़लाइन ध्वनि के साथ 108 मनकों का जप करें।

होम और गैलरी पर शांत बैनर। जप और दर्शन पूर्वावलोकन विज्ञापन-मुक्त। कोई जबरन इंटरस्टिशियल नहीं।

## App Store listing (English)

**Name:** Lord Shiva Wallpapers  
**Subtitle:** 4K Darshan & Daily Mantra  
**Promotional text:** AMOLED Shiva darshan, bilingual mantra cards, and a 108-bead japa. Quiet banners stay off preview and Japa.  
**Description:** Use the Play Store full description. On iOS, wallpapers are saved to Photos with a Lock Screen guide.  
**Keywords:** shiva, mahadev, wallpaper, mantra, japa, amoled, somwar, kailash, jyotirlinga

## App Store listing (Hindi)

**नाम:** भगवान शिव वॉलपेपर  
**उपशीर्षक:** 4K दर्शन और दैनिक मंत्र  
**कीवर्ड:** शिव, महादेव, वॉलपेपर, मंत्र, जप, सोमवार

## Data Safety / ATT checklist

- No account, phone number, contacts, or location collection.
- Preferences stay on device (`SharedPreferences`).
- Optional AdMob rewarded video only after an explicit tap.
- Anchored test/live banners appear only on Home and Gallery, and hide for Sanctum Pass or a 24h ad-free unlock.
- iOS ATT prompt only if/when live ads are enabled after morning key swap.
- Photos permission is used only to save a wallpaper or status card.
- Motion permission is used only for Live Darshan parallax.
- Admin APK stores the Worker URL and bearer token in secure storage and is never published.

## Privacy Policy template

Sudo Studio operates Lord Shiva Wallpapers. The consumer app does not require login. Local preferences, japa streak, and saved darshan IDs remain on the device. If you opt in to a rewarded video, Google AdMob may process an advertising ID under Google’s policy. Sanctum Pass purchases are handled by Google Play Billing or Apple StoreKit. We do not sell personal data. Contact: founder review email to be inserted before store upload.

## Current founder / sideload test ads

The consumer app ships official Google test IDs so a sideload APK can show real test banners and rewarded videos:

| Surface | Android | iOS |
| --- | --- | --- |
| App ID | `ca-app-pub-3940256099942544~3347511713` | `ca-app-pub-3940256099942544~1458002511` |
| Banner | `ca-app-pub-3940256099942544/6300978111` | `ca-app-pub-3940256099942544/2934735716` |
| Rewarded | `ca-app-pub-3940256099942544/5224354917` | `ca-app-pub-3940256099942544/1712485313` |

Founder device APKs that must show these test ads are built with `--dart-define=ALLOW_DEMO_MONETIZATION=true`. `DEMO_TEST_ONLY` stays true. Store builds must swap the IDs below and leave `ALLOW_DEMO_MONETIZATION` unset.

## 5-minute morning key-swap guide

1. Replace AdMob app IDs in `android/app/src/main/AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`) and `ios/Runner/Info.plist` (`GADApplicationIdentifier`). Keep the Google `SKAdNetworkItems` entry.
2. Pass live IDs at build time:
   - `--dart-define=ADMOB_APP_ANDROID=...`
   - `--dart-define=ADMOB_APP_IOS=...`
   - `--dart-define=ADMOB_BANNER_ANDROID=...`
   - `--dart-define=ADMOB_BANNER_IOS=...`
   - `--dart-define=ADMOB_REWARDED_ANDROID=...`
   - `--dart-define=ADMOB_REWARDED_IOS=...`
3. Set `--dart-define=DEMO_TEST_ONLY=false` only after live IDs are in place.
4. Keep `ALLOW_DEMO_MONETIZATION` unset for store builds.
5. Create Play Billing / StoreKit products: `sanctum_monthly`, `sanctum_yearly`, `sanctum_festival`.
6. Set Cloudflare secret `ADMIN_API_TOKEN` and replace `DEMO_ADMIN_TOKEN_CHANGE_ME`.
7. Deploy `content_pipeline/` only after founder approval. Do not upload `admin_app`.
8. Confirm Home/Gallery banners hide for Sanctum Pass, Japa and wallpaper preview stay banner-free, and there are no interstitial placements.
