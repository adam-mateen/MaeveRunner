import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/avatar_renderer.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import '../avatar/avatar_models.dart';
import 'fashion_logic.dart';

class FashionStudioScreen extends StatefulWidget {
  const FashionStudioScreen({super.key});

  @override
  State<FashionStudioScreen> createState() => _FashionStudioScreenState();
}

class _FashionStudioScreenState extends State<FashionStudioScreen> {
  static const List<int> _palette = [
    0xFFFF6B6B,
    0xFFFF5D8F,
    0xFF8B5CF6,
    0xFF4D96FF,
    0xFF4ECDC4,
    0xFF6BCB77,
    0xFFFFD166,
    0xFFFF9F1C,
    0xFFFFFFFF,
    0xFF2B2D42,
  ];

  bool _challengeMode = false;
  int _challengeIndex = 0;
  int _toolTab = 0; // 0: Cut, 1: Color, 2: Pattern, 3: Patch
  late ShirtDesign _draft;
  late AvatarConfig _previewAvatar;

  @override
  void initState() {
    super.initState();
    _previewAvatar =
        AvatarConfig.fromJson(ProgressService.instance.state.value.avatar);
    _draft = _previewAvatar.shirt;
  }

  void _updateDraft(ShirtDesign next) {
    AudioService.instance.playTap();
    setState(() {
      _draft = next;
      _previewAvatar = _previewAvatar.copyWith(shirt: next);
    });
  }

  void _saveAndWear() {
    final cur = ProgressService.instance.state.value;
    final currentAvatar = AvatarConfig.fromJson(cur.avatar);
    final updatedAvatar = FashionLogic.saveAndWearShirt(currentAvatar, _draft);
    ProgressService.instance.updateState(
      cur.copyWith(avatar: updatedAvatar.toJson()),
    );

    final challenge = FashionLogic.challenges[_challengeIndex];
    final stars = _challengeMode
        ? (FashionLogic.matchesChallenge(_draft, challenge) ? 3 : 2)
        : 3;
    final reward = ProgressService.instance.recordGameReward(
      affinity: AffinityTag.glam,
      stars: stars,
      baseCoins: 6,
    );

    showCelebrationDialog(
      context: context,
      title: 'Fashion Saved!',
      message: 'Your Avatar is now wearing your custom ${_draft.cut.label}!',
      accentColor: const Color(0xFFEC4899),
      stars: stars,
      reward: reward,
      onPlayAgain: () {
        if (_challengeMode) {
          setState(() {
            _challengeIndex =
                (_challengeIndex + 1) % FashionLogic.challenges.length;
          });
        }
      },
    );
  }

  void _openCloset() {
    AudioService.instance.playTap();
    final saved = AvatarConfig.fromJson(
      ProgressService.instance.state.value.avatar,
    ).savedShirts;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Closet (${saved.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              if (saved.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Save a shirt design first to fill your closet!'),
                )
              else
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: saved.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, idx) {
                      final s = saved[idx];
                      return ActionChip(
                        key: Key('closet_shirt_$idx'),
                        avatar: CircleAvatar(
                          backgroundColor: Color(s.baseColorValue),
                        ),
                        label: Text('${s.cut.label} • ${s.pattern.label}'),
                        onPressed: () {
                          _updateDraft(s);
                          Navigator.of(ctx).pop();
                        },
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

  @override
  Widget build(BuildContext context) {
    final challenge = FashionLogic.challenges[_challengeIndex];

    return GameScaffold(
      title: 'Fashion Studio',
      accentColor: const Color(0xFFEC4899),
      maxWidth: 980,
      body: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<bool>(
                key: const Key('fashion_mode_selector'),
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Free Design'),
                    icon: Icon(Icons.brush_rounded),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Challenge'),
                    icon: Icon(Icons.emoji_events_rounded),
                  ),
                ],
                selected: {_challengeMode},
                onSelectionChanged: (sel) {
                  AudioService.instance.playTap();
                  setState(() => _challengeMode = sel.first);
                },
              ),
              ActionChip(
                key: const Key('fashion_closet_button'),
                avatar: const Icon(Icons.checkroom_rounded, size: 18),
                label: const Text('My Closet'),
                onPressed: _openCloset,
              ),
            ],
          ),
          if (_challengeMode) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: FashionLogic.matchesChallenge(_draft, challenge)
                      ? MaeveTheme.green
                      : const Color(0xFFEC4899),
                  width: 2,
                ),
              ),
              child: Text(
                'Order: ${challenge.title} (${challenge.requiredCut.label} • ${challenge.requiredPattern.label}${challenge.requiredDecal != null ? ' • ${challenge.requiredDecal!.label}' : ''})',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: MaeveTheme.ink,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 680;
                final preview = Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFF3F8), Color(0xFFF3EEFF)],
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: const Color(0xFFF4C2D7),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 200 / 300,
                      child: AvatarView(config: _previewAvatar),
                    ),
                  ),
                );

                final controls = Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 0, label: Text('Cut')),
                          ButtonSegment(value: 1, label: Text('Color')),
                          ButtonSegment(value: 2, label: Text('Pattern')),
                          ButtonSegment(value: 3, label: Text('Patch')),
                        ],
                        selected: {_toolTab},
                        onSelectionChanged: (s) {
                          AudioService.instance.playTap();
                          setState(() => _toolTab = s.first);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: SingleChildScrollView(
                          child: _buildToolOptions(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('fashion_save_button'),
                        onPressed: _saveAndWear,
                        icon: const Icon(Icons.checkroom_rounded),
                        label: const Text('Save & Wear!'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEC4899),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                );

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(flex: 5, child: preview),
                      const SizedBox(width: 16),
                      Expanded(flex: 5, child: controls),
                    ],
                  );
                }
                return Column(
                  children: [
                    Expanded(flex: 5, child: preview),
                    const SizedBox(height: 10),
                    Expanded(flex: 5, child: controls),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolOptions() {
    switch (_toolTab) {
      case 0:
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final cut in ShirtCut.values)
              ChoiceChip(
                key: Key('shirt_cut_${cut.name}'),
                label: Text(cut.label),
                selected: _draft.cut == cut,
                onSelected: (_) => _updateDraft(_draft.copyWith(cut: cut)),
              ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Base Color',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final c in _palette)
                  _SwatchCircle(
                    color: Color(c),
                    selected: _draft.baseColorValue == c,
                    onTap: () =>
                        _updateDraft(_draft.copyWith(baseColorValue: c)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('Pattern / Trim Color',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final c in _palette)
                  _SwatchCircle(
                    color: Color(c),
                    selected: _draft.accentColorValue == c,
                    onTap: () =>
                        _updateDraft(_draft.copyWith(accentColorValue: c)),
                  ),
              ],
            ),
          ],
        );
      case 2:
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final pat in ShirtPattern.values)
              ChoiceChip(
                key: Key('shirt_pattern_${pat.name}'),
                label: Text(pat.label),
                selected: _draft.pattern == pat,
                onSelected: (_) => _updateDraft(_draft.copyWith(pattern: pat)),
              ),
          ],
        );
      default:
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final dec in ShirtDecal.values)
              ChoiceChip(
                key: Key('shirt_decal_${dec.name}'),
                label: Text(dec.label),
                selected: _draft.decal == dec,
                onSelected: (_) => _updateDraft(_draft.copyWith(decal: dec)),
              ),
          ],
        );
    }
  }
}

class _SwatchCircle extends StatelessWidget {
  const _SwatchCircle({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? MaeveTheme.ink : Colors.grey.shade300,
            width: selected ? 3.5 : 1.5,
          ),
        ),
      ),
    );
  }
}
