import 'package:flutter_test/flutter_test.dart';
import 'package:maeve_runner/app/player_state.dart';
import 'package:maeve_runner/features/pet/pet_logic.dart';

void main() {
  group('PetLogic', () {
    test('egg warms and hatches into Starlight Puff baby', () {
      var pet = const PetState();
      final now = DateTime.utc(2026, 12, 9, 10);
      for (var i = 0; i < 4; i++) {
        pet = PetLogic.warmOrHatchEgg(pet, now);
      }
      expect(pet.stage, PetStage.baby);
      expect(pet.species, PetSpecies.starlightPuff);
    });

    test('pet evolves through stages into affinity + care-tier adult form', () {
      final now = DateTime.utc(2026, 12, 9, 10);
      var pet = const PetState(
        stage: PetStage.baby,
        species: PetSpecies.starlightPuff,
        careQualityScore: 85,
      );
      const affinities = {
        AffinityTag.scholar: 30,
        AffinityTag.explorer: 5,
        AffinityTag.mystic: 0,
        AffinityTag.glam: 0,
      };

      for (var i = 0; i < 18; i++) {
        pet = PetLogic.applyCareAction(
          pet,
          PetCareAction.feedMeal,
          now,
          affinities: affinities,
        );
      }
      expect(pet.stage, PetStage.adult);
      expect(pet.species, PetSpecies.scholarOwl);
      expect(pet.isRadiant, isTrue);
      expect(pet.albumSpecies, contains(PetSpecies.scholarOwl.name));
    });

    test('neglect lowers health/happiness with non-lethal floors and medicine heals', () {
      final start = DateTime.utc(2026, 12, 1, 10);
      final weekLater = DateTime.utc(2026, 12, 8, 10);
      final pet = PetState(
        stage: PetStage.child,
        species: PetSpecies.starlightPuff,
        lastUpdatedEpochMs: start.millisecondsSinceEpoch,
      );

      final neglected = PetLogic.simulateElapsed(pet, weekLater);
      expect(neglected.health, greaterThanOrEqualTo(15));
      expect(neglected.happiness, greaterThanOrEqualTo(10));
      expect(neglected.isSick, isTrue);
      expect(neglected.messCount, greaterThan(0));

      final healed = PetLogic.applyCareAction(
        neglected,
        PetCareAction.medicine,
        weekLater,
      );
      expect(healed.isSick, isFalse);
      expect(healed.health, greaterThan(neglected.health));
    });
  });
}
