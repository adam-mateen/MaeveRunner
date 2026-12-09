import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../app/theme.dart';
import '../dream_house_logic.dart';

/// Paints the Dream House exterior: Day/Night sky, twinkling Christmas lights,
/// house facade, front door, and yard flowers/plants.
class ExteriorPainter extends CustomPainter {
  const ExteriorPainter({
    required this.house,
    required this.twinklePhase,
  });

  final DreamHouseState house;
  final double twinklePhase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outline = Paint()
      ..color = MaeveTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round;

    // 1. Sky
    final skyColors = house.isNight
        ? const [Color(0xFF161B33), Color(0xFF2E294E)]
        : const [Color(0xFF7EC8E3), Color(0xFFDFF6FF)];
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Offset.zero & size),
    );

    if (house.isNight) {
      final starPaint = Paint()..color = const Color(0xFFFFF3B0);
      for (final p in [
        Offset(w * 0.14, h * 0.14),
        Offset(w * 0.28, h * 0.08),
        Offset(w * 0.72, h * 0.12),
        Offset(w * 0.86, h * 0.20),
        Offset(w * 0.56, h * 0.07),
      ]) {
        canvas.drawCircle(p, 2.5, starPaint);
      }
      // Crescent moon
      canvas.drawCircle(
        Offset(w * 0.85, h * 0.14),
        w * 0.055,
        Paint()..color = const Color(0xFFFFE680),
      );
      canvas.drawCircle(
        Offset(w * 0.875, h * 0.125),
        w * 0.048,
        Paint()..color = const Color(0xFF1C203D),
      );
    } else {
      // Sun & soft clouds
      canvas.drawCircle(
        Offset(w * 0.85, h * 0.14),
        w * 0.06,
        Paint()..color = MaeveTheme.sunny,
      );
      final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.22, h * 0.15), width: 74, height: 28),
        cloudPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.62, h * 0.12), width: 62, height: 24),
        cloudPaint,
      );
    }

    // 2. Lawn & Stone Path
    final lawnRect = Rect.fromLTWH(0, h * 0.68, w, h * 0.32);
    canvas.drawRect(
      lawnRect,
      Paint()
        ..color = house.isNight
            ? const Color(0xFF2B5943)
            : const Color(0xFF7FD18B),
    );
    final pathRect = Path()
      ..moveTo(w * 0.44, h * 0.68)
      ..lineTo(w * 0.56, h * 0.68)
      ..lineTo(w * 0.62, h)
      ..lineTo(w * 0.38, h)
      ..close();
    canvas.drawPath(pathRect, Paint()..color = const Color(0xFFEBD9C0));

    // 3. House Body & Roof
    final houseRect = Rect.fromLTWH(w * 0.22, h * 0.34, w * 0.56, h * 0.36);
    canvas.drawRRect(
      RRect.fromRectAndRadius(houseRect, const Radius.circular(8)),
      Paint()..color = Color(house.sidingColorValue),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(houseRect, const Radius.circular(8)),
      outline,
    );

    final roof = Path()
      ..moveTo(w * 0.17, h * 0.36)
      ..lineTo(w * 0.50, h * 0.15)
      ..lineTo(w * 0.83, h * 0.36)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFFF7AA2));
    canvas.drawPath(roof, outline);

    // 4. Glowing Windows & Front Door
    final winColor =
        house.isNight ? const Color(0xFFFFE082) : const Color(0xFFBDE0FE);
    for (final wx in [w * 0.29, w * 0.61]) {
      final winRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(wx, h * 0.44, w * 0.10, h * 0.12),
        const Radius.circular(8),
      );
      canvas.drawRRect(winRect, Paint()..color = winColor);
      canvas.drawRRect(winRect, outline);
    }

    final doorRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.44, h * 0.46, w * 0.12, h * 0.24),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
    );
    canvas.drawRRect(doorRect, Paint()..color = const Color(0xFFFF6B6B));
    canvas.drawRRect(doorRect, outline);
    canvas.drawCircle(
      Offset(w * 0.535, h * 0.58),
      3.5,
      Paint()..color = MaeveTheme.sunny,
    );

    // 5. Twinkling Christmas Lights along roof eaves!
    if (house.christmasLightsOn) {
      _paintChristmasStrand(
        canvas,
        Offset(w * 0.18, h * 0.36),
        Offset(w * 0.50, h * 0.16),
        8,
      );
      _paintChristmasStrand(
        canvas,
        Offset(w * 0.50, h * 0.16),
        Offset(w * 0.82, h * 0.36),
        8,
      );
      _paintChristmasStrand(
        canvas,
        Offset(w * 0.22, h * 0.38),
        Offset(w * 0.78, h * 0.38),
        10,
      );
    }

    // 6. Yard Flowers & Bushes
    for (final item in house.exteriorItems) {
      _paintYardItem(canvas, size, item, outline);
    }
  }

  void _paintChristmasStrand(
    Canvas canvas,
    Offset start,
    Offset end,
    int count,
  ) {
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = const Color(0xFF2B4C3B)
        ..strokeWidth = 2.0,
    );

    final palette = switch (house.lightStyle) {
      ChristmasLightStyle.multicolor => const [
          Color(0xFFFF4D6D),
          Color(0xFFFFD166),
          Color(0xFF4ECDC4),
          Color(0xFF4D96FF),
        ],
      ChristmasLightStyle.warmWhite => const [Color(0xFFFFF3B0)],
      ChristmasLightStyle.pastelCandy => const [
          Color(0xFFFF9EBB),
          Color(0xFFA78BFA),
          Color(0xFF7CE8FF),
        ],
      ChristmasLightStyle.iceBlue => const [
          Color(0xFF93C5FD),
          Color(0xFFE0F2FE),
        ],
    };

    for (var i = 0; i < count; i++) {
      final t = (i + 0.5) / count;
      final pos = Offset.lerp(start, end, t)! + Offset(0, 4);
      final color = palette[i % palette.length];
      final pulse = 0.55 + 0.45 * math.sin(twinklePhase * math.pi * 2 + i * 0.9);
      if (house.isNight) {
        canvas.drawCircle(
          pos,
          9.0 * pulse,
          Paint()..color = color.withValues(alpha: 0.38 * pulse),
        );
      }
      canvas.drawCircle(pos, 4.2, Paint()..color = color.withValues(alpha: pulse));
    }
  }

  void _paintYardItem(
    Canvas canvas,
    Size size,
    PlacedDecorItem item,
    Paint outline,
  ) {
    final cx = item.x * size.width;
    final cy = item.y * size.height;
    // Pot/stem
    canvas.drawLine(
      Offset(cx, cy + 12),
      Offset(cx, cy - 6 - item.growthStage * 5),
      Paint()
        ..color = const Color(0xFF2D6A4F)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    final flowerColor = item.catalogId == 'sunflower'
        ? MaeveTheme.sunny
        : item.catalogId == 'rose'
            ? const Color(0xFFFF4D6D)
            : const Color(0xFFFF8FAB);
    final radius = 7.0 + item.growthStage * 3.0;
    final head = Offset(cx, cy - 8 - item.growthStage * 5);
    canvas.drawCircle(head, radius, Paint()..color = flowerColor);
    canvas.drawCircle(head, radius, outline);
    canvas.drawCircle(head, radius * 0.4, Paint()..color = const Color(0xFFFFF3B0));
  }

  @override
  bool shouldRepaint(covariant ExteriorPainter oldDelegate) =>
      oldDelegate.house != house || oldDelegate.twinklePhase != twinklePhase;
}

/// Paints the cozy interior bedroom: wall, window showing Day/Night + lights,
/// bed/bedding, rug, wall pictures, potted plants, toggleable lamp, and Pets' Corner.
class BedroomPainter extends CustomPainter {
  const BedroomPainter({
    required this.house,
    required this.twinklePhase,
  });

  final DreamHouseState house;
  final double twinklePhase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outline = Paint()
      ..color = MaeveTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round;

    // 1. Back Wall & Wood Floor
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.66),
      Paint()..color = Color(house.wallColorValue),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.64, w, h * 0.04),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.68, w, h * 0.32),
      Paint()..color = const Color(0xFFE6C29F),
    );

    // 2. Center Window showing live Day/Night sky
    final winRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.38, h * 0.14, w * 0.24, h * 0.30),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      winRect,
      Paint()
        ..color = house.isNight
            ? const Color(0xFF1E2448)
            : const Color(0xFFA8E0FF),
    );
    canvas.drawRRect(winRect, outline);
    canvas.drawLine(
      Offset(w * 0.50, h * 0.14),
      Offset(w * 0.50, h * 0.44),
      outline,
    );
    canvas.drawLine(
      Offset(w * 0.38, h * 0.29),
      Offset(w * 0.62, h * 0.29),
      outline,
    );
    if (house.christmasLightsOn) {
      for (var i = 0; i < 6; i++) {
        final lx = w * (0.40 + i * 0.04);
        final pulse = 0.5 + 0.5 * math.sin(twinklePhase * math.pi * 2 + i);
        canvas.drawCircle(
          Offset(lx, h * 0.16),
          3.2,
          Paint()..color = MaeveTheme.sunny.withValues(alpha: pulse),
        );
      }
    }

    // 3. Rugs (floor layer)
    for (final item in house.bedroomItems) {
      if (item.category == DecorCategory.rug) {
        final cx = item.x * w;
        final cy = item.y * h;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: w * 0.36, height: h * 0.12),
          Paint()..color = const Color(0xFFFFD6E0),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: w * 0.36, height: h * 0.12),
          outline,
        );
      }
    }

    // 4. Wall Pictures
    for (final item in house.bedroomItems) {
      if (item.category == DecorCategory.wallPicture) {
        final cx = item.x * w;
        final cy = item.y * h;
        final frame = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 52, height: 42),
          const Radius.circular(8),
        );
        canvas.drawRRect(frame, Paint()..color = Colors.white);
        canvas.drawRRect(frame, outline);
        final artColor = item.catalogId == 'pic_rainbow'
            ? MaeveTheme.secondary
            : item.catalogId == 'pic_star'
                ? MaeveTheme.sunny
                : const Color(0xFFFF7AA2);
        canvas.drawCircle(Offset(cx, cy), 11, Paint()..color = artColor);
      }
    }

    // 5. Cozy Bed (right-center) with distinct BedFrameId styles
    final bedRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.56, h * 0.50, w * 0.32, h * 0.22),
      const Radius.circular(14),
    );
    switch (house.bedFrame) {
      case BedFrameId.cloudFrame:
        for (final offset in [
          Offset(w * 0.80, h * 0.44),
          Offset(w * 0.85, h * 0.41),
          Offset(w * 0.87, h * 0.46),
        ]) {
          canvas.drawCircle(offset, 18, Paint()..color = Colors.white);
          canvas.drawCircle(offset, 18, outline);
        }
        canvas.drawCircle(Offset(w * 0.57, h * 0.53), 12, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(w * 0.57, h * 0.53), 12, outline);
      case BedFrameId.princessCanopy:
        final postPaint = Paint()..color = const Color(0xFFFFD166);
        final leftPost = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.56, h * 0.24, 8, h * 0.48),
          const Radius.circular(4),
        );
        final rightPost = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.86, h * 0.24, 8, h * 0.48),
          const Radius.circular(4),
        );
        canvas.drawRRect(leftPost, postPaint);
        canvas.drawRRect(leftPost, outline);
        canvas.drawRRect(rightPost, postPaint);
        canvas.drawRRect(rightPost, outline);
        final canopy = Path()
          ..moveTo(w * 0.55, h * 0.26)
          ..quadraticBezierTo(w * 0.72, h * 0.16, w * 0.89, h * 0.26)
          ..lineTo(w * 0.86, h * 0.33)
          ..quadraticBezierTo(w * 0.72, h * 0.26, w * 0.58, h * 0.33)
          ..close();
        canvas.drawPath(canopy, Paint()..color = const Color(0xFFFFB6D9));
        canvas.drawPath(canopy, outline);
      case BedFrameId.woodenSleigh:
        final headRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.78, h * 0.42, w * 0.10, h * 0.24),
          const Radius.circular(12),
        );
        final footRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.55, h * 0.48, w * 0.04, h * 0.22),
          const Radius.circular(8),
        );
        canvas.drawRRect(headRect, Paint()..color = const Color(0xFFC89B7B));
        canvas.drawRRect(headRect, outline);
        canvas.drawRRect(footRect, Paint()..color = const Color(0xFFC89B7B));
        canvas.drawRRect(footRect, outline);
    }
    // Blanket
    canvas.drawRRect(bedRect, Paint()..color = house.beddingTheme.color);
    canvas.drawRRect(bedRect, outline);
    // Pillow
    final pillow = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.72, h * 0.52, w * 0.12, h * 0.08),
      const Radius.circular(8),
    );
    canvas.drawRRect(pillow, Paint()..color = Colors.white);
    canvas.drawRRect(pillow, outline);

    // 6. Nightstand Lamp (next to bed)
    final lampBase = Offset(w * 0.91, h * 0.62);
    if (house.lampOn) {
      canvas.drawCircle(
        lampBase - const Offset(0, 14),
        34,
        Paint()..color = const Color(0xFFFFE680).withValues(alpha: 0.35),
      );
    }
    canvas.drawLine(
      lampBase,
      lampBase - const Offset(0, 14),
      outline,
    );
    final shade = Path()
      ..moveTo(lampBase.dx - 12, lampBase.dy - 10)
      ..lineTo(lampBase.dx + 12, lampBase.dy - 10)
      ..lineTo(lampBase.dx + 7, lampBase.dy - 24)
      ..lineTo(lampBase.dx - 7, lampBase.dy - 24)
      ..close();
    canvas.drawPath(
      shade,
      Paint()
        ..color = house.lampOn ? const Color(0xFFFFD166) : Colors.grey.shade300,
    );
    canvas.drawPath(shade, outline);

    // 7. Potted Plants
    for (final item in house.bedroomItems) {
      if (item.category == DecorCategory.pottedPlant) {
        final cx = item.x * w;
        final cy = item.y * h;
        final pot = Path()
          ..moveTo(cx - 12, cy)
          ..lineTo(cx + 12, cy)
          ..lineTo(cx + 9, cy + 16)
          ..lineTo(cx - 9, cy + 16)
          ..close();
        canvas.drawPath(pot, Paint()..color = const Color(0xFFE07A5F));
        canvas.drawPath(pot, outline);

        final leaves = 2 + item.growthStage;
        for (var i = 0; i < leaves; i++) {
          final angle = -math.pi / 2 + (i - (leaves - 1) / 2) * 0.45;
          final tip = Offset(
            cx + math.cos(angle) * (16 + item.growthStage * 4),
            cy + math.sin(angle) * (18 + item.growthStage * 4),
          );
          canvas.drawLine(
            Offset(cx, cy),
            tip,
            Paint()
              ..color = const Color(0xFF3D7A5A)
              ..strokeWidth = 4
              ..strokeCap = StrokeCap.round,
          );
          if (item.growthStage == 2) {
            canvas.drawCircle(tip, 4, Paint()..color = const Color(0xFFFF8FAB));
          }
        }
      }
    }

    // 8. Cozy Night Dimming when Night + Lamp Off
    if (house.isNight && !house.lampOn) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xFF161B33).withValues(alpha: 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(covariant BedroomPainter oldDelegate) =>
      oldDelegate.house != house || oldDelegate.twinklePhase != twinklePhase;
}
