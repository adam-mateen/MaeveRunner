import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import 'tic_tac_toe_logic.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen>
    with SingleTickerProviderStateMixin {
  List<PlayerMark?> _board = List<PlayerMark?>.filled(9, null);
  PlayerMark _currentTurn = PlayerMark.x;
  TicTacToeMode _mode = TicTacToeMode.botEasy;
  bool _noTieMode = false;
  final List<int> _xQueue = [];
  final List<int> _oQueue = [];
  TicTacToeResult _result = const TicTacToeResult();
  bool _botThinking = false;
  Timer? _botTimer;

  late final AnimationController _winLineController;

  int _xWins = 0;
  int _oWins = 0;
  int _draws = 0;

  @override
  void initState() {
    super.initState();
    _winLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void dispose() {
    _botTimer?.cancel();
    _winLineController.dispose();
    super.dispose();
  }

  void _resetRound() {
    _botTimer?.cancel();
    _winLineController.reset();
    setState(() {
      _board = List<PlayerMark?>.filled(9, null);
      _xQueue.clear();
      _oQueue.clear();
      _currentTurn = PlayerMark.x;
      _result = const TicTacToeResult();
      _botThinking = false;
    });
  }

  void _changeMode(TicTacToeMode mode) {
    AudioService.instance.playTap();
    _botTimer?.cancel();
    _winLineController.reset();
    setState(() {
      _mode = mode;
      _xWins = 0;
      _oWins = 0;
      _draws = 0;
    });
    _resetRound();
  }

  void _handleTap(int index) {
    if (_result.isGameOver || _board[index] != null || _botThinking) return;

    AudioService.instance.playFlip();
    setState(() {
      if (_noTieMode) {
        final q = _currentTurn == PlayerMark.x ? _xQueue : _oQueue;
        TicTacToeLogic.applyVanishingMove(_board, q, _currentTurn, index);
      } else {
        _board[index] = _currentTurn;
      }
      _result = TicTacToeLogic.evaluate(_board);
      if (!_result.isGameOver) {
        _currentTurn = _currentTurn == PlayerMark.x
            ? PlayerMark.o
            : PlayerMark.x;
      }
    });

    if (_result.isGameOver) {
      _recordAndCelebrate();
      return;
    }

    if (_mode != TicTacToeMode.twoPlayer && _currentTurn == PlayerMark.o) {
      setState(() => _botThinking = true);
      _botTimer = Timer(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        final move = TicTacToeLogic.pickBotMove(
          _board,
          botMark: PlayerMark.o,
          mode: _mode,
        );
        if (move != null) {
          AudioService.instance.playFlip();
          setState(() {
            if (_noTieMode) {
              TicTacToeLogic.applyVanishingMove(
                _board,
                _oQueue,
                PlayerMark.o,
                move,
              );
            } else {
              _board[move] = PlayerMark.o;
            }
            _result = TicTacToeLogic.evaluate(_board);
            _currentTurn = PlayerMark.x;
            _botThinking = false;
          });
          if (_result.isGameOver) {
            _recordAndCelebrate();
          }
        } else {
          setState(() => _botThinking = false);
        }
      });
    }
  }

  void _recordAndCelebrate() {
    if (_result.winner == PlayerMark.x) {
      _xWins++;
    } else if (_result.winner == PlayerMark.o) {
      _oWins++;
    } else if (_result.isDraw) {
      _draws++;
    }

    if (_result.winningLine.isNotEmpty) {
      _winLineController.forward(from: 0);
    }

    final String title;
    final String message;
    final int stars;

    if (_result.winner == PlayerMark.x) {
      title = _mode == TicTacToeMode.twoPlayer ? 'Player X Wins!' : 'You Win!';
      message = 'Strawberry Bunny lined up three in a row!';
      stars = 3;
    } else if (_result.winner == PlayerMark.o) {
      title = _mode == TicTacToeMode.twoPlayer ? 'Player O Wins!' : 'Bot Wins!';
      message = _mode == TicTacToeMode.twoPlayer
          ? 'Blueberry Bear lined up three in a row!'
          : 'Blueberry Bear got three—want a rematch?';
      stars = _mode == TicTacToeMode.twoPlayer ? 3 : 1;
    } else {
      title = "It's a Tie!";
      message = 'Bunny and Bear tied—play again!';
      stars = 2;
    }

    final reward = ProgressService.instance.recordGameReward(
      affinity: AffinityTag.glam,
      stars: stars,
    );

    final delayMs = _result.winningLine.isNotEmpty ? 580 : 250;
    Future<void>.delayed(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      showCelebrationDialog(
        context: context,
        title: title,
        message: message,
        accentColor: const Color(0xFFFF5D8F),
        stars: stars,
        reward: reward,
        onPlayAgain: _resetRound,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final oLabel = _mode == TicTacToeMode.twoPlayer ? 'Bear (O)' : 'Bot (O)';
    final xLabel = _mode == TicTacToeMode.twoPlayer ? 'Bunny (X)' : 'You (X)';

    return GameScaffold(
      title: 'Tic-Tac-Toe',
      accentColor: const Color(0xFFFF5D8F),
      actions: [
        IconButton(
          key: const Key('ttt_reset_button'),
          tooltip: 'New Round',
          icon: const Icon(Icons.refresh_rounded, size: 28),
          onPressed: () {
            AudioService.instance.playTap();
            _resetRound();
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
              SegmentedButton<TicTacToeMode>(
                key: const Key('ttt_mode_selector'),
                segments: const [
                  ButtonSegment(
                    value: TicTacToeMode.botEasy,
                    label: Text('Easy Bot'),
                    icon: Icon(Icons.smart_toy_outlined),
                  ),
                  ButtonSegment(
                    value: TicTacToeMode.botSmart,
                    label: Text('Smart Bot'),
                    icon: Icon(Icons.psychology_rounded),
                  ),
                  ButtonSegment(
                    value: TicTacToeMode.twoPlayer,
                    label: Text('2 Players'),
                    icon: Icon(Icons.people_rounded),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) => _changeMode(selection.first),
              ),
              FilterChip(
                key: const Key('ttt_notie_toggle'),
                avatar: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: const Text('No-Tie (3 Max)'),
                selected: _noTieMode,
                onSelected: (v) {
                  AudioService.instance.playTap();
                  setState(() => _noTieMode = v);
                  _resetRound();
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _ScorePill(
                label: xLabel,
                value: _xWins,
                color: const Color(0xFFFF5D8F),
                avatarAsset: 'assets/images/ttt/bunny_x.jpg',
                active: !_result.isGameOver && _currentTurn == PlayerMark.x,
              ),
              _ScorePill(
                label: 'Ties',
                value: _draws,
                color: Colors.grey.shade600,
                active: false,
              ),
              _ScorePill(
                label: oLabel,
                value: _oWins,
                color: const Color(0xFF5B8DEF),
                avatarAsset: _botThinking
                    ? 'assets/images/ttt/bear_think.jpg'
                    : 'assets/images/ttt/bear_o.jpg',
                active: !_result.isGameOver && _currentTurn == PlayerMark.o,
                subtitle: _botThinking ? 'Thinking...' : null,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD6E0),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFFF4A9BE),
                        width: 3,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFFE59EB3),
                          offset: Offset(0, 7),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          const Positioned.fill(
                            child: CustomPaint(painter: _GinghamBoardPainter()),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: 9,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                              itemBuilder: (context, index) {
                                final mark = _board[index];
                                final isWinningCell = _result.winningLine
                                    .contains(index);
                                final isFading =
                                    _noTieMode &&
                                    !_result.isGameOver &&
                                    ((mark == PlayerMark.x &&
                                            _xQueue.length >= 3 &&
                                            _xQueue.first == index) ||
                                        (mark == PlayerMark.o &&
                                            _oQueue.length >= 3 &&
                                            _oQueue.first == index));
                                return Opacity(
                                  opacity: isFading ? 0.45 : 1.0,
                                  child: _PicnicTile(
                                    tileKey: Key('ttt_cell_$index'),
                                    mark: mark,
                                    isWinningCell: isWinningCell,
                                    onTap: () => _handleTap(index),
                                  ),
                                );
                              },
                            ),
                          ),
                          if (_result.winningLine.length == 3)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: AnimatedBuilder(
                                  animation: _winLineController,
                                  builder: (context, _) {
                                    return CustomPaint(
                                      painter: _WinningRibbonPainter(
                                        winningLine: _result.winningLine,
                                        progress: Curves.easeOutCubic.transform(
                                          _winLineController.value,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _PicnicTile extends StatelessWidget {
  const _PicnicTile({
    required this.tileKey,
    required this.mark,
    required this.isWinningCell,
    required this.onTap,
  });

  final Key tileKey;
  final PlayerMark? mark;
  final bool isWinningCell;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isWinningCell
              ? const [Color(0xFFFFF6C2), Color(0xFFFFD166)]
              : const [Color(0xFFFFFFFF), Color(0xFFFFF5E8)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isWinningCell
              ? const Color(0xFFFF9F1C)
              : const Color(0xFFF3D5C0),
          width: isWinningCell ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isWinningCell
                ? const Color(0xFFE0A800)
                : const Color(0xFFE8C5B0),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          key: tileKey,
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: mark == null
                ? const SizedBox.shrink()
                : _TokenDrop(mark: mark!),
          ),
        ),
      ),
    );
  }
}

class _TokenDrop extends StatefulWidget {
  const _TokenDrop({required this.mark});

  final PlayerMark mark;

  @override
  State<_TokenDrop> createState() => _TokenDropState();
}

class _TokenDropState extends State<_TokenDrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleX;
  late final Animation<double> _scaleY;
  late final Animation<double> _offsetY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    )..forward();

    _offsetY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: -16.0,
          end: 2.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 2.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 55,
      ),
    ]).animate(_controller);

    _scaleX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 1.18), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 0.94), weight: 28),
      TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.0), weight: 27),
    ]).animate(_controller);

    _scaleY = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 0.82), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 0.82, end: 1.08), weight: 28),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 27),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.mark == PlayerMark.x
        ? 'assets/images/ttt/bunny_x.jpg'
        : 'assets/images/ttt/bear_o.jpg';
    final badgeColor = widget.mark == PlayerMark.x
        ? const Color(0xFFFF5D8F)
        : const Color(0xFF5B8DEF);
    final label = widget.mark == PlayerMark.x ? 'X' : 'O';

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _offsetY.value),
          child: Transform.scale(
            scaleX: _scaleX.value,
            scaleY: _scaleY.value,
            child: child,
          ),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: badgeColor,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GinghamBoardPainter extends CustomPainter {
  const _GinghamBoardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFF0F4),
    );
    const stripe = 28.0;
    final pinkPaint = Paint()
      ..color = const Color(0xFFFFC8D9).withValues(alpha: 0.35);
    for (double x = 0; x < size.width; x += stripe * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, stripe, size.height), pinkPaint);
    }
    for (double y = 0; y < size.height; y += stripe * 2) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, stripe), pinkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WinningRibbonPainter extends CustomPainter {
  const _WinningRibbonPainter({
    required this.winningLine,
    required this.progress,
  });

  final List<int> winningLine;
  final double progress;

  Offset _cellCenter(int index, Size size) {
    const pad = 8.0;
    const spacing = 10.0;
    final gridSize = size.width - pad * 2;
    final cell = (gridSize - spacing * 2) / 3;
    final row = index ~/ 3;
    final col = index % 3;
    return Offset(
      pad + col * (cell + spacing) + cell / 2,
      pad + row * (cell + spacing) + cell / 2,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || winningLine.length != 3) return;
    final start = _cellCenter(winningLine.first, size);
    final end = _cellCenter(winningLine.last, size);
    final fullPath = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);

    final metric = fullPath.computeMetrics().first;
    final current = metric.extractPath(0, metric.length * progress);

    canvas.drawPath(
      current,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      current,
      Paint()
        ..color = const Color(0xFFFF9F1C)
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _WinningRibbonPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({
    required this.label,
    required this.value,
    required this.color,
    required this.active,
    this.avatarAsset,
    this.subtitle,
  });

  final String label;
  final int value;
  final Color color;
  final bool active;
  final String? avatarAsset;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.16) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active ? color : Colors.grey.shade300,
          width: active ? 2.5 : 1.5,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, offset: Offset(0, 3), blurRadius: 4),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (avatarAsset != null) ...[
            ClipOval(
              child: Image.asset(
                avatarAsset!,
                width: 30,
                height: 30,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                subtitle ?? label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: MaeveTheme.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
