import 'dart:collection';
import 'dart:math';

enum MazeDifficulty {
  small(label: 'Small (7x7)', size: 7, dewdropCount: 3),
  medium(label: 'Medium (11x11)', size: 11, dewdropCount: 5),
  large(label: 'Large (15x15)', size: 15, dewdropCount: 7);

  const MazeDifficulty({
    required this.label,
    required this.size,
    required this.dewdropCount,
  });

  final String label;
  final int size;
  final int dewdropCount;
}

enum MazeDirection { up, right, down, left }

class MazePoint {
  const MazePoint(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MazePoint && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);
}

class MazeCell {
  MazeCell({
    this.topWall = true,
    this.rightWall = true,
    this.bottomWall = true,
    this.leftWall = true,
  });

  bool topWall;
  bool rightWall;
  bool bottomWall;
  bool leftWall;
}

class MazeGrid {
  MazeGrid({
    required this.rows,
    required this.cols,
    required this.cells,
  });

  final int rows;
  final int cols;
  final List<List<MazeCell>> cells;

  MazePoint get start => const MazePoint(0, 0);
  MazePoint get goal => MazePoint(rows - 1, cols - 1);

  bool canMove(MazePoint from, MazeDirection dir) {
    final cell = cells[from.row][from.col];
    switch (dir) {
      case MazeDirection.up:
        return !cell.topWall && from.row > 0;
      case MazeDirection.right:
        return !cell.rightWall && from.col < cols - 1;
      case MazeDirection.down:
        return !cell.bottomWall && from.row < rows - 1;
      case MazeDirection.left:
        return !cell.leftWall && from.col > 0;
    }
  }

  MazePoint step(MazePoint from, MazeDirection dir) {
    if (!canMove(from, dir)) return from;
    switch (dir) {
      case MazeDirection.up:
        return MazePoint(from.row - 1, from.col);
      case MazeDirection.right:
        return MazePoint(from.row, from.col + 1);
      case MazeDirection.down:
        return MazePoint(from.row + 1, from.col);
      case MazeDirection.left:
        return MazePoint(from.row, from.col - 1);
    }
  }

  /// Finds the shortest path between [from] and [to] using BFS.
  List<MazePoint> shortestPath(MazePoint from, MazePoint to) {
    final queue = Queue<MazePoint>()..add(from);
    final parents = <MazePoint, MazePoint?>{from: null};

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current == to) {
        final path = <MazePoint>[];
        MazePoint? cursor = current;
        while (cursor != null) {
          path.add(cursor);
          cursor = parents[cursor];
        }
        return path.reversed.toList();
      }
      for (final dir in MazeDirection.values) {
        if (!canMove(current, dir)) continue;
        final next = step(current, dir);
        if (!parents.containsKey(next)) {
          parents[next] = current;
          queue.add(next);
        }
      }
    }
    return const [];
  }

  /// Finds the shortest path from [from] to the nearest target in [targets].
  List<MazePoint> shortestPathToNearestTarget(
    MazePoint from,
    Set<MazePoint> targets,
  ) {
    if (targets.isEmpty) return const [];
    final queue = Queue<MazePoint>()..add(from);
    final parents = <MazePoint, MazePoint?>{from: null};

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (targets.contains(current)) {
        final path = <MazePoint>[];
        MazePoint? cursor = current;
        while (cursor != null) {
          path.add(cursor);
          cursor = parents[cursor];
        }
        return path.reversed.toList();
      }
      for (final dir in MazeDirection.values) {
        if (!canMove(current, dir)) continue;
        final next = step(current, dir);
        if (!parents.containsKey(next)) {
          parents[next] = current;
          queue.add(next);
        }
      }
    }
    return const [];
  }

  /// Picks [count] reachable cells spread across the maze (preferring dead-ends).
  List<MazePoint> pickReachableDewdrops({int count = 3, Random? random}) {
    final rng = random ?? Random();
    final queue = Queue<MazePoint>()..add(start);
    final visited = <MazePoint>{start};
    final deadEnds = <MazePoint>[];
    final others = <MazePoint>[];

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      var exits = 0;
      for (final dir in MazeDirection.values) {
        if (!canMove(current, dir)) continue;
        exits++;
        final next = step(current, dir);
        if (visited.add(next)) {
          queue.add(next);
        }
      }
      if (current != start) {
        final distFromStart = current.row + current.col;
        if (exits == 1 && distFromStart >= 2) {
          deadEnds.add(current);
        } else if (distFromStart >= 2) {
          others.add(current);
        }
      }
    }

    deadEnds.shuffle(rng);
    others.shuffle(rng);
    return [...deadEnds, ...others].take(count).toList();
  }
}

/// Generates a perfect, guaranteed-solvable maze using randomized DFS.
class MazeGenerator {
  MazeGenerator._();

  static MazeGrid generate(int rows, int cols, {Random? random}) {
    final rng = random ?? Random();
    final cells = List.generate(
      rows,
      (_) => List.generate(cols, (_) => MazeCell()),
    );
    final visited = List.generate(rows, (_) => List.filled(cols, false));
    final stack = <MazePoint>[const MazePoint(0, 0)];
    visited[0][0] = true;

    while (stack.isNotEmpty) {
      final current = stack.last;
      final neighbors = <_Neighbor>[];

      if (current.row > 0 && !visited[current.row - 1][current.col]) {
        neighbors.add(
          _Neighbor(
            MazePoint(current.row - 1, current.col),
            MazeDirection.up,
          ),
        );
      }
      if (current.col < cols - 1 && !visited[current.row][current.col + 1]) {
        neighbors.add(
          _Neighbor(
            MazePoint(current.row, current.col + 1),
            MazeDirection.right,
          ),
        );
      }
      if (current.row < rows - 1 && !visited[current.row + 1][current.col]) {
        neighbors.add(
          _Neighbor(
            MazePoint(current.row + 1, current.col),
            MazeDirection.down,
          ),
        );
      }
      if (current.col > 0 && !visited[current.row][current.col - 1]) {
        neighbors.add(
          _Neighbor(
            MazePoint(current.row, current.col - 1),
            MazeDirection.left,
          ),
        );
      }

      if (neighbors.isEmpty) {
        stack.removeLast();
        continue;
      }

      final chosen = neighbors[rng.nextInt(neighbors.length)];
      _removeWall(cells, current, chosen.point, chosen.dir);
      visited[chosen.point.row][chosen.point.col] = true;
      stack.add(chosen.point);
    }

    return MazeGrid(rows: rows, cols: cols, cells: cells);
  }

  static void _removeWall(
    List<List<MazeCell>> cells,
    MazePoint a,
    MazePoint b,
    MazeDirection dir,
  ) {
    switch (dir) {
      case MazeDirection.up:
        cells[a.row][a.col].topWall = false;
        cells[b.row][b.col].bottomWall = false;
      case MazeDirection.right:
        cells[a.row][a.col].rightWall = false;
        cells[b.row][b.col].leftWall = false;
      case MazeDirection.down:
        cells[a.row][a.col].bottomWall = false;
        cells[b.row][b.col].topWall = false;
      case MazeDirection.left:
        cells[a.row][a.col].leftWall = false;
        cells[b.row][b.col].rightWall = false;
    }
  }
}

class _Neighbor {
  const _Neighbor(this.point, this.dir);
  final MazePoint point;
  final MazeDirection dir;
}
