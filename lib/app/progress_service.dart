import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'player_state.dart';

abstract class ProgressStorage {
  Future<String?> readRaw();
  Future<void> writeRaw(String raw);
}

class SharedPrefsProgressStorage implements ProgressStorage {
  static const String _storageKey = 'maeve_runner_state_v1';

  @override
  Future<String?> readRaw() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_storageKey);
  }

  @override
  Future<void> writeRaw(String raw) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, raw);
  }
}

class InMemoryProgressStorage implements ProgressStorage {
  String? _data;

  @override
  Future<String?> readRaw() async => _data;

  @override
  Future<void> writeRaw(String raw) async {
    _data = raw;
  }
}

/// Offline-first progression singleton managing Star Coins, Affinities, and World data.
class ProgressService {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  final ValueNotifier<PlayerState> state = ValueNotifier<PlayerState>(
    const PlayerState(),
  );

  ProgressStorage _storage = SharedPrefsProgressStorage();
  Future<void> _pendingWrite = Future<void>.value();
  bool _initialized = false;

  Future<void> init({ProgressStorage? storage}) async {
    if (storage != null) {
      _storage = storage;
      _initialized = false;
    }
    if (_initialized) return;
    _initialized = true;

    try {
      final raw = await _storage.readRaw();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          state.value = PlayerState.fromJson(decoded);
        }
      }
    } catch (_) {
      // Fallback gracefully to initial state if storage is unavailable or corrupt.
      state.value = const PlayerState();
    }
  }

  void resetForTest({ProgressStorage? storage}) {
    _storage = storage ?? InMemoryProgressStorage();
    _initialized = true;
    state.value = const PlayerState();
  }

  GameReward recordGameReward({
    required AffinityTag affinity,
    required int stars,
    int baseCoins = 6,
  }) {
    final clampedStars = stars.clamp(1, 3);
    final coinsEarned = baseCoins + clampedStars * 4;
    final affinityEarned = clampedStars == 3 ? 15 : 10;

    final current = state.value;
    final nextAffinities = Map<AffinityTag, int>.from(current.affinities);
    nextAffinities[affinity] = (nextAffinities[affinity] ?? 0) + affinityEarned;

    _updateAndPersist(
      current.copyWith(
        starCoins: current.starCoins + coinsEarned,
        gamesPlayed: current.gamesPlayed + 1,
        affinities: nextAffinities,
      ),
    );

    return GameReward(coinsEarned: coinsEarned, affinity: affinity);
  }

  bool unlockItem(String itemId, int cost) {
    final current = state.value;
    if (current.unlockedItemIds.contains(itemId)) return true;
    if (current.starCoins < cost) return false;

    final nextUnlocked = Set<String>.from(current.unlockedItemIds)..add(itemId);
    _updateAndPersist(
      current.copyWith(
        starCoins: current.starCoins - cost,
        unlockedItemIds: nextUnlocked,
      ),
    );
    return true;
  }

  void updateState(PlayerState next) {
    _updateAndPersist(next);
  }

  void _updateAndPersist(PlayerState next) {
    state.value = next;
    final encoded = jsonEncode(next.toJson());
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await _storage.writeRaw(encoded);
      } catch (_) {}
    });
  }
}
