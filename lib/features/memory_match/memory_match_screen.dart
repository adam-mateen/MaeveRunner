import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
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
    _CardSymbol(Icons.bolt_rounded, Color(0xFFF39C12), 'Lightning'),
    _CardSymbol(Icons.bedtime_rounded, Color(0xFF6C5CE7), 'Moon'),
    _CardSymbol(Icons.anchor_rounded, Color(0xFF2D3436), 'Anchor'),
    _CardSymbol(Icons.bug_report_rounded, Color(0xFF27AE60), 'Bug'),
    _CardSymbol(Icons.sports_soccer_rounded, Color(0xFFD63031), 'Soccer'),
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

    AudioService.instance.playFlip();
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
      AudioService.instance.playMatch();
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
        AudioService.instance.playWrong();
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
          onPressed: () {
            AudioService.instance.playTap();
            _startNewGame();
          },
        ),
      ],
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<MemoryDifficulty>(
              key: const Key('memory_difficulty_selector'),
              segments: [
                for (final diff in MemoryDifficulty.values)
                  ButtonSegment(value: diff, label: Text(diff.label)),
              ],
              selected: {_difficulty},
              onSelectionChanged: (sel) {
                AudioService.instance.playTap();
                setState(() => _difficulty = sel.first);
                _startNewGame();
              },
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              Chip(
                avatar: const Icon(Icons.touch_app_rounded, size: 18),
                label: Text('Moves: $_moves'),
              ),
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
                const spacing = 8.0;
                final cardWidth =
                    (constraints.maxWidth - (cols - 1) * spacing) / cols;
                final cardHeight =
                    (constraints.maxHeight - (rows - 1) * spacing) / rows;
                final aspectRatio = (cardWidth / cardHeight).clamp(0.72, 1.35);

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
                        child: GestureDetector(
                          key: Key('memory_card_$index'),
                          onTap: () => _onCardTap(index),
                          child: _FlipCardView(
                            showFront: showFront,
                            isMatched: card.isMatched,
                            symbol: sym,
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

class _FlipCardView extends StatelessWidget {
  const _FlipCardView({
    required this.showFront,
    required this.isMatched,
    required this.symbol,
  });

  final bool showFront;
  final bool isMatched;
  final _CardSymbol symbol;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: showFront ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      builder: (context, value, _) {
        final angle = value * math.pi;
        final isFrontSide = angle >= math.pi / 2;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateY(angle);

        return Transform(
          alignment: Alignment.center,
          transform: transform,
          child: isFrontSide
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(-1.0, 1.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isMatched
                            ? [
                                symbol.color.withValues(alpha: 0.22),
                                symbol.color.withValues(alpha: 0.10),
                              ]
                            : [Colors.white, const Color(0xFFF6F7FB)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isMatched
                            ? symbol.color.withValues(alpha: 0.7)
                            : Colors.grey.shade200,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isMatched
                              ? symbol.color.withValues(alpha: 0.25)
                              : Colors.black12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SizedBox.expand(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Icon(
                            symbol.icon,
                            color: symbol.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFA07AE0), MaeveTheme.purple],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF633FA3),
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: SizedBox.expand(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
