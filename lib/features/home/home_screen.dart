import 'package:material_ui/material_ui.dart';

import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/avatar_renderer.dart';
import '../../shared/widgets/star_coin_pill.dart';
import '../../shared/widgets/toy_button.dart';
import '../avatar/avatar_models.dart';
import '../dream_house/dream_house_screen.dart';
import '../fashion_studio/fashion_studio_screen.dart';
import '../hair_salon/hair_salon_screen.dart';
import '../maze/maze_screen.dart';
import '../memory_match/memory_match_screen.dart';
import '../pet/pet_logic.dart';
import '../pet/pet_screen.dart';
import '../spelling_test/spelling_test_screen.dart';
import '../tic_tac_toe/tic_tac_toe_screen.dart';

enum _HubTab { miniGames, myWorld }

class _GameItem {
  const _GameItem({
    required this.cardKey,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
    this.badgeAsset,
  });

  final Key cardKey;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;
  final String? badgeAsset;
}

/// Main game hub for MaeveRunner, responsive across phones and tablets.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _HubTab _activeTab = _HubTab.miniGames;

  static final List<_GameItem> _games = [
    _GameItem(
      cardKey: const Key('game_card_tic_tac_toe'),
      title: 'Tic-Tac-Toe',
      subtitle: 'Bunny vs. Bear Picnic',
      icon: Icons.grid_3x3_rounded,
      color: const Color(0xFFFF5D8F),
      badgeAsset: 'assets/images/ttt/bunny_x.jpg',
      builder: (_) => const TicTacToeScreen(),
    ),
    _GameItem(
      cardKey: const Key('game_card_memory_match'),
      title: 'Memory Match',
      subtitle: 'Enchanted Sticker Tin',
      icon: Icons.style_rounded,
      color: const Color(0xFF8B5CF6),
      badgeAsset: 'assets/images/memory/unicorn.png',
      builder: (_) => const MemoryMatchScreen(),
    ),
    _GameItem(
      cardKey: const Key('game_card_maze'),
      title: 'Maze Runner',
      subtitle: 'Secret Garden Quest',
      icon: Icons.route_rounded,
      color: const Color(0xFF3D7A5A),
      builder: (_) => const MazeScreen(),
    ),
    _GameItem(
      cardKey: const Key('game_card_spelling'),
      title: 'Spelling Test',
      subtitle: "Pip's Word Storybook",
      icon: Icons.abc_rounded,
      color: const Color(0xFF4D96FF),
      badgeAsset: 'assets/images/spelling_mascot/pip_curious.jpg',
      builder: (_) => const SpellingTestScreen(),
    ),
    _GameItem(
      cardKey: const Key('game_card_fashion_studio'),
      title: 'Fashion Studio',
      subtitle: 'Design Custom Shirts',
      icon: Icons.checkroom_rounded,
      color: const Color(0xFFEC4899),
      builder: (_) => const FashionStudioScreen(),
    ),
    _GameItem(
      cardKey: const Key('game_card_hair_salon'),
      title: 'Hair Salon',
      subtitle: 'Cut, Curl & Color Hair',
      icon: Icons.content_cut_rounded,
      color: const Color(0xFFA855F7),
      builder: (_) => const HairSalonScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF8EE),
              Color(0xFFFFF0DC),
              Color(0xFFEAF7FF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ValueListenableBuilder<PlayerState>(
                          valueListenable: ProgressService.instance.state,
                          builder: (context, ps, _) {
                            final avatar = AvatarConfig.fromJson(ps.avatar);
                            return GestureDetector(
                              key: const Key('home_avatar_badge'),
                              onTap: () {
                                AudioService.instance.playTap();
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const DreamHouseScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFFF7AA2),
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: AvatarView(
                                    config: avatar,
                                    headOnly: true,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        const StarCoinPill(),
                        const Spacer(),
                        LayoutBuilder(
                          builder: (context, _) {
                            final isWide =
                                MediaQuery.sizeOf(context).width >= 480;
                            return AudioControlsBar(showTrackLabel: isWide);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFE082), MaeveTheme.sunny],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFFE0A800),
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.rocket_launch_rounded,
                            color: MaeveTheme.ink,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MaeveRunner',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: MaeveTheme.ink,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              Text(
                                'Pick a game or visit your world!',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: SegmentedButton<_HubTab>(
                        key: const Key('home_tab_selector'),
                        segments: const [
                          ButtonSegment(
                            value: _HubTab.miniGames,
                            label: Text('Mini-Games'),
                            icon: Icon(Icons.videogame_asset_rounded),
                          ),
                          ButtonSegment(
                            value: _HubTab.myWorld,
                            label: Text('My World'),
                            icon: Icon(Icons.home_rounded),
                          ),
                        ],
                        selected: {_activeTab},
                        onSelectionChanged: (sel) {
                          AudioService.instance.playTap();
                          setState(() => _activeTab = sel.first);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _activeTab == _HubTab.miniGames
                          ? _buildMiniGamesGrid()
                          : _buildMyWorldView(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniGamesGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 680;
        final crossAxisCount = isTablet ? 2 : 1;

        return GridView.builder(
          itemCount: _games.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            mainAxisExtent: isTablet ? 168 : 136,
          ),
          itemBuilder: (context, index) {
            return _GameHubCard(game: _games[index]);
          },
        );
      },
    );
  }

  Widget _buildMyWorldView() {
    return ValueListenableBuilder<PlayerState>(
      valueListenable: ProgressService.instance.state,
      builder: (context, playerState, _) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final isTablet = constraints.maxWidth >= 680;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: isTablet
                            ? (constraints.maxWidth - 16) / 2
                            : constraints.maxWidth,
                        height: 154,
                        child: _WorldPreviewCard(
                          cardKey: const Key('world_card_house'),
                          title: 'Dream House',
                          subtitle: 'Avatar, Bedroom & Christmas Lights',
                          icon: Icons.cottage_rounded,
                          color: const Color(0xFFFF7AA2),
                          onTap: () {
                            AudioService.instance.playTap();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DreamHouseScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        width: isTablet
                            ? (constraints.maxWidth - 16) / 2
                            : constraints.maxWidth,
                        height: 154,
                        child: _WorldPreviewCard(
                          cardKey: const Key('world_card_pet'),
                          title: 'Pet Nest',
                          subtitle: () {
                            final pet = PetState.fromJson(playerState.pet);
                            if (pet.stage == PetStage.egg) {
                              return 'Mystery Egg (${pet.eggWarmth}% warm)';
                            }
                            return '${pet.name} • ${pet.species.label}';
                          }(),
                          icon: Icons.pets_rounded,
                          color: const Color(0xFF4ECDC4),
                          onTap: () {
                            AudioService.instance.playTap();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PetScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pet Magic Progress (${playerState.gamesPlayed} games played)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: MaeveTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final tag in AffinityTag.values)
                          Chip(
                            avatar: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: MaeveTheme.purple,
                            ),
                            label: Text(
                              '${tag.label}: ${playerState.affinityPoints(tag)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WorldPreviewCard extends StatelessWidget {
  const _WorldPreviewCard({
    required this.cardKey,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final Key cardKey;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ToyCard(
      tapKey: cardKey,
      color: color,
      borderRadius: 28,
      depth: 7,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 36),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.94),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameHubCard extends StatelessWidget {
  const _GameHubCard({required this.game});

  final _GameItem game;

  @override
  Widget build(BuildContext context) {
    return ToyCard(
      tapKey: game.cardKey,
      color: game.color,
      borderRadius: 28,
      depth: 7,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      onTap: () {
        AudioService.instance.playTap();
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: game.builder),
        );
      },
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            padding: EdgeInsets.all(game.badgeAsset != null ? 5 : 0),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
            ),
            child: game.badgeAsset != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      game.badgeAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        game.icon,
                        color: game.color,
                        size: 36,
                      ),
                    ),
                  )
                : Icon(
                    game.icon,
                    color: game.color,
                    size: 38,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  game.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  game.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.94),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.play_circle_fill_rounded,
            color: Colors.white,
            size: 38,
          ),
        ],
      ),
    );
  }
}
