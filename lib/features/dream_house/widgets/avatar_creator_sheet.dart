import 'package:material_ui/material_ui.dart';
import '../../../app/audio_service.dart';
import '../../../app/player_state.dart';
import '../../../app/progress_service.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/avatar_renderer.dart';
import '../../avatar/avatar_models.dart';

/// Modal bottom sheet to customize Avatar skin tone, eyes, hair, clothes, and jewelry.
class AvatarCreatorSheet extends StatefulWidget {
  const AvatarCreatorSheet({super.key});

  @override
  State<AvatarCreatorSheet> createState() => _AvatarCreatorSheetState();
}

class _AvatarCreatorSheetState extends State<AvatarCreatorSheet> {
  int _tabIndex = 0;

  static const List<int> _hairPalette = [
    0xFF6B4226, // Chestnut
    0xFF2B2D42, // Midnight
    0xFFE9B949, // Blonde
    0xFFD97757, // Ginger
    0xFFFF5D8F, // Rose Pink
    0xFF8B5CF6, // Lilac
    0xFF4ECDC4, // Mint
    0xFF4D96FF, // Sky Blue
  ];

  static const List<int> _clothPalette = [
    0xFFFF6B6B,
    0xFFFF8FAB,
    0xFF8B5CF6,
    0xFF4D96FF,
    0xFF4ECDC4,
    0xFFFFD166,
    0xFF457B9D,
    0xFF6BCB77,
  ];

  void _updateAvatar(AvatarConfig next) {
    AudioService.instance.playTap();
    final cur = ProgressService.instance.state.value;
    ProgressService.instance.updateState(cur.copyWith(avatar: next.toJson()));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlayerState>(
      valueListenable: ProgressService.instance.state,
      builder: (context, playerState, _) {
        final avatar = AvatarConfig.fromJson(playerState.avatar);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'My Avatar',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: MaeveTheme.ink,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      key: const Key('avatar_sheet_close'),
                      icon: const Icon(Icons.check_circle_rounded,
                          color: MaeveTheme.green, size: 32),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                SizedBox(
                  height: 150,
                  width: 120,
                  child: AvatarView(config: avatar),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Face')),
                      ButtonSegment(value: 1, label: Text('Hair')),
                      ButtonSegment(value: 2, label: Text('Clothes')),
                      ButtonSegment(value: 3, label: Text('Jewelry')),
                    ],
                    selected: {_tabIndex},
                    onSelectionChanged: (s) {
                      AudioService.instance.playTap();
                      setState(() => _tabIndex = s.first);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 165,
                  child: SingleChildScrollView(
                    child: _buildTabContent(avatar),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _prettyName(String raw) {
    final spaced = raw.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (m) => ' ${m.group(1)}',
    );
    return spaced[0].toUpperCase() + spaced.substring(1);
  }

  Widget _buildTabContent(AvatarConfig avatar) {
    switch (_tabIndex) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Skin Tone',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final entry in AvatarConfig.skinTones.entries)
                  _ColorDot(
                    key: Key('skin_${entry.key}'),
                    color: entry.value,
                    selected: avatar.skinToneId == entry.key,
                    onTap: () => _updateAvatar(
                      avatar.copyWith(skinToneId: entry.key),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Eye Color',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final entry in AvatarConfig.eyeColors.entries)
                  _ColorDot(
                    key: Key('eye_${entry.key}'),
                    color: entry.value,
                    selected: avatar.eyeColorId == entry.key,
                    onTap: () => _updateAvatar(
                      avatar.copyWith(eyeColorId: entry.key),
                    ),
                  ),
              ],
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hair Color',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final c in _hairPalette)
                  _ColorDot(
                    color: Color(c),
                    selected: avatar.hair.primaryColorValue == c,
                    onTap: () => _updateAvatar(
                      avatar.copyWith(
                        hair: avatar.hair.copyWith(primaryColorValue: c),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Hair Length & Style',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Short'),
                  selected: avatar.hair.lengthFactor < 0.35,
                  onSelected: (_) => _updateAvatar(
                    avatar.copyWith(
                      hair: avatar.hair.copyWith(lengthFactor: 0.25),
                    ),
                  ),
                ),
                ChoiceChip(
                  label: const Text('Medium'),
                  selected: avatar.hair.lengthFactor >= 0.35 &&
                      avatar.hair.lengthFactor < 0.75,
                  onSelected: (_) => _updateAvatar(
                    avatar.copyWith(
                      hair: avatar.hair.copyWith(lengthFactor: 0.55),
                    ),
                  ),
                ),
                ChoiceChip(
                  label: const Text('Long'),
                  selected: avatar.hair.lengthFactor >= 0.75,
                  onSelected: (_) => _updateAvatar(
                    avatar.copyWith(
                      hair: avatar.hair.copyWith(lengthFactor: 0.92),
                    ),
                  ),
                ),
                ChoiceChip(
                  label: const Text('Curly'),
                  selected: avatar.hair.curliness >= 0.5,
                  onSelected: (_) => _updateAvatar(
                    avatar.copyWith(
                      hair: avatar.hair.copyWith(
                        curliness: avatar.hair.curliness >= 0.5 ? 0.0 : 0.75,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Top Color',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final c in _clothPalette)
                  _ColorDot(
                    color: Color(c),
                    selected: avatar.shirt.baseColorValue == c,
                    onTap: () => _updateAvatar(
                      avatar.copyWith(
                        shirt: avatar.shirt.copyWith(baseColorValue: c),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Bottoms',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final b in BottomStyle.values)
                  ChoiceChip(
                    label: Text(_prettyName(b.name)),
                    selected: avatar.bottomStyle == b,
                    onSelected: (_) =>
                        _updateAvatar(avatar.copyWith(bottomStyle: b)),
                  ),
              ],
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Headwear',
                style: TextStyle(fontWeight: FontWeight.w800)),
            Wrap(
              spacing: 8,
              children: [
                for (final h in HeadwearStyle.values)
                  ChoiceChip(
                    key: Key('headwear_${h.name}'),
                    label: Text(_prettyName(h.name)),
                    selected: avatar.headwear == h,
                    onSelected: (_) =>
                        _updateAvatar(avatar.copyWith(headwear: h)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Necklace',
                style: TextStyle(fontWeight: FontWeight.w800)),
            Wrap(
              spacing: 8,
              children: [
                for (final n in NecklaceStyle.values)
                  ChoiceChip(
                    label: Text(_prettyName(n.name)),
                    selected: avatar.necklace == n,
                    onSelected: (_) =>
                        _updateAvatar(avatar.copyWith(necklace: n)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Earrings',
                style: TextStyle(fontWeight: FontWeight.w800)),
            Wrap(
              spacing: 8,
              children: [
                for (final e in EarringStyle.values)
                  ChoiceChip(
                    label: Text(_prettyName(e.name)),
                    selected: avatar.earring == e,
                    onSelected: (_) =>
                        _updateAvatar(avatar.copyWith(earring: e)),
                  ),
              ],
            ),
          ],
        );
    }
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    super.key,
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
            color: selected ? MaeveTheme.ink : Colors.white,
            width: selected ? 3.5 : 2,
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 2)),
          ],
        ),
      ),
    );
  }
}
