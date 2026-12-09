import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/theme.dart';
import '../../features/pet/pet_logic.dart';

/// Shared Pet renderer using species illustrations, stage scaling, and care overlays.
class PetView extends StatelessWidget {
  const PetView({super.key, required this.pet});

  final PetState pet;

  static String? assetForSpecies(PetSpecies species) => switch (species) {
        PetSpecies.mysteryEgg => null,
        PetSpecies.starlightPuff => 'assets/images/pets/starlight_puff.png',
        PetSpecies.scholarOwl => 'assets/images/pets/scholar_owl.png',
        PetSpecies.cozyCat => 'assets/images/pets/cozy_cat.png',
        PetSpecies.blossomBunny => 'assets/images/pets/blossom_bunny.png',
        PetSpecies.cloudDragon => 'assets/images/pets/cloud_dragon.png',
        PetSpecies.blossomUnicorn => 'assets/images/pets/blossom_unicorn.png',
        PetSpecies.moonButterfly => 'assets/images/pets/moon_butterfly.png',
        PetSpecies.glamKitty => 'assets/images/pets/glam_kitty.png',
        PetSpecies.berryBear => 'assets/images/pets/berry_bear.png',
      };

  static Color auraColorForSpecies(PetSpecies s) => switch (s) {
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

  @override
  Widget build(BuildContext context) {
    if (pet.stage == PetStage.egg) {
      return CustomPaint(painter: _EggPainter(warmth: pet.eggWarmth));
    }

    final asset = assetForSpecies(pet.species);
    final aura = auraColorForSpecies(pet.species);
    final scale = switch (pet.stage) {
      PetStage.egg => 0.75,
      PetStage.baby => 0.70,
      PetStage.child => 0.84,
      PetStage.teen => 0.94,
      PetStage.adult => 1.0,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, constraints.maxHeight);
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.82 * scale,
              height: size * 0.82 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: aura.withValues(alpha: pet.isSleeping ? 0.16 : 0.28),
                border: pet.isRadiant && pet.stage == PetStage.adult
                    ? Border.all(color: MaeveTheme.sunny, width: 3)
                    : null,
              ),
            ),
            Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: pet.isSleeping ? 0.78 : 1.0,
                child: asset != null
                    ? Image.asset(
                        asset,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.pets_rounded,
                          size: size * 0.5,
                          color: aura,
                        ),
                      )
                    : Icon(Icons.pets_rounded, size: size * 0.5, color: aura),
              ),
            ),
            if (pet.isRadiant && pet.stage == PetStage.adult)
              Positioned(
                top: 0,
                child: Icon(
                  Icons.workspace_premium_rounded,
                  color: MaeveTheme.sunny,
                  size: (size * 0.22).clamp(16.0, 36.0),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EggPainter extends CustomPainter {
  const _EggPainter({required this.warmth});

  final int warmth;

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

    final glowColor = warmth < 30
        ? const Color(0xFF93C5FD)
        : (warmth < 70 ? const Color(0xFFFF9EBB) : MaeveTheme.sunny);
    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.25,
      Paint()..color = glowColor.withValues(alpha: 0.28),
    );
    final eggRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: r * 1.5,
      height: r * 1.9,
    );
    canvas.drawOval(eggRect, Paint()..color = const Color(0xFFFFFDF7));
    canvas.drawOval(eggRect, outline);

    canvas.drawCircle(
      Offset(cx - r * 0.28, cy - r * 0.22),
      r * 0.16,
      Paint()..color = glowColor,
    );
    canvas.drawCircle(
      Offset(cx + r * 0.24, cy + r * 0.26),
      r * 0.20,
      Paint()..color = const Color(0xFFA78BFA),
    );
  }

  @override
  bool shouldRepaint(covariant _EggPainter oldDelegate) =>
      oldDelegate.warmth != warmth;
}
