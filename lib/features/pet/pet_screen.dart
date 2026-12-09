import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/confetti_overlay.dart';
import '../../shared/widgets/game_scaffold.dart';
import '../../shared/widgets/pet_renderer.dart';
import '../../shared/widgets/star_coin_pill.dart';
import 'pet_logic.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  static const List<String> _petNames = [
    'Puff',
    'Luna',
    'Daisy',
    'Sparkle',
    'Coco',
    'Bella',
    'Rosie',
    'Sunny',
  ];

  bool _showBurst = false;
  int _bathBubbles = 0;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncElapsed();
    });
  }

  void _syncElapsed() {
    final cur = ProgressService.instance.state.value;
    final pet = PetState.fromJson(cur.pet);
    final simulated = PetLogic.simulateElapsed(pet, DateTime.now().toUtc());
    if (simulated.lastUpdatedEpochMs != pet.lastUpdatedEpochMs) {
      ProgressService.instance.updateState(cur.copyWith(pet: simulated.toJson()));
    }
  }

  void _performAction(PetCareAction action, {int treatCost = 0}) {
    final cur = ProgressService.instance.state.value;
    if (treatCost > 0 && cur.starCoins < treatCost) {
      AudioService.instance.playWrong();
      setState(() => _statusMessage = 'Play Mini-Games to earn more Star Coins!');
      return;
    }

    final prevPet = PetState.fromJson(cur.pet);
    final nextPet = PetLogic.applyCareAction(
      prevPet,
      action,
      DateTime.now().toUtc(),
      affinities: cur.affinities,
    );

    if (action == PetCareAction.clean) {
      _bathBubbles = 4;
    }

    final evolved = nextPet.stage != prevPet.stage;
    if (evolved) {
      AudioService.instance.playWin();
      setState(() {
        _showBurst = true;
        _statusMessage = nextPet.stage == PetStage.baby
            ? 'Your egg hatched into ${nextPet.species.label}!'
            : '${nextPet.name} grew to ${nextPet.stage.label} (${nextPet.species.label})!';
      });
    } else if (action == PetCareAction.feedMeal ||
        action == PetCareAction.feedTreat ||
        action == PetCareAction.medicine) {
      AudioService.instance.playMatch();
      setState(() => _statusMessage = '${nextPet.name} loved that!');
    } else {
      AudioService.instance.playTap();
      setState(() => _statusMessage = null);
    }

    ProgressService.instance.updateState(
      cur.copyWith(
        starCoins: cur.starCoins - treatCost,
        pet: nextPet.toJson(),
      ),
    );
  }

  void _popBubble() {
    AudioService.instance.playFlip();
    final cur = ProgressService.instance.state.value;
    final pet = PetState.fromJson(cur.pet);
    final next = pet.copyWith(
      cleanliness: pet.cleanliness + 5,
      happiness: pet.happiness + 3,
    );
    ProgressService.instance.updateState(cur.copyWith(pet: next.toJson()));
    setState(() {
      _bathBubbles = (_bathBubbles - 1).clamp(0, 6);
      if (_bathBubbles == 0) {
        _statusMessage = 'Sparkly clean!';
      }
    });
  }

  void _pickName(PetState pet) {
    AudioService.instance.playTap();
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pick a Pet Name',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in _petNames)
                    ChoiceChip(
                      label: Text(n),
                      selected: pet.name == n,
                      onSelected: (_) {
                        final cur = ProgressService.instance.state.value;
                        ProgressService.instance.updateState(
                          cur.copyWith(pet: pet.copyWith(name: n).toJson()),
                        );
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAlbum(PetState pet) {
    AudioService.instance.playTap();
    const adults = [
      (PetSpecies.scholarOwl, 'Scholar (Radiant)'),
      (PetSpecies.cozyCat, 'Scholar (Cozy)'),
      (PetSpecies.blossomBunny, 'Explorer (Radiant)'),
      (PetSpecies.cloudDragon, 'Explorer (Cozy)'),
      (PetSpecies.blossomUnicorn, 'Mystic (Radiant)'),
      (PetSpecies.moonButterfly, 'Mystic (Cozy)'),
      (PetSpecies.glamKitty, 'Glam (Radiant)'),
      (PetSpecies.berryBear, 'Glam (Cozy)'),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text(
                    'Pet Sticker Album',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: MaeveTheme.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 290,
                child: GridView.builder(
                  itemCount: adults.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.9,
                  ),
                  itemBuilder: (_, i) {
                    final (species, hint) = adults[i];
                    final unlocked = pet.albumSpecies.contains(species.name);
                    final asset = PetView.assetForSpecies(species);
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? const Color(0xFFFFF8EE)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: unlocked
                              ? MaeveTheme.sunny
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            height: 44,
                            child: unlocked && asset != null
                                ? Image.asset(asset, fit: BoxFit.contain)
                                : const Icon(
                                    Icons.help_outline_rounded,
                                    color: Colors.grey,
                                    size: 32,
                                  ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  unlocked ? species.label : '???',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  hint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _adoptNewEgg() {
    AudioService.instance.playMatch();
    final cur = ProgressService.instance.state.value;
    final pet = PetState.fromJson(cur.pet);
    final nextPet = PetLogic.adoptNewEgg(pet, DateTime.now().toUtc());
    ProgressService.instance.updateState(cur.copyWith(pet: nextPet.toJson()));
    setState(() {
      _showBurst = false;
      _bathBubbles = 0;
      _statusMessage = 'Tap your new Mystery Egg to warm it up!';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlayerState>(
      valueListenable: ProgressService.instance.state,
      builder: (context, playerState, _) {
        final pet = PetState.fromJson(playerState.pet);

        return GameScaffold(
          title: 'Pet Nest',
          accentColor: const Color(0xFF4ECDC4),
          actions: [
            IconButton(
              key: const Key('pet_album_button'),
              tooltip: 'Pet Sticker Album',
              icon: const Icon(Icons.auto_stories_rounded, size: 26),
              onPressed: () => _openAlbum(pet),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Center(child: StarCoinPill()),
            ),
          ],
          body: Stack(
            children: [
              Column(
                children: [
                  if (pet.stage != PetStage.egg) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _HeroMeter(
                            label: 'Health',
                            value: pet.health,
                            icon: Icons.favorite_rounded,
                            color: pet.health >= 60
                                ? MaeveTheme.green
                                : const Color(0xFFFF6B6B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HeroMeter(
                            label: 'Happiness',
                            value: pet.happiness,
                            icon: Icons.sentiment_satisfied_alt_rounded,
                            color: pet.happiness >= 60
                                ? MaeveTheme.sunny
                                : const Color(0xFFFF9F1C),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        ActionChip(
                          key: const Key('pet_name_chip'),
                          avatar: const Icon(Icons.edit_rounded, size: 16),
                          label: Text(
                            '${pet.name} (${pet.stage.label})',
                          ),
                          onPressed: () => _pickName(pet),
                        ),
                        Chip(label: Text('Full: ${pet.fullness}%')),
                        Chip(label: Text('Clean: ${pet.cleanliness}%')),
                        Chip(label: Text('Energy: ${pet.energy}%')),
                      ],
                    ),
                  ] else ...[
                    Chip(
                      avatar: const Icon(Icons.egg_rounded, size: 18),
                      label: Text('Egg Warmth: ${pet.eggWarmth}%'),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          key: const Key('pet_stage_tap'),
                          onTap: () => _performAction(PetCareAction.cuddle),
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 110),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: pet.isSleeping
                                    ? const [
                                        Color(0xFF1E2448),
                                        Color(0xFF312E81),
                                      ]
                                    : const [
                                        Color(0xFFEAF7FF),
                                        Color(0xFFFFF8EE),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: const Color(0xFF4ECDC4),
                                width: 2.5,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: SizedBox(
                                    width: (constraints.maxHeight * 0.86)
                                        .clamp(96.0, 190.0),
                                    height: (constraints.maxHeight * 0.86)
                                        .clamp(96.0, 190.0),
                                    child: PetView(pet: pet),
                                  ),
                                ),
                                for (var b = 0; b < _bathBubbles; b++)
                                  Positioned(
                                    left: 40.0 + (b * 54) % 180,
                                    top: 30.0 + (b * 37) % 100,
                                    child: GestureDetector(
                                      key: Key('pet_bubble_$b'),
                                      onTap: _popBubble,
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xFF7CE8FF)
                                              .withValues(alpha: 0.45),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.bubble_chart_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (pet.messCount > 0)
                                  Positioned(
                                    left: 18,
                                    bottom: 16,
                                    child: Container(
                                      key: const Key('pet_mess_indicator'),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        'Mess x${pet.messCount}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: MaeveTheme.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (pet.isSick)
                                  Positioned(
                                    right: 16,
                                    top: 16,
                                    child: Container(
                                      key: const Key('pet_sick_badge'),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFE5EC),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFFFF6B6B),
                                        ),
                                      ),
                                      child: const Text(
                                        'Needs Medicine!',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFD90429),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (pet.isSleeping)
                                  const Positioned(
                                    right: 24,
                                    top: 24,
                                    child: Text(
                                      'Zzz...',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_statusMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        _statusMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: MaeveTheme.ink,
                        ),
                      ),
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 155),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: pet.stage == PetStage.egg
                            ? [
                                ElevatedButton.icon(
                                  key: const Key('pet_warm_egg_button'),
                                  onPressed: () =>
                                      _performAction(PetCareAction.cuddle),
                                  icon: const Icon(Icons.favorite_rounded),
                                  label: const Text('Warm Egg!'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF7AA2),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ]
                            : [
                                ElevatedButton.icon(
                                  key: const Key('pet_feed_button'),
                                  onPressed: () =>
                                      _performAction(PetCareAction.feedMeal),
                                  icon: const Icon(Icons.restaurant_rounded),
                                  label: const Text('Feed'),
                                ),
                                ElevatedButton.icon(
                                  key: const Key('pet_treat_button'),
                                  onPressed: () => _performAction(
                                    PetCareAction.feedTreat,
                                    treatCost: 8,
                                  ),
                                  icon: const Icon(Icons.cake_rounded),
                                  label: const Text('Treat (8⭐)'),
                                ),
                                ElevatedButton.icon(
                                  key: const Key('pet_clean_button'),
                                  onPressed: () =>
                                      _performAction(PetCareAction.clean),
                                  icon:
                                      const Icon(Icons.cleaning_services_rounded),
                                  label: const Text('Clean'),
                                ),
                                ElevatedButton.icon(
                                  key: const Key('pet_lights_button'),
                                  onPressed: () =>
                                      _performAction(PetCareAction.toggleLights),
                                  icon: Icon(
                                    pet.isSleeping
                                        ? Icons.lightbulb_rounded
                                        : Icons.nightlight_round,
                                  ),
                                  label: Text(
                                    pet.isSleeping ? 'Lights On' : 'Lights Off',
                                  ),
                                ),
                                ElevatedButton.icon(
                                  key: const Key('pet_medicine_button'),
                                  onPressed: () =>
                                      _performAction(PetCareAction.medicine),
                                  icon:
                                      const Icon(Icons.medical_services_rounded),
                                  label: const Text('Medicine'),
                                ),
                                if (pet.stage == PetStage.adult)
                                  ElevatedButton.icon(
                                    key: const Key('pet_adopt_egg_button'),
                                    onPressed: _adoptNewEgg,
                                    icon: const Icon(Icons.egg_rounded),
                                    label: const Text('New Egg'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: MaeveTheme.purple,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                              ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_showBurst) const ConfettiBurst(),
            ],
          ),
        );
      },
    );
  }
}

class _HeroMeter extends StatelessWidget {
  const _HeroMeter({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '$label: $value%',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: MaeveTheme.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
