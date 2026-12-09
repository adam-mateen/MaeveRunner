import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/avatar_renderer.dart';
import '../../shared/widgets/game_scaffold.dart';
import '../../shared/widgets/pet_renderer.dart';
import '../avatar/avatar_models.dart';
import '../pet/pet_logic.dart';
import '../pet/pet_screen.dart';
import 'dream_house_logic.dart';
import 'painters/house_painters.dart';
import 'widgets/avatar_creator_sheet.dart';

class DreamHouseScreen extends StatefulWidget {
  const DreamHouseScreen({super.key});

  @override
  State<DreamHouseScreen> createState() => _DreamHouseScreenState();
}

class _DreamHouseScreenState extends State<DreamHouseScreen> {
  Offset _avatarNormPos = const Offset(0.50, 0.80);
  AvatarPose _pose = AvatarPose.standing;
  bool _facingLeft = false;
  Offset _twinNormPos = const Offset(0.32, 0.82);
  AvatarPose _twinPose = AvatarPose.standing;
  bool _twinFacingLeft = false;
  bool _activeTwin = false;
  String? _draggingDecorId;
  bool _decorateMode = false;
  double _twinklePhase = 0.0;

  @override
  void initState() {
    super.initState();
  }

  void _saveHouse(DreamHouseState next) {
    final cur = ProgressService.instance.state.value;
    ProgressService.instance.updateState(cur.copyWith(house: next.toJson()));
  }

  void _handleStageTap(
    Offset localPos,
    Size stageSize,
    DreamHouseState house,
  ) {
    final nx = (localPos.dx / stageSize.width).clamp(0.0, 1.0);
    final ny = (localPos.dy / stageSize.height).clamp(0.0, 1.0);

    if (house.activeScene == HouseScene.exterior) {
      // Tap front door to enter bedroom.
      if (nx >= 0.42 && nx <= 0.58 && ny >= 0.44 && ny <= 0.70) {
        AudioService.instance.playTap();
        _saveHouse(house.copyWith(activeScene: HouseScene.bedroom));
        setState(() {
          _pose = AvatarPose.standing;
          _avatarNormPos = const Offset(0.45, 0.82);
        });
        return;
      }

      // Tap a yard flower to water & grow it!
      for (var i = 0; i < house.exteriorItems.length; i++) {
        final item = house.exteriorItems[i];
        if ((item.x - nx).abs() < 0.08 && (item.y - ny).abs() < 0.09) {
          AudioService.instance.playMatch();
          final updated = List<PlacedDecorItem>.from(house.exteriorItems);
          updated[i] = DreamHouseLogic.waterPlant(item);
          _saveHouse(house.copyWith(exteriorItems: updated));
          return;
        }
      }
    } else {
      // Tap nightstand lamp to toggle light.
      if (nx >= 0.84 && ny >= 0.45 && ny <= 0.68) {
        AudioService.instance.playTap();
        _saveHouse(house.copyWith(lampOn: !house.lampOn));
        return;
      }

      // Tap bed to sit/sleep/stand!
      if (nx >= 0.55 && nx <= 0.88 && ny >= 0.44 && ny <= 0.72) {
        AudioService.instance.playTap();
        setState(() {
          _avatarNormPos = const Offset(0.70, 0.62);
          _pose = _pose == AvatarPose.sitting
              ? AvatarPose.sleeping
              : (_pose == AvatarPose.sleeping
                  ? AvatarPose.standing
                  : AvatarPose.sitting);
        });
        return;
      }

      // Tap potted plant to water & bloom!
      for (var i = 0; i < house.bedroomItems.length; i++) {
        final item = house.bedroomItems[i];
        if (item.category == DecorCategory.pottedPlant &&
            (item.x - nx).abs() < 0.08 &&
            (item.y - ny).abs() < 0.10) {
          AudioService.instance.playMatch();
          final updated = List<PlacedDecorItem>.from(house.bedroomItems);
          updated[i] = DreamHouseLogic.waterPlant(item);
          _saveHouse(house.copyWith(bedroomItems: updated));
          return;
        }
      }
    }

    // Otherwise walk active Avatar (or Twin) to tapped floor spot.
    final clamped = DreamHouseLogic.clampWalkTarget(
      house.activeScene,
      Offset(nx, ny),
    );
    AudioService.instance.playStep();
    setState(() {
      if (house.twinEnabled && _activeTwin) {
        _twinFacingLeft = clamped.dx < _twinNormPos.dx;
        _twinNormPos = clamped;
        _twinPose = AvatarPose.standing;
      } else {
        _facingLeft = clamped.dx < _avatarNormPos.dx;
        _avatarNormPos = clamped;
        _pose = AvatarPose.standing;
      }
    });
  }

  void _startDecorDrag(
    Offset localPos,
    Size stageSize,
    DreamHouseState house,
  ) {
    if (!_decorateMode) return;
    final nx = (localPos.dx / stageSize.width).clamp(0.0, 1.0);
    final ny = (localPos.dy / stageSize.height).clamp(0.0, 1.0);
    final items = house.activeScene == HouseScene.exterior
        ? house.exteriorItems
        : house.bedroomItems;
    String? bestId;
    var bestDist = 0.12;
    for (final item in items) {
      final d = (Offset(item.x, item.y) - Offset(nx, ny)).distance;
      if (d < bestDist) {
        bestDist = d;
        bestId = item.instanceId;
      }
    }
    if (bestId != null) {
      AudioService.instance.playTap();
      setState(() => _draggingDecorId = bestId);
    }
  }

  void _updateDecorDrag(
    Offset localPos,
    Size stageSize,
    DreamHouseState house,
  ) {
    final dragId = _draggingDecorId;
    if (!_decorateMode || dragId == null) return;
    final nx = (localPos.dx / stageSize.width).clamp(0.0, 1.0);
    final ny = (localPos.dy / stageSize.height).clamp(0.0, 1.0);
    if (house.activeScene == HouseScene.exterior) {
      final updated = [
        for (final item in house.exteriorItems)
          if (item.instanceId == dragId)
            item.copyWith(
              x: nx.clamp(0.10, 0.90),
              y: ny.clamp(0.74, 0.92),
            )
          else
            item,
      ];
      _saveHouse(house.copyWith(exteriorItems: updated));
    } else {
      final updated = [
        for (final item in house.bedroomItems)
          if (item.instanceId == dragId)
            () {
              final clamped = DreamHouseLogic.clampDecorPosition(
                item.category,
                Offset(nx, ny),
              );
              return item.copyWith(x: clamped.dx, y: clamped.dy);
            }()
          else
            item,
      ];
      _saveHouse(house.copyWith(bedroomItems: updated));
    }
  }

  void _addDecor(
    DreamHouseState house,
    String catalogId,
    DecorCategory category,
  ) {
    AudioService.instance.playMatch();
    final id = '${catalogId}_${DateTime.now().millisecondsSinceEpoch}';
    if (house.activeScene == HouseScene.exterior) {
      final count = house.exteriorItems.length;
      final x = (0.14 + (count % 5) * 0.18).clamp(0.12, 0.88);
      final updated = [
        ...house.exteriorItems,
        PlacedDecorItem(
          instanceId: id,
          catalogId: catalogId,
          category: category,
          x: x,
          y: 0.84,
        ),
      ];
      _saveHouse(house.copyWith(exteriorItems: updated));
    } else {
      final count = house.bedroomItems.length;
      final pos = DreamHouseLogic.clampDecorPosition(
        category,
        Offset(0.18 + (count % 4) * 0.20, category == DecorCategory.wallPicture ? 0.30 : 0.76),
      );
      final updated = [
        ...house.bedroomItems,
        PlacedDecorItem(
          instanceId: id,
          catalogId: catalogId,
          category: category,
          x: pos.dx,
          y: pos.dy,
        ),
      ];
      _saveHouse(house.copyWith(bedroomItems: updated));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlayerState>(
      valueListenable: ProgressService.instance.state,
      builder: (context, playerState, _) {
        final house = DreamHouseState.fromJson(playerState.house);
        final avatar = AvatarConfig.fromJson(playerState.avatar);
        final pet = PetState.fromJson(playerState.pet);

        return GameScaffold(
          title: 'Dream House',
          accentColor: const Color(0xFFFF7AA2),
          maxWidth: 1080,
          actions: [
            IconButton(
              key: const Key('house_avatar_button'),
              tooltip: 'Customize Avatar',
              icon: const Icon(Icons.face_retouching_natural_rounded, size: 28),
              onPressed: () {
                AudioService.instance.playTap();
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  builder: (_) => const AvatarCreatorSheet(),
                );
              },
            ),
          ],
          body: Column(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<HouseScene>(
                    key: const Key('house_scene_selector'),
                    segments: const [
                      ButtonSegment(
                        value: HouseScene.exterior,
                        label: Text('Yard'),
                        icon: Icon(Icons.cottage_rounded),
                      ),
                      ButtonSegment(
                        value: HouseScene.bedroom,
                        label: Text('Bedroom'),
                        icon: Icon(Icons.bed_rounded),
                      ),
                    ],
                    selected: {house.activeScene},
                    onSelectionChanged: (sel) {
                      AudioService.instance.playTap();
                      _saveHouse(house.copyWith(activeScene: sel.first));
                      setState(() => _pose = AvatarPose.standing);
                    },
                  ),
                  FilterChip(
                    key: const Key('house_day_night_toggle'),
                    avatar: Icon(
                      house.isNight
                          ? Icons.nightlight_round
                          : Icons.wb_sunny_rounded,
                      size: 18,
                    ),
                    label: Text(house.isNight ? 'Night' : 'Day'),
                    selected: house.isNight,
                    onSelected: (_) {
                      AudioService.instance.playTap();
                      _saveHouse(house.copyWith(isNight: !house.isNight));
                    },
                  ),
                  FilterChip(
                    key: const Key('house_xmas_lights_toggle'),
                    avatar: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text('Christmas Lights'),
                    selected: house.christmasLightsOn,
                    onSelected: (_) {
                      AudioService.instance.playTap();
                      setState(() => _twinklePhase = (_twinklePhase + 0.2) % 1.0);
                      _saveHouse(
                        house.copyWith(
                          christmasLightsOn: !house.christmasLightsOn,
                        ),
                      );
                    },
                  ),
                  FilterChip(
                    key: const Key('house_decorate_toggle'),
                    avatar: const Icon(Icons.palette_rounded, size: 18),
                    label: Text(_decorateMode ? 'Done' : 'Decorate'),
                    selected: _decorateMode,
                    onSelected: (v) {
                      AudioService.instance.playTap();
                      setState(() {
                        _decorateMode = v;
                        _draggingDecorId = null;
                      });
                    },
                  ),
                  FilterChip(
                    key: const Key('house_twin_toggle'),
                    avatar: const Icon(Icons.people_alt_rounded, size: 18),
                    label: Text(house.twinEnabled ? 'Twin On' : 'Add Twin'),
                    selected: house.twinEnabled,
                    onSelected: (v) {
                      AudioService.instance.playTap();
                      _saveHouse(house.copyWith(twinEnabled: v));
                      if (!v) setState(() => _activeTwin = false);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.45,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final stageSize = Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          );
                          final avatarWidth = stageSize.width * 0.16;
                          final avatarHeight = avatarWidth * 1.5;

                          return GestureDetector(
                            key: const Key('house_stage_gesture'),
                            onTapUp: (details) => _handleStageTap(
                              details.localPosition,
                              stageSize,
                              house,
                            ),
                            onPanStart: _decorateMode
                                ? (d) => _startDecorDrag(
                                    d.localPosition,
                                    stageSize,
                                    house,
                                  )
                                : null,
                            onPanUpdate: _decorateMode
                                ? (d) => _updateDecorDrag(
                                    d.localPosition,
                                    stageSize,
                                    house,
                                  )
                                : null,
                            onPanEnd: _decorateMode
                                ? (_) => setState(() => _draggingDecorId = null)
                                : null,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: house.activeScene ==
                                            HouseScene.exterior
                                        ? ExteriorPainter(
                                            house: house,
                                            twinklePhase: _twinklePhase,
                                          )
                                        : BedroomPainter(
                                            house: house,
                                            twinklePhase: _twinklePhase,
                                          ),
                                  ),
                                ),
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                  left: (_avatarNormPos.dx * stageSize.width) -
                                      avatarWidth / 2,
                                  top: (_avatarNormPos.dy * stageSize.height) -
                                      avatarHeight * 0.88,
                                  width: avatarWidth,
                                  height: avatarHeight,
                                  child: GestureDetector(
                                    onTap: house.twinEnabled
                                        ? () {
                                            AudioService.instance.playTap();
                                            setState(() => _activeTwin = false);
                                          }
                                        : null,
                                    child: AvatarView(
                                      config: avatar,
                                      pose: _pose,
                                      facingLeft: _facingLeft,
                                    ),
                                  ),
                                ),
                                if (house.twinEnabled)
                                  AnimatedPositioned(
                                    duration: const Duration(milliseconds: 280),
                                    curve: Curves.easeOutCubic,
                                    left: (_twinNormPos.dx * stageSize.width) -
                                        avatarWidth / 2,
                                    top: (_twinNormPos.dy * stageSize.height) -
                                        avatarHeight * 0.88,
                                    width: avatarWidth,
                                    height: avatarHeight,
                                    child: GestureDetector(
                                      key: const Key('house_twin_avatar'),
                                      onTap: () {
                                        AudioService.instance.playTap();
                                        setState(() => _activeTwin = true);
                                      },
                                      child: AvatarView(
                                        config: AvatarConfig.fromJson(
                                          house.twinAvatar,
                                        ),
                                        pose: _twinPose,
                                        facingLeft: _twinFacingLeft,
                                      ),
                                    ),
                                  ),
                                if (house.activeScene == HouseScene.bedroom)
                                  Positioned(
                                    right: stageSize.width * 0.05,
                                    bottom: stageSize.height * 0.08,
                                    width: stageSize.width * 0.14,
                                    height: stageSize.width * 0.14,
                                    child: GestureDetector(
                                      key: const Key('house_pet_corner'),
                                      onTap: () {
                                        AudioService.instance.playTap();
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => const PetScreen(),
                                          ),
                                        );
                                      },
                                      child: PetView(pet: pet),
                                    ),
                                  ),
                                if (_pose == AvatarPose.sleeping)
                                  Positioned(
                                    left: (_avatarNormPos.dx * stageSize.width) +
                                        12,
                                    top: (_avatarNormPos.dy * stageSize.height) -
                                        avatarHeight * 0.95,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Zzz...',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: MaeveTheme.purple,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              if (_decorateMode) ...[
                const SizedBox(height: 10),
                _DecorateTray(
                  house: house,
                  onAddDecor: (id, cat) => _addDecor(house, id, cat),
                  onUpdateHouse: _saveHouse,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DecorateTray extends StatelessWidget {
  const _DecorateTray({
    required this.house,
    required this.onAddDecor,
    required this.onUpdateHouse,
  });

  final DreamHouseState house;
  final void Function(String catalogId, DecorCategory category) onAddDecor;
  final ValueChanged<DreamHouseState> onUpdateHouse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: house.activeScene == HouseScene.exterior
              ? [
                  ActionChip(
                    key: const Key('decor_add_tulip'),
                    avatar: const Icon(Icons.local_florist_rounded),
                    label: const Text('+ Tulip'),
                    onPressed: () =>
                        onAddDecor('tulip', DecorCategory.yardFlower),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    key: const Key('decor_add_sunflower'),
                    avatar: const Icon(Icons.wb_sunny_rounded),
                    label: const Text('+ Sunflower'),
                    onPressed: () =>
                        onAddDecor('sunflower', DecorCategory.yardFlower),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.light_mode_rounded),
                    label: Text('Lights: ${house.lightStyle.label}'),
                    onPressed: () {
                      final next = ChristmasLightStyle.values[
                          (house.lightStyle.index + 1) %
                              ChristmasLightStyle.values.length];
                      onUpdateHouse(house.copyWith(lightStyle: next));
                    },
                  ),
                ]
              : [
                  ActionChip(
                    key: const Key('decor_add_plant'),
                    avatar: const Icon(Icons.park_rounded),
                    label: const Text('+ Plant'),
                    onPressed: () =>
                        onAddDecor('plant_monstera', DecorCategory.pottedPlant),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    key: const Key('decor_add_picture'),
                    avatar: const Icon(Icons.image_rounded),
                    label: const Text('+ Picture'),
                    onPressed: () =>
                        onAddDecor('pic_star', DecorCategory.wallPicture),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    key: const Key('decor_bed_frame_chip'),
                    avatar: const Icon(Icons.king_bed_rounded),
                    label: Text('Frame: ${house.bedFrame.label}'),
                    onPressed: () {
                      final next = BedFrameId.values[
                          (house.bedFrame.index + 1) % BedFrameId.values.length];
                      onUpdateHouse(house.copyWith(bedFrame: next));
                    },
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.bed_rounded),
                    label: Text('Bed: ${house.beddingTheme.label}'),
                    onPressed: () {
                      final next = BeddingThemeId.values[
                          (house.beddingTheme.index + 1) %
                              BeddingThemeId.values.length];
                      onUpdateHouse(house.copyWith(beddingTheme: next));
                    },
                  ),
                ],
        ),
      ),
    );
  }
}
