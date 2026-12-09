import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Pure-Flutter confetti burst overlay for victory celebrations.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  static const List<Color> _palette = [
    MaeveTheme.primary,
    MaeveTheme.secondary,
    MaeveTheme.sunny,
    MaeveTheme.purple,
    MaeveTheme.blue,
    Color(0xFFE84393),
  ];

  @override
  void initState() {
    super.initState();
    final rng = Random(77);
    _particles = List.generate(48, (i) {
      return _ConfettiParticle(
        x: rng.nextDouble(),
        startY: -0.05 - rng.nextDouble() * 0.25,
        speedY: 0.55 + rng.nextDouble() * 0.75,
        driftX: (rng.nextDouble() - 0.5) * 0.25,
        size: 7 + rng.nextDouble() * 7,
        rotationSpeed: (rng.nextDouble() - 0.5) * 8,
        color: _palette[i % _palette.length],
        isCircle: i % 3 == 0,
      );
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              particles: _particles,
              progress: _controller.value,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.x,
    required this.startY,
    required this.speedY,
    required this.driftX,
    required this.size,
    required this.rotationSpeed,
    required this.color,
    required this.isCircle,
  });

  final double x;
  final double startY;
  final double speedY;
  final double driftX;
  final double size;
  final double rotationSpeed;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.particles, required this.progress});

  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    for (final p in particles) {
      final px = (p.x + p.driftX * progress) * size.width;
      final py = (p.startY + p.speedY * progress) * size.height;
      if (py < -20 || py > size.height + 20) continue;

      final paint = Paint()..color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rotationSpeed * progress);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
