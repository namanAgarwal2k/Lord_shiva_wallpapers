import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';

class SanctumShimmer extends StatefulWidget {
  const SanctumShimmer({super.key});

  @override
  State<SanctumShimmer> createState() => _SanctumShimmerState();
}

class _SanctumShimmerState extends State<SanctumShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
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
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          children: [
            _bone(height: 28, width: 180),
            const SizedBox(height: 18),
            _bone(height: 148),
            const SizedBox(height: 18),
            _bone(height: 220),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: _bone(height: 210)),
                const SizedBox(width: 12),
                Expanded(child: _bone(height: 210)),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _bone({required double height, double? width}) {
    final t = _controller.value;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment(-1 + 2 * t, 0),
          end: Alignment(1 + 2 * t, 0),
          colors: const [
            SanctumColors.charcoal,
            Color(0xFF1C1D26),
            SanctumColors.charcoal,
          ],
        ),
      ),
    );
  }
}
