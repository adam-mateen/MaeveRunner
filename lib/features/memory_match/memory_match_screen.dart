import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import 'memory_match_logic.dart';

class _StickerSymbol {
  const _StickerSymbol(this.assetPath, this.accentColor, this.label);
  final String assetPath;
  final Color accentColor;
  final String label;
}

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  static const List<_StickerSymbol> _stickers = [
    _StickerSymbol(
      'assets/images/memory/unicorn.png',
      Color(0xFFEC4899),
      'Unicorn',
    ),
    _StickerSymbol(
      'assets/images/memory/butterfly.png',
      Color(0xFF8B5CF6),
      'Butterfly',
    ),
    _StickerSymbol(
      'assets/images/memory/cupcake.png',
      Color(0xFFFF6B6B),
      'Cupcake',
    ),
    _StickerSymbol(
      'assets/images/memory/strawberry.png',
      Color(0xFFE11D48),
      'Strawberry',
    ),
    _StickerSymbol(
      'assets/images/memory/rainbow.png',
      Color(0xFF0EA5E9),
      'Rainbow',
    ),
    _StickerSymbol(
      'assets/images/memory/rocket.png',
      Color(0xFF3B82F6),
      'Rocket',
    ),
    _StickerSymbol(
      'assets/images/memory/crown.png',
      Color(0xFFF59E0B),
      'Crown',
    ),
    _StickerSymbol(
      'assets/images/memory/teddy.png',
      Color(0xFFD97706),
      'Teddy',
    ),
    _StickerSymbol(
      'assets/images/memory/bunny.png',
      Color(0xFFF472B6),
      'Bunny',
    ),
    _StickerSymbol(
      'assets/images/memory/shell.png',
      Color(0xFF14B8A6),
      'Shell',
    ),
    _StickerSymbol(
      'assets/images/memory/ladybug.png',
      Color(0xFFEF4444),
      'Ladybug',
    ),
    _StickerSymbol('assets/images/memory/star.png', Color(0xFFEAB308), 'Star'),
    _StickerSymbol('assets/images/memory/owl.png', Color(0xFF7C3AED), 'Owl'),
    _StickerSymbol(
      'assets/images/memory/blossom.png',
      Color(0xFFFB7185),
      'Blossom',
    ),
    _StickerSymbol(
      'assets/images/memory/donut.png',
      Color(0xFFEC4899),
      'Donut',
    ),
  ];

  MemoryDifficulty _difficulty = MemoryDifficulty.easy;
  late List<MemoryCardItem> _cards;
  int? _firstIndex;
  bool _isChecking = false;
  int _moves = 0;
  int _matches = 0;
  int _streak = 0;
  final Set<int> _wigglingIndices = {};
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
      _streak = 0;
      _wigglingIndices.clear();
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
        _streak++;
      });

      if (_matches == _difficulty.pairCount) {
        final stars = MemoryMatchLogic.calculateStars(
          _moves,
          _difficulty.pairCount,
        );
        final reward = ProgressService.instance.recordGameReward(
          affinity: AffinityTag.mystic,
          stars: stars,
          baseCoins: 6 + _difficulty.pairCount ~/ 2,
        );
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          if (!mounted) return;
          showCelebrationDialog(
            context: context,
            title: 'You Matched All Pairs!',
            message: 'Finished in $_moves moves!',
            accentColor: const Color(0xFF8B5CF6),
            stars: stars,
            reward: reward,
            onPlayAgain: _startNewGame,
          );
        });
      }
    } else {
      setState(() {
        _isChecking = true;
        _streak = 0;
        _wigglingIndices
          ..clear()
          ..addAll([firstIdx, index]);
      });
      _flipBackTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        AudioService.instance.playWrong();
        setState(() {
          _cards[firstIdx] = _cards[firstIdx].copyWith(isFaceUp: false);
          _cards[index] = _cards[index].copyWith(isFaceUp: false);
          _wigglingIndices.clear();
          _isChecking = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Memory Match',
      accentColor: const Color(0xFF8B5CF6),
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
              if (_streak >= 2)
                Chip(
                  backgroundColor: MaeveTheme.sunny,
                  avatar: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 18,
                    color: MaeveTheme.ink,
                  ),
                  label: Text(
                    'x$_streak Streak!',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: MaeveTheme.ink,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFF3F6), Color(0xFFEDE7FF)],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFF7D6E0), width: 2),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cols = _difficulty.cols;
                  final rows = _difficulty.rows;
                  const spacing = 8.0;
                  final cardWidth =
                      (constraints.maxWidth - (cols - 1) * spacing) / cols;
                  final cardHeight =
                      (constraints.maxHeight - (rows - 1) * spacing) / rows;
                  final aspectRatio = (cardWidth / cardHeight).clamp(
                    0.72,
                    1.35,
                  );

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
                        final sym = _stickers[card.pairId % _stickers.length];
                        final showFront = card.isFaceUp || card.isMatched;

                        return Semantics(
                          label: showFront ? sym.label : 'Hidden card',
                          button: true,
                          child: GestureDetector(
                            key: Key('memory_card_$index'),
                            onTap: () => _onCardTap(index),
                            child: _StickerFlipCard(
                              showFront: showFront,
                              isMatched: card.isMatched,
                              isWiggling: _wigglingIndices.contains(index),
                              sticker: sym,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StickerFlipCard extends StatelessWidget {
  const _StickerFlipCard({
    required this.showFront,
    required this.isMatched,
    required this.isWiggling,
    required this.sticker,
  });

  final bool showFront;
  final bool isMatched;
  final bool isWiggling;
  final _StickerSymbol sticker;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: isWiggling ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 280),
      builder: (context, wiggle, child) {
        final dx = isWiggling ? math.sin(wiggle * math.pi * 4) * 5.0 : 0.0;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: TweenAnimationBuilder<double>(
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
                                  const Color(0xFFFFFBEB),
                                  sticker.accentColor.withValues(alpha: 0.14),
                                ]
                              : const [Color(0xFFFFFDF9), Color(0xFFFFF6F9)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isMatched
                              ? const Color(0xFFFDE047)
                              : const Color(0xFFFBCFE8),
                          width: isMatched ? 2.5 : 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isMatched
                                ? const Color(0x66FDE047)
                                : Colors.black12,
                            offset: const Offset(0, 4),
                            blurRadius: isMatched ? 8 : 0,
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(
                              sticker.assetPath,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.star_rounded,
                                color: sticker.accentColor,
                              ),
                            ),
                          ),
                          if (isMatched)
                            const Positioned(
                              top: 3,
                              right: 3,
                              child: Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Color(0xFFF59E0B),
                              ),
                            ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF6D28D9),
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const CustomPaint(painter: _FoilCardBackPainter()),
                  ),
          );
        },
      ),
    );
  }
}

class _FoilCardBackPainter extends CustomPainter {
  const _FoilCardBackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final starPaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.65);
    final positions = [
      Offset(size.width * 0.25, size.height * 0.24),
      Offset(size.width * 0.75, size.height * 0.28),
      Offset(size.width * 0.28, size.height * 0.75),
      Offset(size.width * 0.74, size.height * 0.72),
    ];
    for (final p in positions) {
      canvas.drawCircle(p, 2.2, starPaint);
    }

    final center = Offset(size.width / 2, size.height / 2);
    final iconSize = math.min(size.width, size.height) * 0.48;
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.auto_awesome_rounded.codePoint),
        style: TextStyle(
          fontSize: iconSize,
          fontFamily: Icons.auto_awesome_rounded.fontFamily,
          color: const Color(0xFFFDE68A).withValues(alpha: 0.92),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
