import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/theme.dart';
import '../../features/avatar/avatar_models.dart';

enum AvatarPose { standing, walking, sitting, sleeping }

/// Layered vector Avatar renderer shared across Home Hub, Dream House, Hair Salon, and Fashion Studio.
class AvatarView extends StatelessWidget {
  const AvatarView({
    super.key,
    required this.config,
    this.pose = AvatarPose.standing,
    this.walkPhase = 0.0,
    this.isBlinking = false,
    this.facingLeft = false,
    this.headOnly = false,
  });

  final AvatarConfig config;
  final AvatarPose pose;
  final double walkPhase;
  final bool isBlinking;
  final bool facingLeft;
  final bool headOnly;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: AvatarPainter(
        config: config,
        pose: pose,
        walkPhase: walkPhase,
        isBlinking: isBlinking,
        facingLeft: facingLeft,
        headOnly: headOnly,
      ),
    );
  }
}

class AvatarPainter extends CustomPainter {
  AvatarPainter({
    required this.config,
    this.pose = AvatarPose.standing,
    this.walkPhase = 0.0,
    this.isBlinking = false,
    this.facingLeft = false,
    this.headOnly = false,
  });

  final AvatarConfig config;
  final AvatarPose pose;
  final double walkPhase;
  final bool isBlinking;
  final bool facingLeft;
  final bool headOnly;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (headOnly) {
      final scale = math.min(size.width / 130, size.height / 130);
      canvas.translate(size.width / 2 - 100 * scale, size.height / 2 - 86 * scale);
      canvas.scale(scale, scale);
    } else {
      final scale = math.min(size.width / 200, size.height / 300);
      canvas.translate(
        (size.width - 200 * scale) / 2,
        (size.height - 300 * scale) / 2,
      );
      canvas.scale(scale, scale);
    }

    if (facingLeft) {
      canvas.translate(200, 0);
      canvas.scale(-1, 1);
    }

    final skin = config.skinColor;
    final outline = Paint()
      ..color = MaeveTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final hairColor = Color(config.hair.primaryColorValue);
    final hairHighlight = config.hair.highlightColorValue != null
        ? Color(config.hair.highlightColorValue!)
        : HSLColor.fromColor(hairColor)
            .withLightness(
              (HSLColor.fromColor(hairColor).lightness + 0.12).clamp(0.0, 1.0),
            )
            .toColor();

    if (!headOnly) {
      // 1. Ground Shadow
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(100, 286), width: 74, height: 14),
        Paint()..color = Colors.black.withValues(alpha: 0.12),
      );
    }

    // 2. Back Hair
    _paintBackHair(canvas, hairColor, hairHighlight, outline);

    if (!headOnly) {
      // 3. Legs & Shoes
      _paintLegsAndShoes(canvas, skin, outline);
      // 4. Shirt (custom cut + pattern + decal)
      _paintShirt(canvas, skin, outline);
      // 5. Necklace
      _paintNecklace(canvas);
    }

    // 6. Head & Ears
    canvas.drawCircle(const Offset(63, 96), 9, Paint()..color = skin);
    canvas.drawCircle(const Offset(63, 96), 9, outline);
    canvas.drawCircle(const Offset(137, 96), 9, Paint()..color = skin);
    canvas.drawCircle(const Offset(137, 96), 9, outline);

    final headRect = Rect.fromCenter(
      center: const Offset(100, 90),
      width: 76,
      height: 74,
    );
    canvas.drawOval(headRect, Paint()..color = skin);
    canvas.drawOval(headRect, outline);

    // 7. Earrings
    _paintEarrings(canvas);

    // 8. Face (Eyes, Blush, Smile)
    _paintFace(canvas);

    // 9. Front Hair & Bangs
    _paintFrontHair(canvas, hairColor, outline);

    // 10. Headwear
    _paintHeadwear(canvas, outline);

    canvas.restore();
  }

  void _paintBackHair(
    Canvas canvas,
    Color base,
    Color highlight,
    Paint outline,
  ) {
    final len = config.hair.lengthFactor;
    final curl = config.hair.curliness;
    final backBottom = 105 + len * 110;
    final halfW = 42 + math.max(0.0, curl) * 10;

    final path = Path()
      ..moveTo(100 - halfW, 82)
      ..quadraticBezierTo(100 - halfW - 6, (82 + backBottom) / 2, 100 - halfW + 6, backBottom)
      ..quadraticBezierTo(100, backBottom + (curl > 0.3 ? 12 : 4), 100 + halfW - 6, backBottom)
      ..quadraticBezierTo(100 + halfW + 6, (82 + backBottom) / 2, 100 + halfW, 82)
      ..close();

    final grad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [base, highlight],
    );
    canvas.drawPath(
      path,
      Paint()..shader = grad.createShader(Rect.fromLTWH(50, 75, 100, backBottom)),
    );
    canvas.drawPath(path, outline);

    if (config.hair.hasSparkle) {
      final sparkPaint = Paint()..color = MaeveTheme.sunny;
      canvas.drawCircle(Offset(68, 125 + len * 35), 3.2, sparkPaint);
      canvas.drawCircle(Offset(132, 130 + len * 30), 2.8, sparkPaint);
    }
  }

  void _paintLegsAndShoes(Canvas canvas, Color skin, Paint outline) {
    final swing = pose == AvatarPose.walking ? math.sin(walkPhase) * 8 : 0.0;
    final bendY = pose == AvatarPose.sitting ? -14.0 : 0.0;
    final legColor = config.bottomStyle == BottomStyle.leggings
        ? Color(config.bottomColorValue)
        : skin;

    for (final side in [-1, 1]) {
      final x = 100 + side * 16.0;
      final dx = side * swing;
      final legRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 7 + dx * 0.4, 212, 14, 58 + bendY),
        const Radius.circular(7),
      );
      canvas.drawRRect(legRect, Paint()..color = legColor);
      canvas.drawRRect(legRect, outline);

      final shoeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 9 + dx * 0.4, 266 + bendY, 20, 14),
        const Radius.circular(7),
      );
      canvas.drawRRect(shoeRect, Paint()..color = const Color(0xFFFF8FAB));
      canvas.drawRRect(shoeRect, outline);
    }

    // Bottoms (skirt/shorts/leggings waist)
    final bottomColor = Color(config.bottomColorValue);
    if (config.bottomStyle == BottomStyle.skirt) {
      final skirt = Path()
        ..moveTo(76, 190)
        ..lineTo(124, 190)
        ..lineTo(136, 224)
        ..quadraticBezierTo(100, 230, 64, 224)
        ..close();
      canvas.drawPath(skirt, Paint()..color = bottomColor);
      canvas.drawPath(skirt, outline);
    } else {
      final shorts = RRect.fromRectAndRadius(
        const Rect.fromLTWH(74, 190, 52, 28),
        const Radius.circular(10),
      );
      canvas.drawRRect(shorts, Paint()..color = bottomColor);
      canvas.drawRRect(shorts, outline);
    }
  }

  void _paintShirt(Canvas canvas, Color skin, Paint outline) {
    final shirt = config.shirt;
    final base = Color(shirt.baseColorValue);
    final accent = Color(shirt.accentColorValue);
    final isCrop = shirt.cut == ShirtCut.cropTop;
    final isLong = shirt.cut == ShirtCut.longSleeve;
    final isV = shirt.cut == ShirtCut.vNeck;

    final torsoBottom = isCrop ? 182.0 : 196.0;
    final sleeveEndY = isLong ? 196.0 : 162.0;

    // Arms (skin below sleeves)
    for (final side in [-1, 1]) {
      final armX = side < 0 ? 58.0 : 128.0;
      final armRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(armX, 136, 14, 58),
        const Radius.circular(7),
      );
      canvas.drawRRect(armRect, Paint()..color = skin);
      canvas.drawRRect(armRect, outline);
    }

    final shirtPath = Path()
      ..moveTo(74, 130)
      ..lineTo(54, sleeveEndY)
      ..lineTo(72, sleeveEndY + 4)
      ..lineTo(75, torsoBottom)
      ..lineTo(125, torsoBottom)
      ..lineTo(128, sleeveEndY + 4)
      ..lineTo(146, sleeveEndY)
      ..lineTo(126, 130);
    if (isV) {
      shirtPath
        ..lineTo(110, 130)
        ..lineTo(100, 150)
        ..lineTo(90, 130);
    } else {
      shirtPath.quadraticBezierTo(100, 140, 88, 130);
    }
    shirtPath.close();

    canvas.save();
    canvas.clipPath(shirtPath);
    if (shirt.pattern == ShirtPattern.ombre) {
      canvas.drawRect(
        const Rect.fromLTWH(50, 126, 100, 80),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [base, accent],
          ).createShader(const Rect.fromLTWH(50, 126, 100, 80)),
      );
    } else {
      canvas.drawRect(const Rect.fromLTWH(50, 126, 100, 80), Paint()..color = base);
      _paintShirtPattern(canvas, shirt.pattern, accent);
    }
    canvas.restore();
    canvas.drawPath(shirtPath, outline);

    // Decal
    if (shirt.decal != ShirtDecal.none) {
      _paintDecal(canvas, shirt.decal, Offset(100, isCrop ? 164 : 168), accent);
    }
  }

  void _paintShirtPattern(Canvas canvas, ShirtPattern pattern, Color accent) {
    final p = Paint()..color = accent.withValues(alpha: 0.85);
    switch (pattern) {
      case ShirtPattern.solid:
      case ShirtPattern.ombre:
        break;
      case ShirtPattern.stripes:
        for (double y = 134; y < 200; y += 12) {
          canvas.drawRect(Rect.fromLTWH(50, y, 100, 5), p);
        }
      case ShirtPattern.polkaDots:
        for (double y = 136; y < 198; y += 14) {
          for (double x = 58; x < 146; x += 14) {
            canvas.drawCircle(Offset(x + ((y ~/ 14).isOdd ? 6 : 0), y), 3.2, p);
          }
        }
      case ShirtPattern.hearts:
        for (double y = 140; y < 196; y += 18) {
          for (double x = 64; x < 140; x += 18) {
            final heart = Path()
              ..moveTo(x, y + 4)
              ..cubicTo(x - 6, y - 2, x - 5, y - 8, x, y - 3)
              ..cubicTo(x + 5, y - 8, x + 6, y - 2, x, y + 4);
            canvas.drawPath(heart, p);
          }
        }
      case ShirtPattern.stars:
        for (double y = 142; y < 196; y += 18) {
          for (double x = 64; x < 140; x += 18) {
            final star = Path();
            for (var i = 0; i < 10; i++) {
              final r = i.isEven ? 5.0 : 2.3;
              final angle = -math.pi / 2 + i * math.pi / 5;
              final px = x + math.cos(angle) * r;
              final py = y + math.sin(angle) * r;
              if (i == 0) {
                star.moveTo(px, py);
              } else {
                star.lineTo(px, py);
              }
            }
            star.close();
            canvas.drawPath(star, p);
          }
        }
      case ShirtPattern.tieDye:
        canvas.drawCircle(
          const Offset(86, 158),
          22,
          Paint()..color = accent.withValues(alpha: 0.55),
        );
        canvas.drawCircle(
          const Offset(116, 174),
          20,
          Paint()..color = MaeveTheme.secondary.withValues(alpha: 0.5),
        );
    }
  }

  void _paintDecal(
    Canvas canvas,
    ShirtDecal decal,
    Offset center,
    Color accent,
  ) {
    canvas.drawCircle(center, 11, Paint()..color = Colors.white.withValues(alpha: 0.9));
    final icon = switch (decal) {
      ShirtDecal.star => Icons.star_rounded,
      ShirtDecal.heart => Icons.favorite_rounded,
      ShirtDecal.butterfly => Icons.flutter_dash_rounded,
      ShirtDecal.crown => Icons.workspace_premium_rounded,
      ShirtDecal.none => Icons.star_rounded,
    };
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 16,
          fontFamily: icon.fontFamily,
          color: accent,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _paintNecklace(Canvas canvas) {
    switch (config.necklace) {
      case NecklaceStyle.none:
        break;
      case NecklaceStyle.pearlStrand:
        for (var i = -3; i <= 3; i++) {
          canvas.drawCircle(
            Offset(100 + i * 5.0, 134 - (i.abs() * 1.2)),
            2.4,
            Paint()..color = Colors.white,
          );
        }
      case NecklaceStyle.heartPendant:
        canvas.drawLine(
          const Offset(88, 128),
          const Offset(100, 140),
          Paint()
            ..color = MaeveTheme.sunny
            ..strokeWidth = 2,
        );
        canvas.drawLine(
          const Offset(112, 128),
          const Offset(100, 140),
          Paint()
            ..color = MaeveTheme.sunny
            ..strokeWidth = 2,
        );
        canvas.drawCircle(
          const Offset(100, 142),
          4.2,
          Paint()..color = const Color(0xFFFF5D8F),
        );
      case NecklaceStyle.rainbowChoker:
        canvas.drawLine(
          const Offset(86, 130),
          const Offset(114, 130),
          Paint()
            ..color = MaeveTheme.purple
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  void _paintEarrings(Canvas canvas) {
    if (config.earring == EarringStyle.none) return;
    final color = switch (config.earring) {
      EarringStyle.pearlStuds => Colors.white,
      EarringStyle.heartStuds => const Color(0xFFFF5D8F),
      EarringStyle.starDrops => MaeveTheme.sunny,
      EarringStyle.none => Colors.transparent,
    };
    final r = config.earring == EarringStyle.starDrops ? 4.2 : 3.2;
    canvas.drawCircle(const Offset(62, 103), r, Paint()..color = color);
    canvas.drawCircle(const Offset(138, 103), r, Paint()..color = color);
  }

  void _paintFace(Canvas canvas) {
    // Rosy cheeks
    final blush = Paint()
      ..color = const Color(0xFFFF8FAB).withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(76, 101), width: 12, height: 7),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(124, 101), width: 12, height: 7),
      blush,
    );

    // Eyes
    if (isBlinking || pose == AvatarPose.sleeping) {
      final lidPaint = Paint()
        ..color = MaeveTheme.ink
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(84, 90), width: 12, height: 8),
        0,
        math.pi,
        false,
        lidPaint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(116, 90), width: 12, height: 8),
        0,
        math.pi,
        false,
        lidPaint,
      );
    } else {
      for (final cx in [84.0, 116.0]) {
        canvas.drawCircle(Offset(cx, 88), 6.5, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(cx, 88), 4.6, Paint()..color = config.eyeColor);
        canvas.drawCircle(
          Offset(cx - 1.5, 86.5),
          1.7,
          Paint()..color = Colors.white,
        );
      }
    }

    // Smile
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(100, 104), width: 18, height: 10),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = MaeveTheme.ink
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintFrontHair(Canvas canvas, Color base, Paint outline) {
    final bangs = Path()
      ..moveTo(60, 80)
      ..quadraticBezierTo(64, 46, 100, 46)
      ..quadraticBezierTo(136, 46, 140, 80)
      ..quadraticBezierTo(122, 66, 100, 72)
      ..quadraticBezierTo(78, 66, 60, 80)
      ..close();
    canvas.drawPath(bangs, Paint()..color = base);
    canvas.drawPath(bangs, outline);
  }

  void _paintHeadwear(Canvas canvas, Paint outline) {
    switch (config.headwear) {
      case HeadwearStyle.none:
        break;
      case HeadwearStyle.pinkBow:
        final bowPaint = Paint()..color = const Color(0xFFFF5D8F);
        final left = Path()
          ..moveTo(100, 50)
          ..lineTo(78, 40)
          ..lineTo(80, 56)
          ..close();
        final right = Path()
          ..moveTo(100, 50)
          ..lineTo(122, 40)
          ..lineTo(120, 56)
          ..close();
        canvas.drawPath(left, bowPaint);
        canvas.drawPath(right, bowPaint);
        canvas.drawPath(left, outline);
        canvas.drawPath(right, outline);
        canvas.drawCircle(const Offset(100, 49), 5, bowPaint);
      case HeadwearStyle.princessTiara:
        final crown = Path()
          ..moveTo(80, 52)
          ..lineTo(84, 34)
          ..lineTo(94, 44)
          ..lineTo(100, 30)
          ..lineTo(106, 44)
          ..lineTo(116, 34)
          ..lineTo(120, 52)
          ..close();
        canvas.drawPath(crown, Paint()..color = MaeveTheme.sunny);
        canvas.drawPath(crown, outline);
      case HeadwearStyle.flowerCrown:
        for (final x in [78.0, 92.0, 108.0, 122.0]) {
          canvas.drawCircle(
            Offset(x, 52),
            5.5,
            Paint()..color = const Color(0xFFFF8FAB),
          );
          canvas.drawCircle(Offset(x, 52), 2.2, Paint()..color = MaeveTheme.sunny);
        }
      case HeadwearStyle.catEars:
        for (final side in [-1, 1]) {
          final ear = Path()
            ..moveTo(100 + side * 20, 54)
            ..lineTo(100 + side * 32, 30)
            ..lineTo(100 + side * 38, 56)
            ..close();
          canvas.drawPath(ear, Paint()..color = const Color(0xFFFF8FAB));
          canvas.drawPath(ear, outline);
        }
    }
  }

  @override
  bool shouldRepaint(covariant AvatarPainter oldDelegate) =>
      oldDelegate.config != config ||
      oldDelegate.pose != pose ||
      oldDelegate.walkPhase != walkPhase ||
      oldDelegate.isBlinking != isBlinking ||
      oldDelegate.facingLeft != facingLeft ||
      oldDelegate.headOnly != headOnly;
}
