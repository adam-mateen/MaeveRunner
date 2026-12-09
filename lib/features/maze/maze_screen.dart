import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import 'maze_logic.dart';

class _RunnerCharacter {
  const _RunnerCharacter({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

class MazeScreen extends StatefulWidget {
  const MazeScreen({super.key});

  @override
  State<MazeScreen> createState() => _MazeScreenState();
}

class _MazeScreenState extends State<MazeScreen>
    with SingleTickerProviderStateMixin {
  static const List<_RunnerCharacter> _characters = [
    _RunnerCharacter(
      id: 'rocket',
      label: 'Fairy Moth',
      icon: Icons.flutter_dash_rounded,
      color: Color(0xFFFF6B8B),
    ),
    _RunnerCharacter(
      id: 'paw',
      label: 'Flower Puppy',
      icon: Icons.pets_rounded,
      color: Color(0xFF845EC2),
    ),
    _RunnerCharacter(
      id: 'star',
      label: 'Firefly',
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFFF9F1C),
    ),
    _RunnerCharacter(
      id: 'car',
      label: 'Ladybug',
      icon: Icons.bug_report_rounded,
      color: Color(0xFFE63946),
    ),
    _RunnerCharacter(
      id: 'flower',
      label: 'Rosebud',
      icon: Icons.local_florist_rounded,
      color: Color(0xFF3D7A5A),
    ),
  ];

  MazeDifficulty _difficulty = MazeDifficulty.small;
  _RunnerCharacter _selectedCharacter = _characters.first;
  late MazeGrid _maze;
  late MazePoint _player;
  late MazePoint _prevPlayer;
  final Set<MazePoint> _trail = {};
  final Set<MazePoint> _gems = {};
  final Set<MazePoint> _collectedGems = {};
  List<MazePoint> _hintPath = const [];
  int _moves = 0;
  bool _won = false;
  bool _isDraggingRunner = false;
  final FocusNode _focusNode = FocusNode();
  late final AnimationController _hopController;

  @override
  void initState() {
    super.initState();
    _hopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      value: 1.0,
    );
    _newMaze();
  }

  @override
  void dispose() {
    _hopController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _newMaze() {
    final maze = MazeGenerator.generate(_difficulty.size, _difficulty.size);
    final optimalSet = maze.shortestPath(maze.start, maze.goal).toSet();
    final sideCells = <MazePoint>[];
    for (var r = 0; r < maze.rows; r++) {
      for (var c = 0; c < maze.cols; c++) {
        final pt = MazePoint(r, c);
        if (pt != maze.start && pt != maze.goal && !optimalSet.contains(pt)) {
          sideCells.add(pt);
        }
      }
    }
    sideCells.shuffle(math.Random());

    setState(() {
      _maze = maze;
      _player = maze.start;
      _prevPlayer = maze.start;
      _trail
        ..clear()
        ..add(_player);
      _gems
        ..clear()
        ..addAll(sideCells.take(3));
      _collectedGems.clear();
      _hintPath = const [];
      _moves = 0;
      _won = false;
      _isDraggingRunner = false;
    });
  }

  void _advanceTo(MazePoint next) {
    if (_won || next == _player) return;
    final collectedNewGem =
        _gems.contains(next) && !_collectedGems.contains(next);
    if (collectedNewGem) {
      AudioService.instance.playMatch();
    } else {
      AudioService.instance.playStep();
    }

    setState(() {
      _prevPlayer = _player;
      _player = next;
      _trail.add(next);
      if (collectedNewGem) {
        _collectedGems.add(next);
      }
      _moves++;
      if (_hintPath.isNotEmpty) {
        _hintPath = _maze.shortestPath(_player, _maze.goal);
      }
      if (_player == _maze.goal) {
        _won = true;
      }
    });
    _hopController.forward(from: 0);

    if (_won) {
      final optimal = _maze.shortestPath(_maze.start, _maze.goal).length - 1;
      final stars = (_moves <= optimal + 8 || _collectedGems.length == _gems.length)
          ? 3
          : _moves <= optimal * 2
              ? 2
              : 1;
      Future<void>.delayed(const Duration(milliseconds: 260), () {
        if (!mounted) return;
        showCelebrationDialog(
          context: context,
          title: 'Garden Complete!',
          message:
              'Reached the Wishing Lantern in $_moves steps (${_collectedGems.length}/${_gems.length} dewdrops)!',
          accentColor: const Color(0xFF3D7A5A),
          stars: stars,
          onPlayAgain: _newMaze,
        );
      });
    }
  }

  void _move(MazeDirection dir) {
    if (_won) return;
    if (!_maze.canMove(_player, dir)) {
      AudioService.instance.playWrong();
      return;
    }
    _advanceTo(_maze.step(_player, dir));
  }

  MazePoint? _pointFromLocalOffset(Offset localPosition, Size canvasSize) {
    if (canvasSize.width <= 0 || canvasSize.height <= 0) return null;
    final col = (localPosition.dx / (canvasSize.width / _maze.cols))
        .floor()
        .clamp(0, _maze.cols - 1);
    final row = (localPosition.dy / (canvasSize.height / _maze.rows))
        .floor()
        .clamp(0, _maze.rows - 1);
    return MazePoint(row, col);
  }

  void _handleDragStart(Offset localPosition, Size canvasSize) {
    if (_won) return;
    final touched = _pointFromLocalOffset(localPosition, canvasSize);
    if (touched == null) return;
    final manhattan =
        (touched.row - _player.row).abs() + (touched.col - _player.col).abs();
    _isDraggingRunner = manhattan <= 1;
    if (_isDraggingRunner && touched != _player) {
      _stepToward(touched);
    }
  }

  void _handleDragUpdate(Offset localPosition, Size canvasSize) {
    if (_won || !_isDraggingRunner) return;
    final target = _pointFromLocalOffset(localPosition, canvasSize);
    if (target == null || target == _player) return;
    _stepToward(target);
  }

  void _stepToward(MazePoint target) {
    final path = _maze.shortestPath(_player, target);
    if (path.length >= 2 && path.length <= 5) {
      for (var i = 1; i < path.length; i++) {
        _advanceTo(path[i]);
        if (_won) break;
      }
    }
  }

  void _toggleHint() {
    AudioService.instance.playTap();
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
      accentColor: const Color(0xFF3D7A5A),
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
          onPressed: () {
            AudioService.instance.playTap();
            _newMaze();
          },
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
                AudioService.instance.playTap();
                setState(() => _difficulty = sel.first);
                _newMaze();
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  avatar: const Icon(Icons.directions_run_rounded, size: 18),
                  label: Text('Steps: $_moves'),
                ),
                Chip(
                  avatar: const Icon(
                    Icons.water_drop_rounded,
                    size: 18,
                    color: Color(0xFF4ECDC4),
                  ),
                  label: Text('Dewdrops: ${_collectedGems.length}/${_gems.length}'),
                ),
                for (final character in _characters)
                  _CharacterChip(
                    character: character,
                    selected: character.id == _selectedCharacter.id,
                    onTap: () {
                      AudioService.instance.playTap();
                      setState(() => _selectedCharacter = character);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Drag your character through the Secret Garden!',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF264E3B),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFE6CC),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: const Color(0xFF6AB078),
                        width: 3,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33264E3B),
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F1DC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final canvasSize = Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          );
                          return GestureDetector(
                            key: const Key('maze_canvas_gesture'),
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (details) => _handleDragStart(
                              details.localPosition,
                              canvasSize,
                            ),
                            onPanUpdate: (details) => _handleDragUpdate(
                              details.localPosition,
                              canvasSize,
                            ),
                            onPanEnd: (_) => _isDraggingRunner = false,
                            onPanCancel: () => _isDraggingRunner = false,
                            child: AnimatedBuilder(
                              animation: _hopController,
                              builder: (context, _) {
                                return CustomPaint(
                                  size: canvasSize,
                                  painter: _SecretGardenPainter(
                                    maze: _maze,
                                    prevPlayer: _prevPlayer,
                                    player: _player,
                                    hopProgress: _hopController.value,
                                    character: _selectedCharacter,
                                    trail: _trail,
                                    gems: _gems,
                                    collectedGems: _collectedGems,
                                    hintPath: _hintPath,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _CharacterChip extends StatelessWidget {
  const _CharacterChip({
    required this.character,
    required this.selected,
    required this.onTap,
  });

  final _RunnerCharacter character;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Select ${character.label}',
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? character.color
            : character.color.withValues(alpha: 0.14),
        shape: const CircleBorder(),
        elevation: selected ? 3 : 0,
        child: InkWell(
          key: Key('maze_char_${character.id}'),
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              character.icon,
              color: selected ? Colors.white : character.color,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _SecretGardenPainter extends CustomPainter {
  _SecretGardenPainter({
    required this.maze,
    required this.prevPlayer,
    required this.player,
    required this.hopProgress,
    required this.character,
    required this.trail,
    required this.gems,
    required this.collectedGems,
    required this.hintPath,
  });

  final MazeGrid maze;
  final MazePoint prevPlayer;
  final MazePoint player;
  final double hopProgress;
  final _RunnerCharacter character;
  final Set<MazePoint> trail;
  final Set<MazePoint> gems;
  final Set<MazePoint> collectedGems;
  final List<MazePoint> hintPath;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / maze.cols;
    final cellH = size.height / maze.rows;

    // 1. Clover-moss path tint + golden firefly breadcrumb dots.
    final pathBgPaint = Paint()..color = const Color(0xFFE5EBD2);
    final dotPaint = Paint()..color = const Color(0xFFFFD166);
    for (final pt in trail) {
      canvas.drawRect(
        Rect.fromLTWH(pt.col * cellW, pt.row * cellH, cellW, cellH),
        pathBgPaint,
      );
      canvas.drawCircle(
        Offset((pt.col + 0.5) * cellW, (pt.row + 0.5) * cellH),
        (cellW * 0.12).clamp(2.0, 4.5),
        dotPaint,
      );
    }

    // 2. Hint path (warm lantern glow).
    if (hintPath.length > 1) {
      final hintPaint = Paint()
        ..color = const Color(0xFFFFD166).withValues(alpha: 0.9)
        ..strokeWidth = (cellW * 0.22).clamp(2.5, 7.0)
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

    // 3. Collectible Dewdrops.
    for (final gem in gems) {
      if (collectedGems.contains(gem)) continue;
      final center = Offset((gem.col + 0.5) * cellW, (gem.row + 0.5) * cellH);
      canvas.drawCircle(
        center,
        (cellW * 0.24).clamp(4.0, 10.0),
        Paint()..color = const Color(0xFF4ECDC4).withValues(alpha: 0.28),
      );
      _paintIcon(
        canvas,
        Icons.water_drop_rounded,
        center,
        (cellW * 0.48).clamp(9.0, 20.0),
        const Color(0xFF2EC4B6),
      );
    }

    // 4. Wishing-Lantern Goal with soft golden halo.
    final goalCenter = Offset(
      (maze.goal.col + 0.5) * cellW,
      (maze.goal.row + 0.5) * cellH,
    );
    canvas.drawCircle(
      goalCenter,
      (cellW * 0.44).clamp(8.0, 24.0),
      Paint()..color = const Color(0xFFFFE066).withValues(alpha: 0.45),
    );
    _paintIcon(
      canvas,
      Icons.emoji_events_rounded,
      goalCenter,
      (cellW * 0.66).clamp(13.0, 32.0),
      const Color(0xFFFF9F1C),
    );

    // 5. Layered Sage-Emerald Hedgerow Walls.
    final shadowPaint = Paint()
      ..color = const Color(0xFF264E3B).withValues(alpha: 0.26)
      ..strokeWidth = (cellW * 0.16).clamp(2.8, 6.5)
      ..strokeCap = StrokeCap.round;

    final hedgePaint = Paint()
      ..color = const Color(0xFF3D7A5A)
      ..strokeWidth = (cellW * 0.13).clamp(2.2, 5.2)
      ..strokeCap = StrokeCap.round;

    for (final pass in [0, 1]) {
      final paint = pass == 0 ? shadowPaint : hedgePaint;
      final dy = pass == 0 ? 1.8 : 0.0;
      for (var r = 0; r < maze.rows; r++) {
        for (var c = 0; c < maze.cols; c++) {
          final cell = maze.cells[r][c];
          final x = c * cellW;
          final y = r * cellH + dy;
          if (cell.topWall) {
            canvas.drawLine(Offset(x, y), Offset(x + cellW, y), paint);
          }
          if (cell.rightWall) {
            canvas.drawLine(
              Offset(x + cellW, y),
              Offset(x + cellW, y + cellH),
              paint,
            );
          }
          if (cell.bottomWall) {
            canvas.drawLine(
              Offset(x, y + cellH),
              Offset(x + cellW, y + cellH),
              paint,
            );
          }
          if (cell.leftWall) {
            canvas.drawLine(Offset(x, y), Offset(x, y + cellH), paint);
          }
        }
      }
    }

    // 6. Smoothly interpolated runner hop.
    final t = Curves.easeOut.transform(hopProgress);
    final interpCol = prevPlayer.col + (player.col - prevPlayer.col) * t;
    final interpRow = prevPlayer.row + (player.row - prevPlayer.row) * t;
    final hopLift = math.sin(math.pi * t) * (cellH * 0.16);
    final playerCenter = Offset(
      (interpCol + 0.5) * cellW,
      (interpRow + 0.5) * cellH - hopLift,
    );

    canvas.drawCircle(
      playerCenter,
      (cellW * 0.42).clamp(8.0, 24.0),
      Paint()..color = const Color(0xFFFFFDF7),
    );
    canvas.drawCircle(
      playerCenter,
      (cellW * 0.36).clamp(7.0, 21.0),
      Paint()..color = character.color,
    );
    _paintIcon(
      canvas,
      character.icon,
      playerCenter,
      (cellW * 0.48).clamp(9.0, 24.0),
      Colors.white,
    );
  }

  void _paintIcon(
    Canvas canvas,
    IconData icon,
    Offset center,
    double size,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: size,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: color,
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
  bool shouldRepaint(covariant _SecretGardenPainter oldDelegate) {
    return oldDelegate.player != player ||
        oldDelegate.hopProgress != hopProgress ||
        oldDelegate.maze != maze ||
        oldDelegate.character.id != character.id ||
        oldDelegate.trail.length != trail.length ||
        oldDelegate.collectedGems.length != collectedGems.length ||
        oldDelegate.hintPath.length != hintPath.length;
  }
}
