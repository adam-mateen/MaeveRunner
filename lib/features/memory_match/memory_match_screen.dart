import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../app/theme.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import 'memory_match_logic.dart';

class _CardSymbol {
  const _CardSymbol(this.icon, this.color, this.label);
  final IconData icon;
  final Color color;
  final String label;
}

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  static const List<_CardSymbol> _symbols = [
    _CardSymbol(Icons.pets_rounded, Color(0xFFFF6B6B), 'Paw'),
    _CardSymbol(Icons.wb_sunny_rounded, Color(0xFFFF9F1C), 'Sun'),
    _CardSymbol(Icons.star_rounded, Color(0xFF845EC2), 'Star'),
    _CardSymbol(Icons.favorite_rounded, Color(0xFFE84393), 'Heart'),
    _CardSymbol(Icons.rocket_launch_rounded, Color(0xFF4D96FF), 'Rocket'),
    _CardSymbol(Icons.local_florist_rounded, Color(0xFF2EC4B6), 'Flower'),
    _CardSymbol(Icons.music_note_rounded, Color(0xFF00B894), 'Music'),
    _CardSymbol(Icons.cake_rounded, Color(0xFFFF7675), 'Cake'),
    _CardSymbol(Icons.directions_car_rounded, Color(0xFF0984E3), 'Car'),
    _CardSymbol(Icons.ac_unit_rounded, Color(0xFF00CEC9), 'Snowflake'),
  ];

  MemoryDifficulty _difficulty = MemoryDifficulty.easy;
  late List<MemoryCardItem> _cards;
  int? _firstIndex;
  bool _isChecking = false;
  int _moves = 0;
  int _matches = 0;
  Timer? _flipBackTimer;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  @override
  void dispose() {
    _flipBackTimer?.cancel();
    super.dispose();
  }

  void _startNewGame() {
    _flipBackTimer?.cancel();
    setState(() {
      _cards = MemoryMatchLogic.createDeck(_difficulty);
      _firstIndex = null;
      _isChecking = false;
      _moves = 0;
      _matches = 0;
    });
  }

  void _onCardTap(int index) {
    if (_isChecking) return;
    final tapped = _cards[index];
    if (tapped.isFaceUp || tapped.isMatched) return;

    setState(() {
      _cards[index] = tapped.copyWith(isFaceUp: true);
    });

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    final firstIdx = _firstIndex!;
    _firstIndex = null;
    _moves++;

    if (_cards[firstIdx].pairId == _cards[index].pairId) {
      setState(() {
        _cards[firstIdx] = _cards[firstIdx].copyWith(isMatched: true);
        _cards[index] = _cards[index].copyWith(isMatched: true);
        _matches++;
      });

      if (_matches == _difficulty.pairCount) {
        final stars = MemoryMatchLogic.calculateStars(
          _moves,
          _difficulty.pairCount,
        );
        Future<void>.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          showCelebrationDialog(
            context: context,
            title: 'You Matched All Pairs!',
            message: 'Finished in $_moves moves!',
            accentColor: MaeveTheme.purple,
            stars: stars,
            onPlayAgain: _startNewGame,
          );
        });
      }
    } else {
      setState(() => _isChecking = true);
      _flipBackTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _cards[firstIdx] = _cards[firstIdx].copyWith(isFaceUp: false);
          _cards[index] = _cards[index].copyWith(isFaceUp: false);
          _isChecking = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Memory Match',
      accentColor: MaeveTheme.purple,
      actions: [
        IconButton(
          key: const Key('memory_reset_button'),
          tooltip: 'New Game',
          icon: const Icon(Icons.refresh_rounded, size: 28),
          onPressed: _startNewGame,
        ),
      ],
      body: Column(
        children: [
          SegmentedButton<MemoryDifficulty>(
            key: const Key('memory_difficulty_selector'),
            segments: [
              for (final diff in MemoryDifficulty.values)
                ButtonSegment(value: diff, label: Text(diff.label)),
            ],
            selected: {_difficulty},
            onSelectionChanged: (sel) {
              setState(() => _difficulty = sel.first);
              _startNewGame();
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Chip(
                avatar: const Icon(Icons.touch_app_rounded, size: 18),
                label: Text('Moves: $_moves'),
              ),
              const SizedBox(width: 12),
              Chip(
                avatar: const Icon(Icons.check_circle_rounded, size: 18),
                label: Text('Pairs: $_matches / ${_difficulty.pairCount}'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = _difficulty.cols;
                final rows = _difficulty.rows;
                final spacing = 10.0;
                final cardWidth =
                    (constraints.maxWidth - (cols - 1) * spacing) / cols;
                final cardHeight =
                    (constraints.maxHeight - (rows - 1) * spacing) / rows;
                final aspectRatio = (cardWidth / cardHeight).clamp(0.75, 1.35);

                return Center(
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _cards.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      childAspectRatio: aspectRatio,
                    ),
                    itemBuilder: (context, index) {
                      final card = _cards[index];
                      final sym = _symbols[card.pairId % _symbols.length];
                      final showFront = card.isFaceUp || card.isMatched;

                      return Semantics(
                        label: showFront ? sym.label : 'Hidden card',
                        button: true,
                        child: Material(
                          color: showFront
                              ? (card.isMatched
                                  ? sym.color.withValues(alpha: 0.16)
                                  : Colors.white)
                              : MaeveTheme.purple,
                          borderRadius: BorderRadius.circular(18),
                          elevation: showFront ? 2 : 4,
                          child: InkWell(
                            key: Key('memory_card_$index'),
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _onCardTap(index),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: showFront
                                  ? Center(
                                      key: ValueKey('front_${card.id}'),
                                      child: Icon(
                                        sym.icon,
                                        color: sym.color,
                                        size: 38,
                                      ),
                                    )
                                  : Center(
                                      key: ValueKey('back_${card.id}'),
                                      child: Icon(
                                        Icons.question_mark_rounded,
                                        color: Colors.white
                                            .withValues(alpha: 0.85),
                                        size: 30,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
