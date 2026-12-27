import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/ambient_glow.dart';

class SanctumSurface extends StatelessWidget {
  const SanctumSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AmbientGlow(child: child);
  }
}

class SanctumCard extends StatelessWidget {
  const SanctumCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: SanctumTheme.cardDecoration(radius: radius).copyWith(
        border: Border.all(color: SanctumColors.gold.withOpacity(0.28), width: 1),
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
  }
}
