enum AffinityTag {
  scholar('Scholar'),
  explorer('Explorer'),
  mystic('Mystic'),
  glam('Glam');

  const AffinityTag(this.label);
  final String label;
}

class GameReward {
  const GameReward({required this.coinsEarned, required this.affinity});

  final int coinsEarned;
  final AffinityTag affinity;
}

/// Unified, offline-persisted player state for MaeveRunner.
class PlayerState {
  const PlayerState({
    this.schemaVersion = 1,
    this.starCoins = 25,
    this.gamesPlayed = 0,
    this.affinities = const {
      AffinityTag.scholar: 0,
      AffinityTag.explorer: 0,
      AffinityTag.mystic: 0,
      AffinityTag.glam: 0,
    },
    this.unlockedItemIds = const <String>{},
    this.avatar = const <String, dynamic>{},
    this.house = const <String, dynamic>{},
    this.pet = const <String, dynamic>{},
  });

  final int schemaVersion;
  final int starCoins;
  final int gamesPlayed;
  final Map<AffinityTag, int> affinities;
  final Set<String> unlockedItemIds;
  final Map<String, dynamic> avatar;
  final Map<String, dynamic> house;
  final Map<String, dynamic> pet;

  int affinityPoints(AffinityTag tag) => affinities[tag] ?? 0;

  PlayerState copyWith({
    int? starCoins,
    int? gamesPlayed,
    Map<AffinityTag, int>? affinities,
    Set<String>? unlockedItemIds,
    Map<String, dynamic>? avatar,
    Map<String, dynamic>? house,
    Map<String, dynamic>? pet,
  }) {
    return PlayerState(
      schemaVersion: schemaVersion,
      starCoins: starCoins ?? this.starCoins,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      affinities: affinities ?? this.affinities,
      unlockedItemIds: unlockedItemIds ?? this.unlockedItemIds,
      avatar: avatar ?? this.avatar,
      house: house ?? this.house,
      pet: pet ?? this.pet,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'starCoins': starCoins,
      'gamesPlayed': gamesPlayed,
      'affinities': {
        for (final entry in affinities.entries) entry.key.name: entry.value,
      },
      'unlockedItemIds': unlockedItemIds.toList(),
      'avatar': avatar,
      'house': house,
      'pet': pet,
    };
  }

  factory PlayerState.fromJson(Map<String, dynamic> json) {
    final rawAffinities = json['affinities'];
    final parsedAffinities = <AffinityTag, int>{
      for (final tag in AffinityTag.values) tag: 0,
    };
    if (rawAffinities is Map) {
      for (final tag in AffinityTag.values) {
        final v = rawAffinities[tag.name];
        if (v is int && v >= 0) {
          parsedAffinities[tag] = v;
        }
      }
    }

    final rawUnlocked = json['unlockedItemIds'];
    final unlocked = <String>{
      if (rawUnlocked is List)
        for (final item in rawUnlocked)
          if (item is String) item,
    };

    return PlayerState(
      schemaVersion:
          json['schemaVersion'] is int ? json['schemaVersion'] as int : 1,
      starCoins: json['starCoins'] is int && (json['starCoins'] as int) >= 0
          ? json['starCoins'] as int
          : 25,
      gamesPlayed:
          json['gamesPlayed'] is int && (json['gamesPlayed'] as int) >= 0
              ? json['gamesPlayed'] as int
              : 0,
      affinities: parsedAffinities,
      unlockedItemIds: unlocked,
      avatar: json['avatar'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['avatar'] as Map<String, dynamic>)
          : const {},
      house: json['house'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['house'] as Map<String, dynamic>)
          : const {},
      pet: json['pet'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['pet'] as Map<String, dynamic>)
          : const {},
    );
  }
}
