import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/theme.dart';
import '../../features/pet/pet_logic.dart';

/// Vector Pet renderer shared between Pet Nest and Dream House's Pets' Corner.
class PetView extends StatelessWidget {
  const PetView({super.key, required this.pet});

  final PetState pet;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PetPainter(pet: pet));
  }
}

class _PetPainter extends CustomPainter {
  const _PetPainter({required this.pet});

  final PetState pet;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(size.width, size.height) * 0.34;
    final outline = Paint()
      ..color = MaeveTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeJoin = StrokeJoin.round;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + r * 1.05),
        width: r * 1.5,
        height: r * 0.32,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    if (pet.stage == PetStage.egg) {
      _paintEgg(canvas, Offset(cx, cy), r, outline);
      return;
    }

    final bodyColor = _speciesColor(pet.species);
    final stageScale = switch (pet.stage) {
      PetStage.egg => 0.8,
      PetStage.baby => 0.78,
      PetStage.child => 0.90,
      PetStage.teen => 0.96,
      PetStage.adult => 1.05,
    };
    final br = r * stageScale;

    // Ears / Wings / Horn by species
    _paintSpeciesTraits(canvas, Offset(cx, cy), br, bodyColor, outline);

    // Chubby body
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, cy + br * 0.08),
      width: br * 1.85,
      height: br * 1.72,
    );
    canvas.drawOval(bodyRect, Paint()..color = bodyColor);
    canvas.drawOval(bodyRect, outline);

    // Cream belly patch
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + br * 0.36),
        width: br * 1.1,
        height: br * 0.85,
      ),
      Paint()..color = const Color(0xFFFFFDF7),
    );

    // Face expression (sleeping, sick/sad, or happy)
    _paintExpression(canvas, Offset(cx, cy - br * 0.06), br, outline);

    // Radiant Crown if high care quality Adult
    if (pet.isRadiant && pet.stage == PetStage.adult) {
      final crown = Path()
        ..moveTo(cx - br * 0.32, cy - br * 0.78)
        ..lineTo(cx - br * 0.24, cy - br * 1.06)
        ..lineTo(cx, cy - br * 0.92)
        ..lineTo(cx + br * 0.24, cy - br * 1.06)
        ..lineTo(cx + br * 0.32, cy - br * 0.78)
        ..close();
      canvas.drawPath(crown, Paint()..color = MaeveTheme.sunny);
      canvas.drawPath(crown, outline);
    }
  }

  void _paintEgg(Canvas canvas, Offset center, double r, Paint outline) {
    final glowColor = pet.eggWarmth < 30
        ? const Color(0xFF93C5FD)
        : (pet.eggWarmth < 70
            ? const Color(0xFFFF9EBB)
            : MaeveTheme.sunny);
    canvas.drawCircle(
      center,
      r * 1.25,
      Paint()..color = glowColor.withValues(alpha: 0.28),
    );
    final eggRect = Rect.fromCenter(
      center: center,
      width: r * 1.5,
      height: r * 1.9,
    );
    canvas.drawOval(eggRect, Paint()..color = const Color(0xFFFFFDF7));
    canvas.drawOval(eggRect, outline);

    // Pastel spots
    canvas.drawCircle(
      center + Offset(-r * 0.28, -r * 0.22),
      r * 0.16,
      Paint()..color = glowColor,
    );
    canvas.drawCircle(
      center + Offset(r * 0.24, r * 0.26),
      r * 0.20,
      Paint()..color = const Color(0xFFA78BFA),
    );
  }

  Color _speciesColor(PetSpecies s) => switch (s) {
        PetSpecies.starlightPuff => const Color(0xFFFFB5D8),
        PetSpecies.scholarOwl => const Color(0xFFA78BFA),
        PetSpecies.cozyCat => const Color(0xFFFDE68A),
        PetSpecies.blossomBunny => const Color(0xFFFF9EBB),
        PetSpecies.cloudDragon => const Color(0xFF7CE8FF),
        PetSpecies.blossomUnicorn => const Color(0xFFFBCFE8),
        PetSpecies.moonButterfly => const Color(0xFFC4B5FD),
        PetSpecies.glamKitty => const Color(0xFFFF6B9D),
        PetSpecies.berryBear => const Color(0xFFD99B66),
        PetSpecies.mysteryEgg => Colors.white,
      };

  void _paintSpeciesTraits(
    Canvas canvas,
    Offset center,
    double br,
    Color bodyColor,
    Paint outline,
  ) {
    // Ears for most critters
    for (final side in [-1, 1]) {
      final isBunny = pet.species == PetSpecies.blossomBunny;
      final earH = isBunny ? br * 0.95 : br * 0.45;
      final earRect = Rect.fromCenter(
        center: Offset(center.dx + side * br * 0.56, center.dy - br * 0.72),
        width: br * 0.38,
        height: earH,
      );
      canvas.drawOval(earRect, Paint()..color = bodyColor);
      canvas.drawOval(earRect, outline);
    }

    // Unicorn horn
    if (pet.species == PetSpecies.blossomUnicorn) {
      final horn = Path()
        ..moveTo(center.dx - br * 0.14, center.dy - br * 0.70)
        ..lineTo(center.dx, center.dy - br * 1.15)
        ..lineTo(center.dx + br * 0.14, center.dy - br * 0.70)
        ..close();
      canvas.drawPath(horn, Paint()..color = MaeveTheme.sunny);
      canvas.drawPath(horn, outline);
    }
  }

  void _paintExpression(
    Canvas canvas,
    Offset center,
    double br,
    Paint outline,
  ) {
    final eyeOffset = br * 0.34;
    if (pet.isSleeping) {
      for (final side in [-1, 1]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(center.dx + side * eyeOffset, center.dy),
            width: br * 0.24,
            height: br * 0.14,
          ),
          0,
          math.pi,
          false,
          outline,
        );
      }
      return;
    }

    // Eyes
    for (final side in [-1, 1]) {
      final ex = center.dx + side * eyeOffset;
      canvas.drawCircle(
        Offset(ex, center.dy),
        br * 0.13,
        Paint()..color = MaeveTheme.ink,
      );
      canvas.drawCircle(
        Offset(ex - br * 0.04, center.dy - br * 0.04),
        br * 0.045,
        Paint()..color = Colors.white,
      );
    }

    // Cheeks
    final cheekColor = pet.isSick
        ? const Color(0xFF93C5FD).withValues(alpha: 0.5)
        : const Color(0xFFFF6B8B).withValues(alpha: 0.4);
    for (final side in [-1, 1]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx + side * br * 0.52, center.dy + br * 0.16),
          width: br * 0.22,
          height: br * 0.12,
        ),
        Paint()..color = cheekColor,
      );
    }

    // Mouth: happy smile vs sad frown
    final mouthRect = Rect.fromCenter(
      center: Offset(
        center.dx,
        center.dy + (pet.isHappy ? br * 0.16 : br * 0.26),
      ),
      width: br * 0.26,
      height: br * 0.16,
    );
    canvas.drawArc(
      mouthRect,
      pet.isHappy ? 0.15 : math.pi + 0.2,
      math.pi - 0.35,
      false,
      outline,
    );
  }

  @override
  bool shouldRepaint(covariant _PetPainter oldDelegate) =>
      oldDelegate.pet != pet;
}
