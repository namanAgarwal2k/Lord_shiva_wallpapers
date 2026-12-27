import 'package:flutter/material.dart';

class SanctumColors {
  static const amoled = Color(0xFF050508);
  static const charcoal = Color(0xFF161822);
  static const surface = Color(0xFF1B1E2B);
  static const frame = Color(0xFF262938);
  static const gold = Color(0xFFD4AF37);
  static const ash = Color(0xFFD0D3E0);
  static const muted = Color(0xFFC4C7D6);
  static const rudra = Color(0xFFE07A5F);
  static const ivory = Color(0xFFF7F1E4);
}

class SanctumTheme {
  static const _fallback = <String>[
    'Noto Sans Devanagari',
    'NotoSansDevanagari',
    'sans-serif',
  ];

  static TextStyle ui({
    Color color = SanctumColors.ivory,
    double size = 16,
    FontWeight weight = FontWeight.w500,
    double height = 1.35,
    double letterSpacing = 0.1,
  }) {
    return TextStyle(
      color: color,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      fontFamilyFallback: _fallback,
    );
  }

  static TextStyle display({
    Color color = SanctumColors.gold,
    double size = 26,
  }) {
    return TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w600,
      height: 1.25,
      letterSpacing: 0.2,
      fontFamilyFallback: _fallback,
    );
  }

  static BoxDecoration cardDecoration({double radius = 18}) {
    return BoxDecoration(
      color: SanctumColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: SanctumColors.frame, width: 1.2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x66000000),
          blurRadius: 16,
          offset: Offset(0, 8),
        ),
      ],
    );
  }

  static ThemeData dark() {
    const gold = SanctumColors.gold;
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SanctumColors.amoled,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: SanctumColors.rudra,
        surface: SanctumColors.charcoal,
        onPrimary: SanctumColors.amoled,
        onSurface: SanctumColors.ivory,
      ),
    );
    final textTheme = base.textTheme.apply(
      bodyColor: SanctumColors.ivory,
      displayColor: SanctumColors.ivory,
      fontFamilyFallback: _fallback,
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: SanctumColors.ivory,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: display(color: SanctumColors.ivory, size: 20),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SanctumColors.charcoal,
        indicatorColor: gold.withOpacity(0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return ui(
            color: selected ? gold : SanctumColors.ash,
            size: 13,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SanctumColors.surface,
        selectedColor: gold.withOpacity(0.24),
        labelStyle: ui(size: 14),
        side: const BorderSide(color: SanctumColors.frame),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SanctumColors.surface,
        contentTextStyle: ui(size: 15),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? gold : SanctumColors.ash;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? gold.withOpacity(0.38)
              : SanctumColors.frame;
        }),
      ),
      textTheme: textTheme.copyWith(
        bodyMedium: ui(size: 16),
        bodySmall: ui(color: SanctumColors.ash, size: 14),
        titleLarge: display(color: SanctumColors.ivory, size: 22),
        labelLarge: ui(size: 15, weight: FontWeight.w700),
      ),
    );
  }
}
