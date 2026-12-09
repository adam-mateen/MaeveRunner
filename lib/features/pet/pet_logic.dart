import 'dart:math' as math;
import '../../app/player_state.dart';

enum PetStage {
  egg('Egg'),
  baby('Baby'),
  child('Child'),
  teen('Teen'),
  adult('Adult');

  const PetStage(this.label);
  final String label;
}

enum PetSpecies {
  mysteryEgg('Mystery Egg'),
  starlightPuff('Starlight Puff'),
  scholarOwl('Scholar Star-Owl'),
  cozyCat('Cozy Star-Cat'),
  blossomBunny('Garden Blossom-Bunny'),
  cloudDragon('Cloud Dragon'),
  blossomUnicorn('Blossom Unicorn'),
  moonButterfly('Moonbeam Butterfly'),
  glamKitty('Glam Tiara-Kitty'),
  berryBear('Berry Picnic-Bear');

  const PetSpecies(this.label);
  final String label;
}

enum PetCareAction { feedMeal, feedTreat, clean, toggleLights, medicine, cuddle }

class PetState {
  const PetState({
    this.name = 'Puff',
    this.stage = PetStage.egg,
    this.species = PetSpecies.mysteryEgg,
    this.eggWarmth = 0,
    this.careXp = 0,
    this.careQualityScore = 80,
    this.health = 90,
    this.happiness = 90,
    this.fullness = 80,
    this.cleanliness = 90,
    this.energy = 90,
    this.messCount = 0,
    this.isSleeping = false,
    this.isSick = false,
    this.isRadiant = false,
    this.lastUpdatedEpochMs = 0,
    this.albumSpecies = const [],
  });

  final String name;
  final PetStage stage;
  final PetSpecies species;
  final int eggWarmth; // 0..100
  final int careXp;
  final int careQualityScore; // 0..100
  final int health; // 15..100
  final int happiness; // 10..100
  final int fullness; // 15..100
  final int cleanliness; // 15..100
  final int energy; // 20..100
  final int messCount; // 0..3
  final bool isSleeping;
  final bool isSick;
  final bool isRadiant;
  final int lastUpdatedEpochMs;
  final List<String> albumSpecies;

  bool get isHappy => happiness >= 60 && !isSick && health >= 55;

  PetState copyWith({
    String? name,
    PetStage? stage,
    PetSpecies? species,
    int? eggWarmth,
    int? careXp,
    int? careQualityScore,
    int? health,
    int? happiness,
    int? fullness,
    int? cleanliness,
    int? energy,
    int? messCount,
    bool? isSleeping,
    bool? isSick,
    bool? isRadiant,
    int? lastUpdatedEpochMs,
    List<String>? albumSpecies,
  }) {
    return PetState(
      name: name ?? this.name,
      stage: stage ?? this.stage,
      species: species ?? this.species,
      eggWarmth: (eggWarmth ?? this.eggWarmth).clamp(0, 100),
      careXp: math.max(0, careXp ?? this.careXp),
      careQualityScore:
          (careQualityScore ?? this.careQualityScore).clamp(0, 100),
      health: (health ?? this.health).clamp(15, 100),
      happiness: (happiness ?? this.happiness).clamp(10, 100),
      fullness: (fullness ?? this.fullness).clamp(15, 100),
      cleanliness: (cleanliness ?? this.cleanliness).clamp(15, 100),
      energy: (energy ?? this.energy).clamp(20, 100),
      messCount: (messCount ?? this.messCount).clamp(0, 3),
      isSleeping: isSleeping ?? this.isSleeping,
      isSick: isSick ?? this.isSick,
      isRadiant: isRadiant ?? this.isRadiant,
      lastUpdatedEpochMs: lastUpdatedEpochMs ?? this.lastUpdatedEpochMs,
      albumSpecies: albumSpecies ?? this.albumSpecies,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'stage': stage.name,
        'species': species.name,
        'eggWarmth': eggWarmth,
        'careXp': careXp,
        'careQualityScore': careQualityScore,
        'health': health,
        'happiness': happiness,
        'fullness': fullness,
        'cleanliness': cleanliness,
        'energy': energy,
        'messCount': messCount,
        'isSleeping': isSleeping,
        'isSick': isSick,
        'isRadiant': isRadiant,
        'lastUpdatedEpochMs': lastUpdatedEpochMs,
        'albumSpecies': albumSpecies,
      };

  factory PetState.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) return const PetState();
    final rawAlbum = json['albumSpecies'];
    return PetState(
      name: json['name'] is String ? json['name'] as String : 'Puff',
      stage: PetStage.values.firstWhere(
        (e) => e.name == json['stage'],
        orElse: () => PetStage.egg,
      ),
      species: PetSpecies.values.firstWhere(
        (e) => e.name == json['species'],
        orElse: () => PetSpecies.mysteryEgg,
      ),
      eggWarmth:
          json['eggWarmth'] is int ? (json['eggWarmth'] as int).clamp(0, 100) : 0,
      careXp: json['careXp'] is int ? math.max(0, json['careXp'] as int) : 0,
      careQualityScore: json['careQualityScore'] is int
          ? (json['careQualityScore'] as int).clamp(0, 100)
          : 80,
      health:
          json['health'] is int ? (json['health'] as int).clamp(15, 100) : 90,
      happiness: json['happiness'] is int
          ? (json['happiness'] as int).clamp(10, 100)
          : 90,
      fullness: json['fullness'] is int
          ? (json['fullness'] as int).clamp(15, 100)
          : 80,
      cleanliness: json['cleanliness'] is int
          ? (json['cleanliness'] as int).clamp(15, 100)
          : 90,
      energy:
          json['energy'] is int ? (json['energy'] as int).clamp(20, 100) : 90,
      messCount:
          json['messCount'] is int ? (json['messCount'] as int).clamp(0, 3) : 0,
      isSleeping: json['isSleeping'] == true,
      isSick: json['isSick'] == true,
      isRadiant: json['isRadiant'] == true,
      lastUpdatedEpochMs: json['lastUpdatedEpochMs'] is int
          ? json['lastUpdatedEpochMs'] as int
          : 0,
      albumSpecies: [
        if (rawAlbum is List)
          for (final item in rawAlbum)
            if (item is String) item,
      ],
    );
  }
}

/// Pure Dart simulation, care actions, and branching evolution for Virtual Pet.
class PetLogic {
  PetLogic._();

  static PetState warmOrHatchEgg(PetState pet, DateTime nowUtc) {
    if (pet.stage != PetStage.egg) return pet;
    final nextWarmth = (pet.eggWarmth + 25).clamp(0, 100);
    if (nextWarmth >= 100) {
      return pet.copyWith(
        stage: PetStage.baby,
        species: PetSpecies.starlightPuff,
        eggWarmth: 100,
        happiness: 95,
        health: 95,
        lastUpdatedEpochMs: nowUtc.millisecondsSinceEpoch,
      );
    }
    return pet.copyWith(
      eggWarmth: nextWarmth,
      lastUpdatedEpochMs: nowUtc.millisecondsSinceEpoch,
    );
  }

  static PetState applyCareAction(
    PetState pet,
    PetCareAction action,
    DateTime nowUtc, {
    Map<AffinityTag, int> affinities = const {},
  }) {
    if (pet.stage == PetStage.egg) {
      return warmOrHatchEgg(pet, nowUtc);
    }

    var next = pet.copyWith(lastUpdatedEpochMs: nowUtc.millisecondsSinceEpoch);
    final wasNeglected = pet.fullness < 45 || pet.isSick || pet.messCount > 0;

    switch (action) {
      case PetCareAction.feedMeal:
        next = next.copyWith(
          fullness: pet.fullness + 25,
          health: pet.health + 6,
          happiness: pet.happiness + 5,
          careXp: pet.careXp + 6,
          isSleeping: false,
        );
      case PetCareAction.feedTreat:
        next = next.copyWith(
          fullness: pet.fullness + 20,
          happiness: pet.happiness + 25,
          health: pet.health + 10,
          careXp: pet.careXp + 10,
          isSleeping: false,
        );
      case PetCareAction.clean:
        next = next.copyWith(
          messCount: math.max(0, pet.messCount - 1),
          cleanliness: pet.cleanliness + 28,
          happiness: pet.happiness + 6,
          careXp: pet.careXp + 6,
        );
      case PetCareAction.toggleLights:
        final nextSleep = !pet.isSleeping;
        next = next.copyWith(
          isSleeping: nextSleep,
          energy: nextSleep ? pet.energy + 18 : pet.energy,
          careXp: nextSleep ? pet.careXp + 5 : pet.careXp,
        );
      case PetCareAction.medicine:
        next = next.copyWith(
          isSick: false,
          health: pet.health + 38,
          happiness: pet.happiness + 12,
          careXp: pet.careXp + 10,
        );
      case PetCareAction.cuddle:
        next = next.copyWith(
          happiness: pet.happiness + 12,
          careXp: pet.careXp + 5,
        );
    }

    if (wasNeglected) {
      next = next.copyWith(careQualityScore: next.careQualityScore + 4);
    }

    return evaluateEvolution(next, affinities);
  }

  static PetState evaluateEvolution(
    PetState pet,
    Map<AffinityTag, int> affinities,
  ) {
    if (pet.stage == PetStage.baby && pet.careXp >= 24) {
      return pet.copyWith(stage: PetStage.child);
    }
    if (pet.stage == PetStage.child && pet.careXp >= 60) {
      return pet.copyWith(stage: PetStage.teen);
    }
    if (pet.stage == PetStage.teen && pet.careXp >= 100) {
      final adult = resolveAdultSpecies(affinities, pet.careQualityScore);
      final radiant = pet.careQualityScore >= 75;
      final nextAlbum = pet.albumSpecies.contains(adult.name)
          ? pet.albumSpecies
          : [...pet.albumSpecies, adult.name];
      return pet.copyWith(
        stage: PetStage.adult,
        species: adult,
        isRadiant: radiant,
        albumSpecies: nextAlbum,
      );
    }
    return pet;
  }

  static PetSpecies resolveAdultSpecies(
    Map<AffinityTag, int> affinities,
    int careQualityScore,
  ) {
    var topTag = AffinityTag.mystic;
    var topVal = -1;
    for (final tag in AffinityTag.values) {
      final v = affinities[tag] ?? 0;
      if (v > topVal) {
        topVal = v;
        topTag = tag;
      }
    }
    final radiant = careQualityScore >= 75;
    switch (topTag) {
      case AffinityTag.scholar:
        return radiant ? PetSpecies.scholarOwl : PetSpecies.cozyCat;
      case AffinityTag.explorer:
        return radiant ? PetSpecies.blossomBunny : PetSpecies.cloudDragon;
      case AffinityTag.mystic:
        return radiant ? PetSpecies.blossomUnicorn : PetSpecies.moonButterfly;
      case AffinityTag.glam:
        return radiant ? PetSpecies.glamKitty : PetSpecies.berryBear;
    }
  }

  /// Gentle offline time simulation capped at 48 hours with non-lethal floors.
  static PetState simulateElapsed(PetState pet, DateTime nowUtc) {
    if (pet.stage == PetStage.egg || pet.lastUpdatedEpochMs <= 0) {
      return pet.copyWith(lastUpdatedEpochMs: nowUtc.millisecondsSinceEpoch);
    }
    final prev =
        DateTime.fromMillisecondsSinceEpoch(pet.lastUpdatedEpochMs, isUtc: true);
    final rawDelta = nowUtc.difference(prev);
    if (rawDelta.isNegative || rawDelta.inMinutes < 15) {
      return pet;
    }

    final simHours = math.min(rawDelta.inSeconds / 3600.0, 48.0);
    final factor = pet.isSleeping ? 0.25 : 1.0;

    final nextFullness = (pet.fullness - (6.0 * simHours * factor)).round();
    final nextClean = (pet.cleanliness - (4.5 * simHours * factor)).round();
    final nextHappy = (pet.happiness - (5.0 * simHours * factor)).round();
    final nextEnergy = pet.isSleeping
        ? (pet.energy + (25.0 * simHours)).round()
        : (pet.energy - (5.5 * simHours)).round();
    final addedMess = simHours >= 3.0 ? (simHours / 5.0).floor() : 0;
    final nextMess = (pet.messCount + addedMess).clamp(0, 3);

    var healthDelta = 0.0;
    if (nextFullness <= 25) healthDelta -= 3.5 * simHours;
    if (nextMess >= 2) healthDelta -= 4.0 * simHours;
    if (nextFullness >= 60 && nextClean >= 60 && !pet.isSick) {
      healthDelta += 3.0 * simHours;
    }
    final nextHealth = (pet.health + healthDelta).round().clamp(15, 100);
    final becomesSick = pet.isSick || nextHealth < 35 || nextMess >= 3;
    final qualityDelta = becomesSick ? -6 : (nextFullness >= 60 ? 2 : 0);

    return pet.copyWith(
      fullness: nextFullness,
      cleanliness: nextClean,
      happiness: nextHappy,
      energy: nextEnergy,
      messCount: nextMess,
      health: nextHealth,
      isSick: becomesSick,
      careQualityScore: pet.careQualityScore + qualityDelta,
      isSleeping: rawDelta.inHours >= 12 ? true : pet.isSleeping,
      lastUpdatedEpochMs: nowUtc.millisecondsSinceEpoch,
    );
  }

  static PetState adoptNewEgg(PetState current, DateTime nowUtc) {
    return PetState(
      name: 'Puff',
      stage: PetStage.egg,
      species: PetSpecies.mysteryEgg,
      eggWarmth: 0,
      careXp: 0,
      careQualityScore: 80,
      lastUpdatedEpochMs: nowUtc.millisecondsSinceEpoch,
      albumSpecies: current.albumSpecies,
    );
  }
}
