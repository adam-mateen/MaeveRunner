import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/avatar_renderer.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import '../avatar/avatar_models.dart';
import 'hair_salon_logic.dart';

class HairSalonScreen extends StatefulWidget {
  const HairSalonScreen({super.key});

  @override
  State<HairSalonScreen> createState() => _HairSalonScreenState();
}

class _HairSalonScreenState extends State<HairSalonScreen> {
  static const List<int> _dyePalette = [
    0xFF6B4226,
    0xFF2B2D42,
    0xFFE9B949,
    0xFFD97757,
    0xFFFF5D8F,
    0xFF8B5CF6,
    0xFF4ECDC4,
    0xFF4D96FF,
  ];

  static const List<(String, String)> _accessories = [
    ('none', 'None'),
    ('pink_bow', 'Pink Bow'),
    ('star_clip', 'Star Clip'),
    ('crown', 'Crown'),
    ('butterfly_clip', 'Butterfly'),
  ];

  HairTool _activeTool = HairTool.cut;
  int _selectedDye = _dyePalette[4];
  bool _challengeMode = false;
  int _challengeIndex = 0;
  late HairDesign _draft;
  late AvatarConfig _previewAvatar;
  final List<HairDesign> _undoStack = [];
  DateTime _lastStrokeApply = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _previewAvatar =
        AvatarConfig.fromJson(ProgressService.instance.state.value.avatar);
    _draft = _previewAvatar.hair;
  }

  void _applyActiveTool({bool force = false}) {
    final now = DateTime.now();
    if (!force && now.difference(_lastStrokeApply).inMilliseconds < 180) {
      return;
    }
    _lastStrokeApply = now;
    _undoStack.add(_draft);
    if (_undoStack.length > 15) _undoStack.removeAt(0);

    if (_activeTool == HairTool.cut) {
      AudioService.instance.playFlip();
    } else if (_activeTool == HairTool.grow || _activeTool == HairTool.sparkle) {
      AudioService.instance.playMatch();
    } else {
      AudioService.instance.playTap();
    }

    final next = HairSalonLogic.applyTool(
      _draft,
      _activeTool,
      dyeColorValue: _selectedDye,
    );
    setState(() {
      _draft = next;
      _previewAvatar = _previewAvatar.copyWith(hair: next);
    });
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    AudioService.instance.playTap();
    final prev = _undoStack.removeLast();
    setState(() {
      _draft = prev;
      _previewAvatar = _previewAvatar.copyWith(hair: prev);
    });
  }

  void _saveAndWear() {
    final cur = ProgressService.instance.state.value;
    final currentAvatar = AvatarConfig.fromJson(cur.avatar);
    final updatedAvatar = HairSalonLogic.saveAndWearHair(currentAvatar, _draft);
    ProgressService.instance.updateState(
      cur.copyWith(avatar: updatedAvatar.toJson()),
    );
    final challenge = HairSalonLogic.challenges[_challengeIndex];
    final stars = _challengeMode
        ? (HairSalonLogic.matchesChallenge(_draft, challenge) ? 3 : 2)
        : 3;
    final reward = ProgressService.instance.recordGameReward(
      affinity: AffinityTag.glam,
      stars: stars,
      baseCoins: 6,
    );

    showCelebrationDialog(
      context: context,
      title: 'Fabulous Hair!',
      message: 'Your Avatar is rocking her new hairstyle!',
      accentColor: const Color(0xFFA855F7),
      stars: stars,
      reward: reward,
      onPlayAgain: () {
        if (_challengeMode) {
          setState(() {
            _challengeIndex =
                (_challengeIndex + 1) % HairSalonLogic.challenges.length;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Hair Salon',
      accentColor: const Color(0xFFA855F7),
      maxWidth: 980,
      actions: [
        IconButton(
          key: const Key('salon_undo_button'),
          tooltip: 'Undo',
          icon: const Icon(Icons.undo_rounded, size: 28),
          onPressed: _undoStack.isEmpty ? null : _undo,
        ),
      ],
      body: Column(
        children: [
          const Text(
            'Pick a tool, then tap or drag across the hair!',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 680;
                final stage = GestureDetector(
                  key: const Key('salon_hair_canvas'),
                  onTap: () => _applyActiveTool(force: true),
                  onPanUpdate: (_) => _applyActiveTool(),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF7F2FF), Color(0xFFFFF3F8)],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: const Color(0xFFE4D7FA),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 200 / 300,
                        child: AvatarView(config: _previewAvatar),
                      ),
                    ),
                  ),
                );

                final dock = Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final tool in HairTool.values)
                                    ChoiceChip(
                                      key: Key('hair_tool_${tool.name}'),
                                      label: Text(tool.label),
                                      selected: _activeTool == tool,
                                      onSelected: (_) {
                                        AudioService.instance.playTap();
                                        setState(() => _activeTool = tool);
                                        if (tool == HairTool.sparkle) {
                                          _applyActiveTool(force: true);
                                        }
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text('Hair Dye Colors',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final c in _dyePalette)
                                    GestureDetector(
                                      key: Key('hair_dye_$c'),
                                      onTap: () {
                                        setState(() {
                                          _selectedDye = c;
                                          _activeTool = HairTool.dye;
                                        });
                                        _applyActiveTool(force: true);
                                      },
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: Color(c),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: _draft.primaryColorValue == c
                                                ? MaeveTheme.ink
                                                : Colors.grey.shade300,
                                            width: _draft.primaryColorValue == c
                                                ? 3
                                                : 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text('Highlights',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ActionChip(
                                    key: const Key('hair_highlight_clear'),
                                    label: const Text('None'),
                                    onPressed: () {
                                      AudioService.instance.playTap();
                                      final next =
                                          _draft.copyWith(clearHighlight: true);
                                      setState(() {
                                        _draft = next;
                                        _previewAvatar =
                                            _previewAvatar.copyWith(hair: next);
                                      });
                                    },
                                  ),
                                  for (final c in _dyePalette)
                                    GestureDetector(
                                      key: Key('hair_highlight_$c'),
                                      onTap: () {
                                        AudioService.instance.playTap();
                                        final next = _draft.copyWith(
                                          highlightColorValue: c,
                                        );
                                        setState(() {
                                          _draft = next;
                                          _previewAvatar = _previewAvatar
                                              .copyWith(hair: next);
                                        });
                                      },
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Color(c),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color:
                                                _draft.highlightColorValue == c
                                                    ? MaeveTheme.ink
                                                    : Colors.grey.shade300,
                                            width:
                                                _draft.highlightColorValue == c
                                                    ? 3
                                                    : 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text('Hair Clips & Bows',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final (id, label) in _accessories)
                                    ChoiceChip(
                                      key: Key('hair_acc_$id'),
                                      label: Text(label),
                                      selected: _draft.accessoryId == id,
                                      onSelected: (_) {
                                        AudioService.instance.playTap();
                                        final next =
                                            _draft.copyWith(accessoryId: id);
                                        setState(() {
                                          _draft = next;
                                          _previewAvatar = _previewAvatar
                                              .copyWith(hair: next);
                                        });
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              FilterChip(
                                key: const Key('hair_challenge_toggle'),
                                avatar: const Icon(
                                  Icons.emoji_events_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  _challengeMode
                                      ? 'Order: ${HairSalonLogic.challenges[_challengeIndex].title}'
                                      : 'Salon Challenge',
                                ),
                                selected: _challengeMode,
                                onSelected: (v) {
                                  AudioService.instance.playTap();
                                  setState(() => _challengeMode = v);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('salon_save_button'),
                        onPressed: _saveAndWear,
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: const Text('Save & Wear!'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA855F7),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                );

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(flex: 5, child: stage),
                      const SizedBox(width: 16),
                      Expanded(flex: 5, child: dock),
                    ],
                  );
                }
                return Column(
                  children: [
                    Expanded(flex: 5, child: stage),
                    const SizedBox(height: 10),
                    Expanded(flex: 5, child: dock),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
