import 'package:flutter_test/flutter_test.dart';
import 'package:maeve_runner/features/avatar/avatar_models.dart';
import 'package:maeve_runner/features/dream_house/dream_house_logic.dart';

void main() {
  group('AvatarConfig & DreamHouseLogic', () {
    test('AvatarConfig JSON round-trips with hair, shirt, and jewelry', () {
      const original = AvatarConfig(
        skinToneId: 'honey',
        eyeColorId: 'emerald',
        hair: HairDesign(
          lengthFactor: 0.9,
          curliness: 0.8,
          primaryColorValue: 0xFFFF5D8F,
          hasSparkle: true,
        ),
        shirt: ShirtDesign(
          id: 's1',
          name: 'Star Crop',
          cut: ShirtCut.cropTop,
          pattern: ShirtPattern.stars,
          decal: ShirtDecal.crown,
        ),
        earring: EarringStyle.starDrops,
        necklace: NecklaceStyle.pearlStrand,
        headwear: HeadwearStyle.princessTiara,
      );
      final restored = AvatarConfig.fromJson(original.toJson());
      expect(restored.skinToneId, 'honey');
      expect(restored.eyeColorId, 'emerald');
      expect(restored.hair.curliness, 0.8);
      expect(restored.shirt.cut, ShirtCut.cropTop);
      expect(restored.shirt.pattern, ShirtPattern.stars);
      expect(restored.headwear, HeadwearStyle.princessTiara);
    });

    test('DreamHouseState JSON round-trips and clamps walk/decor bounds', () {
      final starter = DreamHouseState.starter().copyWith(
        activeScene: HouseScene.bedroom,
        isNight: true,
        christmasLightsOn: true,
        bedFrame: BedFrameId.princessCanopy,
        twinEnabled: true,
      );
      final restored = DreamHouseState.fromJson(starter.toJson());
      expect(restored.activeScene, HouseScene.bedroom);
      expect(restored.isNight, isTrue);
      expect(restored.christmasLightsOn, isTrue);
      expect(restored.bedFrame, BedFrameId.princessCanopy);
      expect(restored.twinEnabled, isTrue);
      expect(restored.exteriorItems.length, 2);
      expect(restored.bedroomItems.length, 3);

      final walk = DreamHouseLogic.clampWalkTarget(
        HouseScene.exterior,
        const Offset(2.0, 0.1),
      );
      expect(walk.dx, lessThanOrEqualTo(0.90));
      expect(walk.dy, greaterThanOrEqualTo(0.72));

      final watered = DreamHouseLogic.waterPlant(starter.exteriorItems.first);
      expect(watered.growthStage, 2);
    });
  });
}
