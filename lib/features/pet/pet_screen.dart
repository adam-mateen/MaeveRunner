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
  bool _showBurst = false;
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

  void _adoptNewEgg() {
    AudioService.instance.playMatch();
    final cur = ProgressService.instance.state.value;
    final pet = PetState.fromJson(cur.pet);
    final nextPet = PetLogic.adoptNewEgg(pet, DateTime.now().toUtc());
    ProgressService.instance.updateState(cur.copyWith(pet: nextPet.toJson()));
    setState(() {
      _showBurst = false;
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
          actions: const [
            Padding(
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
                        Chip(label: Text('Full: ${pet.fullness}%')),
                        Chip(label: Text('Clean: ${pet.cleanliness}%')),
                        Chip(label: Text('Energy: ${pet.energy}%')),
                        Chip(
                          label: Text('${pet.stage.label}: ${pet.species.label}'),
                        ),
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
                                    ? const [Color(0xFF1E2448), Color(0xFF312E81)]
                                    : const [Color(0xFFEAF7FF), Color(0xFFFFF8EE)],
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
                              icon: const Icon(Icons.cleaning_services_rounded),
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
                              icon: const Icon(Icons.medical_services_rounded),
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
