import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class LiveDarshan extends StatefulWidget {
  const LiveDarshan({
    super.key,
    required this.url,
    this.parallax = Offset.zero,
    this.compact = false,
  });

  final String url;
  final Offset parallax;
  final bool compact;

  @override
  State<LiveDarshan> createState() => _LiveDarshanState();
}

class _LiveDarshanState extends State<LiveDarshan>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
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
        final t = _controller.value;
        final drift = math.sin(t * math.pi * 2);
        final ken = 1.06 + (widget.compact ? 0.02 : 0.04) * (0.5 + 0.5 * drift);
        return Stack(
          fit: StackFit.expand,
          children: [
            Transform.translate(
              offset: Offset(
                widget.parallax.dx * (widget.compact ? 8 : 16) + drift * 6,
                widget.parallax.dy * (widget.compact ? 8 : 16) +
                    math.cos(t * math.pi * 2) * 5,
              ),
              child: Transform.scale(
                scale: ken,
                child: WallpaperArtImage(url: widget.url),
              ),
            ),
            IgnorePointer(
              child: CustomPaint(
                painter: _LiveAuraPainter(
                  progress: t,
                  compact: widget.compact,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LiveAuraPainter extends CustomPainter {
  _LiveAuraPainter({required this.progress, required this.compact});

  final double progress;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final breath = 0.5 + 0.5 * math.sin(progress * math.pi * 2);
    final aura = Paint()
      ..shader = RadialGradient(
        colors: [
          SanctumColors.gold.withOpacity(0.10 + breath * 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.5, size.height * 0.38),
        radius: size.shortestSide * (0.42 + breath * 0.08),
      ));
    canvas.drawRect(Offset.zero & size, aura);

    final ray = Paint()
      ..color = SanctumColors.gold.withOpacity(0.08 + breath * 0.08)
      ..strokeWidth = compact ? 1.2 : 2
      ..style = PaintingStyle.stroke;
    final origin = Offset(size.width * 0.5, size.height * 0.22);
    for (var i = 0; i < 7; i++) {
      final angle = -math.pi / 2 + (i - 3) * 0.18 + progress * 0.4;
      canvas.drawLine(
        origin,
        origin + Offset(math.cos(angle), math.sin(angle)) * size.height,
        ray,
      );
    }

    final count = compact ? 10 : 22;
    for (var i = 0; i < count; i++) {
      final seed = i * 37.0;
      final x = ((seed * 13) % 100) / 100 * size.width;
      final y = (((seed * 7) + progress * size.height * (0.18 + (i % 5) * 0.03)) %
              size.height);
      final r = compact ? 1.3 : 2.1 + (i % 3) * 0.4;
      final paint = Paint()
        ..color = SanctumColors.gold.withOpacity(0.28 + 0.35 * ((i + progress) % 1));
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LiveAuraPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.compact != compact;
  }
}
