import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../app/theme.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import 'maze_logic.dart';

class MazeScreen extends StatefulWidget {
  const MazeScreen({super.key});

  @override
  State<MazeScreen> createState() => _MazeScreenState();
}

class _MazeScreenState extends State<MazeScreen> {
  MazeDifficulty _difficulty = MazeDifficulty.small;
  late MazeGrid _maze;
  late MazePoint _player;
  final Set<MazePoint> _trail = {};
  List<MazePoint> _hintPath = const [];
  int _moves = 0;
  bool _won = false;
  Offset _dragAccum = Offset.zero;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _newMaze();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _newMaze() {
    setState(() {
      _maze = MazeGenerator.generate(_difficulty.size, _difficulty.size);
      _player = _maze.start;
      _trail
        ..clear()
        ..add(_player);
      _hintPath = const [];
      _moves = 0;
      _won = false;
      _dragAccum = Offset.zero;
    });
  }

  void _move(MazeDirection dir) {
    if (_won) return;
    if (!_maze.canMove(_player, dir)) return;

    final next = _maze.step(_player, dir);
    setState(() {
      _player = next;
      _trail.add(next);
      _moves++;
      if (_hintPath.isNotEmpty) {
        _hintPath = _maze.shortestPath(_player, _maze.goal);
      }
      if (_player == _maze.goal) {
        _won = true;
      }
    });

    if (_won) {
      final optimal = _maze.shortestPath(_maze.start, _maze.goal).length - 1;
      final stars = _moves <= optimal + 6
          ? 3
          : _moves <= optimal * 2
              ? 2
              : 1;
      Future<void>.delayed(const Duration(milliseconds: 220), () {
        if (!mounted) return;
        showCelebrationDialog(
          context: context,
          title: 'Maze Complete!',
          message: 'You reached the star in $_moves steps!',
          accentColor: MaeveTheme.secondary,
          stars: stars,
          onPlayAgain: _newMaze,
        );
      });
    }
  }

  void _toggleHint() {
    setState(() {
      if (_hintPath.isEmpty) {
        _hintPath = _maze.shortestPath(_player, _maze.goal);
      } else {
        _hintPath = const [];
      }
    });
  }

  void _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _move(MazeDirection.up);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _move(MazeDirection.right);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _move(MazeDirection.down);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _move(MazeDirection.left);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Maze Runner',
      accentColor: MaeveTheme.secondary,
      actions: [
        IconButton(
          key: const Key('maze_hint_button'),
          tooltip: 'Show Hint',
          icon: Icon(
            _hintPath.isEmpty
                ? Icons.lightbulb_outline_rounded
                : Icons.lightbulb_rounded,
            color: _hintPath.isEmpty ? MaeveTheme.ink : MaeveTheme.sunny,
            size: 28,
          ),
          onPressed: _toggleHint,
        ),
        IconButton(
          key: const Key('maze_reset_button'),
          tooltip: 'New Maze',
          icon: const Icon(Icons.refresh_rounded, size: 28),
          onPressed: _newMaze,
        ),
      ],
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKey,
        child: Column(
          children: [
            SegmentedButton<MazeDifficulty>(
              key: const Key('maze_difficulty_selector'),
              segments: [
                for (final diff in MazeDifficulty.values)
                  ButtonSegment(value: diff, label: Text(diff.label)),
              ],
              selected: {_difficulty},
              onSelectionChanged: (sel) {
                setState(() => _difficulty = sel.first);
                _newMaze();
              },
            ),
            const SizedBox(height: 8),
            Chip(
              avatar: const Icon(Icons.directions_run_rounded, size: 18),
              label: Text('Steps: $_moves'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GestureDetector(
                    onPanStart: (_) => _dragAccum = Offset.zero,
                    onPanUpdate: (details) {
                      _dragAccum += details.delta;
                      const threshold = 24.0;
                      if (_dragAccum.dx.abs() > _dragAccum.dy.abs()) {
                        if (_dragAccum.dx > threshold) {
                          _move(MazeDirection.right);
                          _dragAccum = Offset.zero;
                        } else if (_dragAccum.dx < -threshold) {
                          _move(MazeDirection.left);
                          _dragAccum = Offset.zero;
                        }
                      } else {
                        if (_dragAccum.dy > threshold) {
                          _move(MazeDirection.down);
                          _dragAccum = Offset.zero;
                        } else if (_dragAccum.dy < -threshold) {
                          _move(MazeDirection.up);
                          _dragAccum = Offset.zero;
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: _MazePainter(
                          maze: _maze,
                          player: _player,
                          trail: _trail,
                          hintPath: _hintPath,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _MazeControls(onMove: _move),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

class _MazeControls extends StatelessWidget {
  const _MazeControls({required this.onMove});

  final ValueChanged<MazeDirection> onMove;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DirButton(
          buttonKey: const Key('maze_up_button'),
          icon: Icons.keyboard_arrow_up_rounded,
          label: 'Up',
          onPressed: () => onMove(MazeDirection.up),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _DirButton(
              buttonKey: const Key('maze_left_button'),
              icon: Icons.keyboard_arrow_left_rounded,
              label: 'Left',
              onPressed: () => onMove(MazeDirection.left),
            ),
            const SizedBox(width: 14),
            _DirButton(
              buttonKey: const Key('maze_down_button'),
              icon: Icons.keyboard_arrow_down_rounded,
              label: 'Down',
              onPressed: () => onMove(MazeDirection.down),
            ),
            const SizedBox(width: 14),
            _DirButton(
              buttonKey: const Key('maze_right_button'),
              icon: Icons.keyboard_arrow_right_rounded,
              label: 'Right',
              onPressed: () => onMove(MazeDirection.right),
            ),
          ],
        ),
      ],
    );
  }
}

class _DirButton extends StatelessWidget {
  const _DirButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: MaeveTheme.secondary,
        borderRadius: BorderRadius.circular(18),
        elevation: 2,
        child: InkWell(
          key: buttonKey,
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: SizedBox(
            width: 58,
            height: 48,
            child: Icon(icon, color: Colors.white, size: 34),
          ),
        ),
      ),
    );
  }
}

class _MazePainter extends CustomPainter {
  _MazePainter({
    required this.maze,
    required this.player,
    required this.trail,
    required this.hintPath,
  });

  final MazeGrid maze;
  final MazePoint player;
  final Set<MazePoint> trail;
  final List<MazePoint> hintPath;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / maze.cols;
    final cellH = size.height / maze.rows;

    final trailPaint = Paint()
      ..color = MaeveTheme.secondary.withValues(alpha: 0.18);
    for (final pt in trail) {
      canvas.drawRect(
        Rect.fromLTWH(pt.col * cellW, pt.row * cellH, cellW, cellH),
        trailPaint,
      );
    }

    if (hintPath.length > 1) {
      final hintPaint = Paint()
        ..color = MaeveTheme.sunny.withValues(alpha: 0.85)
        ..strokeWidth = (cellW * 0.22).clamp(2.5, 8.0)
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path();
      for (var i = 0; i < hintPath.length; i++) {
        final pt = hintPath[i];
        final cx = (pt.col + 0.5) * cellW;
        final cy = (pt.row + 0.5) * cellH;
        if (i == 0) {
          path.moveTo(cx, cy);
        } else {
          path.lineTo(cx, cy);
        }
      }
      canvas.drawPath(path, hintPaint);
    }

    // Draw goal star.
    final goalCenter = Offset(
      (maze.goal.col + 0.5) * cellW,
      (maze.goal.row + 0.5) * cellH,
    );
    canvas.drawCircle(
      goalCenter,
      (cellW * 0.34).clamp(6.0, 22.0),
      Paint()..color = MaeveTheme.sunny,
    );
    canvas.drawCircle(
      goalCenter,
      (cellW * 0.16).clamp(3.0, 10.0),
      Paint()..color = MaeveTheme.primary,
    );

    // Draw walls.
    final wallPaint = Paint()
      ..color = MaeveTheme.ink
      ..strokeWidth = (cellW * 0.12).clamp(2.0, 5.0)
      ..strokeCap = StrokeCap.round;

    for (var r = 0; r < maze.rows; r++) {
      for (var c = 0; c < maze.cols; c++) {
        final cell = maze.cells[r][c];
        final x = c * cellW;
        final y = r * cellH;
        if (cell.topWall) {
          canvas.drawLine(Offset(x, y), Offset(x + cellW, y), wallPaint);
        }
        if (cell.rightWall) {
          canvas.drawLine(
            Offset(x + cellW, y),
            Offset(x + cellW, y + cellH),
            wallPaint,
          );
        }
        if (cell.bottomWall) {
          canvas.drawLine(
            Offset(x, y + cellH),
            Offset(x + cellW, y + cellH),
            wallPaint,
          );
        }
        if (cell.leftWall) {
          canvas.drawLine(Offset(x, y), Offset(x, y + cellH), wallPaint);
        }
      }
    }

    // Draw player runner.
    final playerCenter = Offset(
      (player.col + 0.5) * cellW,
      (player.row + 0.5) * cellH,
    );
    canvas.drawCircle(
      playerCenter,
      (cellW * 0.34).clamp(6.0, 22.0),
      Paint()..color = MaeveTheme.primary,
    );
    canvas.drawCircle(
      playerCenter,
      (cellW * 0.14).clamp(3.0, 9.0),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _MazePainter oldDelegate) {
    return oldDelegate.player != player ||
        oldDelegate.maze != maze ||
        oldDelegate.trail.length != trail.length ||
        oldDelegate.hintPath.length != hintPath.length;
  }
}
