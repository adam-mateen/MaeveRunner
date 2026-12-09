import 'dart:math';

enum PlayerMark { x, o }

enum TicTacToeMode { botEasy, botSmart, twoPlayer }

class TicTacToeResult {
  const TicTacToeResult({
    this.winner,
    this.isDraw = false,
    this.winningLine = const [],
  });

  final PlayerMark? winner;
  final bool isDraw;
  final List<int> winningLine;

  bool get isGameOver => winner != null || isDraw;
}

/// Pure Dart game logic and bot AI for Tic-Tac-Toe.
class TicTacToeLogic {
  TicTacToeLogic._();

  static const List<List<int>> winLines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  static TicTacToeResult evaluate(List<PlayerMark?> board) {
    assert(board.length == 9);
    for (final line in winLines) {
      final a = board[line[0]];
      if (a != null && a == board[line[1]] && a == board[line[2]]) {
        return TicTacToeResult(winner: a, winningLine: line);
      }
    }
    if (board.every((cell) => cell != null)) {
      return const TicTacToeResult(isDraw: true);
    }
    return const TicTacToeResult();
  }

  /// Picks a move index (0..8) for [botMark], or null if no moves remain.
  static int? pickBotMove(
    List<PlayerMark?> board, {
    required PlayerMark botMark,
    required TicTacToeMode mode,
    Random? random,
  }) {
    final rng = random ?? Random();
    final emptyIndices = <int>[
      for (var i = 0; i < board.length; i++)
        if (board[i] == null) i,
    ];
    if (emptyIndices.isEmpty) return null;

    if (mode == TicTacToeMode.botEasy) {
      return emptyIndices[rng.nextInt(emptyIndices.length)];
    }

    final opponent = botMark == PlayerMark.x ? PlayerMark.o : PlayerMark.x;

    // 1. Win if possible.
    final winMove = _findWinningMove(board, botMark);
    if (winMove != null) return winMove;

    // 2. Block opponent's immediate win.
    final blockMove = _findWinningMove(board, opponent);
    if (blockMove != null) return blockMove;

    // 3. Take center if free.
    if (board[4] == null) return 4;

    // 4. Take a random available corner.
    final corners = [0, 2, 6, 8].where((i) => board[i] == null).toList();
    if (corners.isNotEmpty) {
      return corners[rng.nextInt(corners.length)];
    }

    // 5. Fallback to any remaining cell.
    return emptyIndices[rng.nextInt(emptyIndices.length)];
  }

  static int? _findWinningMove(List<PlayerMark?> board, PlayerMark mark) {
    for (final line in winLines) {
      final values = [board[line[0]], board[line[1]], board[line[2]]];
      final markCount = values.where((v) => v == mark).length;
      final emptyCount = values.where((v) => v == null).length;
      if (markCount == 2 && emptyCount == 1) {
        for (final idx in line) {
          if (board[idx] == null) return idx;
        }
      }
    }
    return null;
  }

  /// Applies a move in No-Tie (3-mark vanishing) mode, removing the oldest mark
  /// if [queue] already has 3 marks. Returns the cleared index, if any.
  static int? applyVanishingMove(
    List<PlayerMark?> board,
    List<int> queue,
    PlayerMark mark,
    int index,
  ) {
    int? removed;
    if (queue.length >= 3) {
      removed = queue.removeAt(0);
      board[removed] = null;
    }
    board[index] = mark;
    queue.add(index);
    return removed;
  }
}
