import 'dart:math';

enum MemoryDifficulty {
  easy(label: '3x4', rows: 4, cols: 3),
  medium(label: '4x4', rows: 4, cols: 4),
  hard(label: '4x6', rows: 6, cols: 4),
  expert(label: '5x6', rows: 6, cols: 5);

  const MemoryDifficulty({
    required this.label,
    required this.rows,
    required this.cols,
  });

  final String label;
  final int rows;
  final int cols;

  int get totalCards => rows * cols;
  int get pairCount => totalCards ~/ 2;
}

class MemoryCardItem {
  const MemoryCardItem({
    required this.id,
    required this.pairId,
    this.isFaceUp = false,
    this.isMatched = false,
  });

  final int id;
  final int pairId;
  final bool isFaceUp;
  final bool isMatched;

  MemoryCardItem copyWith({
    bool? isFaceUp,
    bool? isMatched,
  }) {
    return MemoryCardItem(
      id: id,
      pairId: pairId,
      isFaceUp: isFaceUp ?? this.isFaceUp,
      isMatched: isMatched ?? this.isMatched,
    );
  }
}

/// Pure Dart deck builder and scoring helper for Memory Card Match.
class MemoryMatchLogic {
  MemoryMatchLogic._();

  static List<MemoryCardItem> createDeck(
    MemoryDifficulty difficulty, {
    Random? random,
  }) {
    final pairIds = <int>[];
    for (var i = 0; i < difficulty.pairCount; i++) {
      pairIds.add(i);
      pairIds.add(i);
    }
    pairIds.shuffle(random ?? Random());

    return [
      for (var i = 0; i < pairIds.length; i++)
        MemoryCardItem(id: i, pairId: pairIds[i]),
    ];
  }

  static int calculateStars(int moves, int pairCount) {
    if (moves <= pairCount + 3) return 3;
    if (moves <= pairCount * 2) return 2;
    return 1;
  }
}
