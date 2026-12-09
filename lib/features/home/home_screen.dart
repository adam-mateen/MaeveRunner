import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/toy_button.dart';
import '../maze/maze_screen.dart';
import '../memory_match/memory_match_screen.dart';
import '../spelling_test/spelling_test_screen.dart';
import '../tic_tac_toe/tic_tac_toe_screen.dart';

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
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: AudioControlsBar(showTrackLabel: true),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFE082), MaeveTheme.sunny],
                            ),
                            borderRadius: BorderRadius.circular(20),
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
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MaeveRunner',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: MaeveTheme.ink,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              Text(
                                'Pick a game to play!',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isTablet = constraints.maxWidth >= 680;
                          final crossAxisCount = isTablet ? 2 : 1;

                          return GridView.builder(
                            itemCount: _games.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 18,
                              mainAxisExtent: isTablet ? 168 : 148,
                            ),
                            itemBuilder: (context, index) {
                              final game = _games[index];
                              return _GameHubCard(game: game);
                            },
                          );
                        },
                      ),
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
