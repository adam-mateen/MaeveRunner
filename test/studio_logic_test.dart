import 'package:flutter_test/flutter_test.dart';
import 'package:maeve_runner/features/avatar/avatar_models.dart';
import 'package:maeve_runner/features/fashion_studio/fashion_logic.dart';
import 'package:maeve_runner/features/hair_salon/hair_salon_logic.dart';

void main() {
  group('FashionLogic', () {
    test('matchesChallenge validates cut, pattern, and decal', () {
      const challenge = FashionChallenge(
        title: 'Polka-Dot Crop Top',
        requiredCut: ShirtCut.cropTop,
        requiredPattern: ShirtPattern.polkaDots,
        requiredDecal: ShirtDecal.heart,
      );
      const valid = ShirtDesign(
        id: '1',
        name: 'Test',
        cut: ShirtCut.cropTop,
        pattern: ShirtPattern.polkaDots,
        decal: ShirtDecal.heart,
      );
      expect(FashionLogic.matchesChallenge(valid, challenge), isTrue);
      expect(
        FashionLogic.matchesChallenge(
          valid.copyWith(cut: ShirtCut.longSleeve),
          challenge,
        ),
        isFalse,
      );
    });

    test('saveAndWearShirt equips shirt and stores in wardrobe', () {
      const avatar = AvatarConfig();
      const shirt = ShirtDesign(
        id: 'custom',
        name: 'V-Neck',
        cut: ShirtCut.vNeck,
        pattern: ShirtPattern.tieDye,
      );
      final updated = FashionLogic.saveAndWearShirt(avatar, shirt);
      expect(updated.shirt.cut, ShirtCut.vNeck);
      expect(updated.shirt.pattern, ShirtPattern.tieDye);
      expect(updated.savedShirts.length, 1);
    });
  });

  group('HairSalonLogic', () {
    test('applyTool mutates and clamps length, curliness, dye, and sparkle', () {
      var hair = const HairDesign(lengthFactor: 0.5, curliness: 0.0);
      hair = HairSalonLogic.applyTool(hair, HairTool.cut);
      expect(hair.lengthFactor, closeTo(0.36, 0.001));

      hair = HairSalonLogic.applyTool(hair, HairTool.grow);
      expect(hair.lengthFactor, closeTo(0.50, 0.001));

      hair = HairSalonLogic.applyTool(hair, HairTool.curl);
      expect(hair.curliness, closeTo(0.25, 0.001));

      hair = HairSalonLogic.applyTool(hair, HairTool.straighten);
      expect(hair.curliness, closeTo(0.0, 0.001));

      hair = HairSalonLogic.applyTool(
        hair,
        HairTool.dye,
        dyeColorValue: 0xFFFF5D8F,
      );
      expect(hair.primaryColorValue, 0xFFFF5D8F);

      hair = HairSalonLogic.applyTool(hair, HairTool.sparkle);
      expect(hair.hasSparkle, isTrue);
    });
  });
}
