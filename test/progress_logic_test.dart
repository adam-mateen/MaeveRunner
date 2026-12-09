import 'package:flutter_test/flutter_test.dart';
import 'package:maeve_runner/app/player_state.dart';
import 'package:maeve_runner/app/progress_service.dart';

void main() {
  group('PlayerState & ProgressService', () {
    test('PlayerState JSON round-trips cleanly', () {
      const original = PlayerState(
        starCoins: 85,
        gamesPlayed: 4,
        affinities: {
          AffinityTag.scholar: 15,
          AffinityTag.explorer: 10,
          AffinityTag.mystic: 0,
          AffinityTag.glam: 20,
        },
        unlockedItemIds: {'lights_xmas', 'tiara'},
      );
      final restored = PlayerState.fromJson(original.toJson());
      expect(restored.starCoins, 85);
      expect(restored.gamesPlayed, 4);
      expect(restored.affinityPoints(AffinityTag.scholar), 15);
      expect(restored.affinityPoints(AffinityTag.glam), 20);
      expect(restored.unlockedItemIds, containsAll(['lights_xmas', 'tiara']));
    });

    test('ProgressService recovers safely from corrupt JSON storage', () async {
      final storage = InMemoryProgressStorage();
      await storage.writeRaw('{not-valid-json');
      await ProgressService.instance.init(storage: storage);

      expect(ProgressService.instance.state.value.starCoins, 25);
      expect(ProgressService.instance.state.value.gamesPlayed, 0);
    });

    test('recordGameReward updates coins, affinities, and persists', () async {
      final storage = InMemoryProgressStorage();
      ProgressService.instance.resetForTest(storage: storage);

      final reward = ProgressService.instance.recordGameReward(
        affinity: AffinityTag.explorer,
        stars: 3,
      );
      expect(reward.coinsEarned, 18);
      expect(ProgressService.instance.state.value.starCoins, 43);
      expect(ProgressService.instance.state.value.gamesPlayed, 1);
      expect(
        ProgressService.instance.state.value
            .affinityPoints(AffinityTag.explorer),
        15,
      );

      // Re-initialize from same storage to confirm persistence.
      await ProgressService.instance.init(storage: storage);
      expect(ProgressService.instance.state.value.starCoins, 43);
    });

    test('unlockItem deducts coins only when affordable', () {
      ProgressService.instance.resetForTest();
      expect(ProgressService.instance.unlockItem('expensive', 100), isFalse);
      expect(ProgressService.instance.state.value.starCoins, 25);

      expect(ProgressService.instance.unlockItem('xmas_lights', 20), isTrue);
      expect(ProgressService.instance.state.value.starCoins, 5);
      expect(
        ProgressService.instance.state.value.unlockedItemIds,
        contains('xmas_lights'),
      );
    });
  });
}
