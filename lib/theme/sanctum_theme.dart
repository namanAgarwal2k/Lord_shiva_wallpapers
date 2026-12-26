import 'package:flutter/material.dart';

class SanctumColors {
  static const amoled = Color(0xFF050508);
  static const charcoal = Color(0xFF111218);
  static const gold = Color(0xFFD4AF37);
  static const ash = Color(0xFFA8AAB8);
  static const rudra = Color(0xFFE07A5F);
  static const ivory = Color(0xFFF4EFE4);
}

class SanctumTheme {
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
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: SanctumColors.amoled,
        foregroundColor: SanctumColors.ivory,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SanctumColors.charcoal,
        indicatorColor: gold.withOpacity(0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected ? gold : SanctumColors.ash,
            fontSize: 12,
            letterSpacing: 0.4,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SanctumColors.charcoal,
        selectedColor: gold.withOpacity(0.2),
        labelStyle: const TextStyle(color: SanctumColors.ivory),
        side: BorderSide(color: gold.withOpacity(0.35)),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: SanctumColors.ivory,
        displayColor: SanctumColors.ivory,
        fontFamily: 'Georgia',
      ),
    );
  }
}
