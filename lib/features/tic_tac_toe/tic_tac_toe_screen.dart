import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import 'tic_tac_toe_logic.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<PlayerMark?> _board = List<PlayerMark?>.filled(9, null);
  PlayerMark _currentTurn = PlayerMark.x;
  TicTacToeMode _mode = TicTacToeMode.botEasy;
  TicTacToeResult _result = const TicTacToeResult();
  bool _botThinking = false;
  Timer? _botTimer;

  int _xWins = 0;
  int _oWins = 0;
  int _draws = 0;

  @override
  void dispose() {
    _botTimer?.cancel();
    super.dispose();
  }

  void _resetRound() {
    _botTimer?.cancel();
    setState(() {
      _board = List<PlayerMark?>.filled(9, null);
      _currentTurn = PlayerMark.x;
      _result = const TicTacToeResult();
      _botThinking = false;
    });
  }

  void _changeMode(TicTacToeMode mode) {
    AudioService.instance.playTap();
    _botTimer?.cancel();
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

    AudioService.instance.playTap();
    setState(() {
      _board[index] = _currentTurn;
      _result = TicTacToeLogic.evaluate(_board);
      if (!_result.isGameOver) {
        _currentTurn =
            _currentTurn == PlayerMark.x ? PlayerMark.o : PlayerMark.x;
      }
    });

    if (_result.isGameOver) {
      _recordAndCelebrate();
      return;
    }

    if (_mode != TicTacToeMode.twoPlayer && _currentTurn == PlayerMark.o) {
      setState(() => _botThinking = true);
      _botTimer = Timer(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        final move = TicTacToeLogic.pickBotMove(
          _board,
          botMark: PlayerMark.o,
          mode: _mode,
        );
        if (move != null) {
          AudioService.instance.playTap();
          setState(() {
            _board[move] = PlayerMark.o;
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

    final String title;
    final String message;
    final int stars;

    if (_result.winner == PlayerMark.x) {
      title = _mode == TicTacToeMode.twoPlayer ? 'Player X Wins!' : 'You Win!';
      message = 'Awesome job lining up three Xs!';
      stars = 3;
    } else if (_result.winner == PlayerMark.o) {
      title =
          _mode == TicTacToeMode.twoPlayer ? 'Player O Wins!' : 'Bot Wins!';
      message = _mode == TicTacToeMode.twoPlayer
          ? 'Awesome job lining up three Os!'
          : 'Good try! Want another round?';
      stars = _mode == TicTacToeMode.twoPlayer ? 3 : 1;
    } else {
      title = "It's a Tie!";
      message = 'Nobody won this time—try again!';
      stars = 2;
    }

    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      showCelebrationDialog(
        context: context,
        title: title,
        message: message,
        accentColor: MaeveTheme.primary,
        stars: stars,
        onPlayAgain: _resetRound,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final oLabel = _mode == TicTacToeMode.twoPlayer ? 'Player O' : 'Bot (O)';
    final xLabel = _mode == TicTacToeMode.twoPlayer ? 'Player X' : 'You (X)';

    return GameScaffold(
      title: 'Tic-Tac-Toe',
      accentColor: MaeveTheme.primary,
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
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ScorePill(
                label: xLabel,
                value: _xWins,
                color: MaeveTheme.primary,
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
                color: MaeveTheme.blue,
                active: !_result.isGameOver && _currentTurn == PlayerMark.o,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 9,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final mark = _board[index];
                      final isWinningCell = _result.winningLine.contains(index);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isWinningCell
                                ? [
                                    const Color(0xFFFFF3B0),
                                    MaeveTheme.sunny,
                                  ]
                                : [Colors.white, const Color(0xFFF6F7FB)],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: isWinningCell
                                  ? const Color(0xFFE0A800)
                                  : Colors.black12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(24),
                          child: InkWell(
                            key: Key('ttt_cell_$index'),
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => _handleTap(index),
                            child: Center(
                              child: AnimatedScale(
                                scale: mark == null ? 0.4 : 1.0,
                                curve: Curves.elasticOut,
                                duration: const Duration(milliseconds: 350),
                                child: mark == null
                                    ? const SizedBox.shrink()
                                    : Text(
                                        mark == PlayerMark.x ? 'X' : 'O',
                                        style: TextStyle(
                                          fontSize: 58,
                                          fontWeight: FontWeight.w900,
                                          color: mark == PlayerMark.x
                                              ? MaeveTheme.primary
                                              : MaeveTheme.blue,
                                          shadows: const [
                                            Shadow(
                                              color: Colors.black12,
                                              offset: Offset(0, 3),
                                              blurRadius: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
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

class _ScorePill extends StatelessWidget {
  const _ScorePill({
    required this.label,
    required this.value,
    required this.color,
    required this.active,
  });

  final String label;
  final int value;
  final Color color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.16) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active ? color : Colors.grey.shade300,
          width: active ? 2.5 : 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            offset: Offset(0, 3),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: MaeveTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}
