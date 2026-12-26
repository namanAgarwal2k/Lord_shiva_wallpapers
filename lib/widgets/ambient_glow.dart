import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

class AmbientGlow extends StatefulWidget {
  const AmbientGlow({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientGlow> createState() => _AmbientGlowState();
}

class _AmbientGlowState extends State<AmbientGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = 0.10 + (_controller.value * 0.10);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.35),
              radius: 1.15,
              colors: [
                SanctumColors.gold.withOpacity(t),
                SanctumColors.amoled,
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
