/// Bilingual helpers for `en` / `hi` maps used across Consumer and Admin apps.
class Bilingual {
  const Bilingual._();

  static const supported = ['en', 'hi'];

  static String resolve(Map<String, String> values, String localeCode) {
    final normalized = localeCode.toLowerCase().startsWith('hi') ? 'hi' : 'en';
    final preferred = values[normalized];
    if (preferred != null && preferred.trim().isNotEmpty) {
      return preferred;
    }
    final fallback = values['en'];
    if (fallback != null && fallback.trim().isNotEmpty) {
      return fallback;
    }
    return values.values.firstWhere(
      (value) => value.trim().isNotEmpty,
      orElse: () => '',
    );
  }

  static bool isComplete(Map<String, String> values) {
    return supported.every((code) {
      final value = values[code];
      return value != null && value.trim().isNotEmpty;
    });
  }
}

class SanctumCopy {
  const SanctumCopy._();

  static const Map<String, Map<String, String>> strings = {
    'appTitle': {
      'en': 'Shiv Wallpaper & Jaap Counter',
      'hi': 'शिव वॉलपेपर और जप काउंटर',
    },
    'tabSanctum': {'en': 'Sanctum', 'hi': 'मंदिर'},
    'tabGallery': {'en': 'Gallery', 'hi': 'गैलरी'},
    'tabJapa': {'en': 'Japa', 'hi': 'जप'},
    'tabSettings': {'en': 'Settings', 'hi': 'सेटिंग्स'},
    'settingsTitle': {'en': 'Settings', 'hi': 'सेटिंग्स'},
    'dailyMantra': {'en': "Today's Mantra", 'hi': 'आज का मंत्र'},
    'shareStatus': {'en': 'Share Status Card', 'hi': 'स्टेटस कार्ड साझा करें'},
    'setWallpaper': {'en': 'Set Wallpaper', 'hi': 'वॉलपेपर लगाएँ'},
    'lockPreview': {'en': 'Lock-screen preview', 'hi': 'लॉक-स्क्रीन पूर्वावलोकन'},
    'language': {'en': 'Language', 'hi': 'भाषा'},
    'sanctumPass': {'en': 'Shiva Sanctum Pass', 'hi': 'शिव सैंक्टम पास'},
    'restore': {'en': 'Restore purchases', 'hi': 'खरीदारी पुनर्स्थापित करें'},
    'somwarAuto': {'en': 'Somwar auto-wallpaper', 'hi': 'सोमवार ऑटो-वॉलपेपर'},
    'festivalAuto': {
      'en': 'Festival auto-wallpaper',
      'hi': 'पर्व ऑटो-वॉलपेपर',
    },
    'watchToUnlock': {
      'en': 'Watch a short video to unlock',
      'hi': 'अनलॉक करने के लिए छोटा वीडियो देखें',
    },
    'adUnavailable': {
      'en': 'The video ad could not load. Please try again in a moment.',
      'hi': 'वीडियो विज्ञापन लोड नहीं हो सका। कृपया थोड़ी देर बाद फिर कोशिश करें।',
    },
    'malaComplete': {'en': 'Mala complete', 'hi': 'माला पूर्ण'},
    'streak': {'en': 'Daily mala streak', 'hi': 'दैनिक माला श्रृंखला'},
    'privacy': {'en': 'Privacy & About', 'hi': 'गोपनीयता और परिचय'},
    'home': {'en': 'Home', 'hi': 'होम'},
    'lock': {'en': 'Lock', 'hi': 'लॉक'},
    'both': {'en': 'Both', 'hi': 'दोनों'},
    'savePhotos': {'en': 'Save to Photos', 'hi': 'फ़ोटो में सहेजें'},
    'iosGuide': {
      'en': 'Open Photos, tap Share, then Use as Wallpaper. Keep the clock in the upper dark space.',
      'hi': 'फ़ोटो खोलें, साझा करें, फिर वॉलपेपर के रूप में उपयोग करें। घड़ी ऊपरी अंधेरे स्थान में रखें।',
    },
    'devoteeName': {'en': 'Devotee name (optional)', 'hi': 'भक्त का नाम (वैकल्पिक)'},
    'watermarkNote': {
      'en': 'Free export includes a subtle watermark.',
      'hi': 'निःशुल्क निर्यात में हल्का वॉटरमार्क रहता है।',
    },
    'adFree': {'en': '24h Ad-Free Darshan', 'hi': '24 घंटे विज्ञापन-मुक्त दर्शन'},
    'japaHaptics': {'en': 'Japa haptics', 'hi': 'जप कंपन'},
    'clockPreviewDefault': {
      'en': 'Lock-screen clock preview default',
      'hi': 'लॉक-स्क्रीन घड़ी पूर्वावलोकन डिफ़ॉल्ट',
    },
    'setLiveWallpaper': {
      'en': 'Set Live Wallpaper',
      'hi': 'लाइव वॉलपेपर लगाएँ',
    },
    'filterAll': {'en': 'All', 'hi': 'सभी'},
    'filter4k': {'en': '4K', 'hi': '4K'},
    'filterDepth': {'en': 'Depth-Ready', 'hi': 'डेप्थ-रेडी'},
    'filterLive': {'en': 'Live/Parallax', 'hi': 'लाइव/पैरालैक्स'},
    'offlineReady': {
      'en': 'Offline starter pack ready',
      'hi': 'ऑफ़लाइन स्टार्टर पैक तैयार',
    },
    'homeSubtitle': {
      'en': '4K Darshan & Sacred Mantras',
      'hi': '4K दर्शन और पावन मंत्र',
    },
    'cardTemplate': {'en': 'Template', 'hi': 'टेम्पलेट'},
    'blessingLine': {'en': 'Blessing line', 'hi': 'आशीर्वाद पंक्ति'},
    'accentColor': {'en': 'Accent color', 'hi': 'रंग चुनें'},
    'showTransliteration': {'en': 'Transliteration', 'hi': 'लिप्यंतरण'},
    'showMeaning': {'en': 'Meaning', 'hi': 'अर्थ'},
    'tplClassic': {'en': 'Classic', 'hi': 'क्लासिक'},
    'tplFramed': {'en': 'Sacred Frame', 'hi': 'पावन फ्रेम'},
    'tplBottom': {'en': 'Bottom Card', 'hi': 'नीचे कार्ड'},
    'tplMinimal': {'en': 'Minimal', 'hi': 'मिनिमल'},
    'cardBackground': {'en': 'Background', 'hi': 'पृष्ठभूमि'},
    'cardMantra': {'en': 'Mantra', 'hi': 'मंत्र'},
    'cardTopLine': {'en': 'Top line (Mantra / Verse)', 'hi': 'मुख्य पंक्ति (मंत्र)'},
    'cardMeaningLine': {'en': 'Meaning / Quote line', 'hi': 'अर्थ / सुविचार पंक्ति'},
  };

  static String t(String key, String localeCode) {
    final map = strings[key];
    if (map == null) return key;
    return Bilingual.resolve(map, localeCode);
  }
}
