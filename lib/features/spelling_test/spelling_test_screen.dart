import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/audio_service.dart';
import '../../app/player_state.dart';
import '../../app/progress_service.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import '../../shared/widgets/toy_button.dart';
import 'spelling_logic.dart';

enum _PipMood { curious, cheer, encourage }

class SpellingTestScreen extends StatefulWidget {
  const SpellingTestScreen({super.key});

  @override
  State<SpellingTestScreen> createState() => _SpellingTestScreenState();
}

class _SpellingTestScreenState extends State<SpellingTestScreen> {
  SpellingDifficulty _difficulty = SpellingDifficulty.all;
  SpellingMode _mode = SpellingMode.wholeWord;
  late List<SpellingQuestion> _questions;
  int _currentIndex = 0;
  int _firstTryCorrect = 0;
  bool _hadWrongAttempt = false;
  bool _solvedCurrent = false;
  _PipMood _pipMood = _PipMood.curious;
  final Set<String> _wrongSelections = {};
  String _feedback = 'Which word matches the picture?';

  @override
  void initState() {
    super.initState();
    _startQuiz();
  }

  void _startQuiz() {
    setState(() {
      _questions = SpellingLogic.buildQuiz(_difficulty, mode: _mode);
      _currentIndex = 0;
      _firstTryCorrect = 0;
      _hadWrongAttempt = false;
      _solvedCurrent = false;
      _pipMood = _PipMood.curious;
      _wrongSelections.clear();
      _feedback = _mode == SpellingMode.missingLetter
          ? 'Which letter completes the word?'
          : 'Which word matches the picture?';
    });
  }

  void _selectChoice(String choice) {
    if (_solvedCurrent) return;
    final question = _questions[_currentIndex];

    if (choice == question.correctChoice) {
      AudioService.instance.playMatch();
      setState(() {
        _solvedCurrent = true;
        _pipMood = _PipMood.cheer;
        if (!_hadWrongAttempt) {
          _firstTryCorrect++;
        }
        _feedback = 'Great job! That is ${question.target.word}!';
      });

      Future<void>.delayed(const Duration(milliseconds: 780), () {
        if (!mounted) return;
        if (_currentIndex + 1 < _questions.length) {
          AudioService.instance.playFlip();
          setState(() {
            _currentIndex++;
            _hadWrongAttempt = false;
            _solvedCurrent = false;
            _pipMood = _PipMood.curious;
            _wrongSelections.clear();
            _feedback = _mode == SpellingMode.missingLetter
                ? 'Which letter completes the word?'
                : 'Which word matches the picture?';
          });
        } else {
          final total = _questions.length;
          final stars = _firstTryCorrect >= total - 1
              ? 3
              : _firstTryCorrect >= (total / 2).ceil()
              ? 2
              : 1;
          final reward = ProgressService.instance.recordGameReward(
            affinity: AffinityTag.scholar,
            stars: stars,
            baseCoins: 8 + (_firstTryCorrect ~/ 2),
          );
          showCelebrationDialog(
            context: context,
            title: 'Spelling Star!',
            message: 'You got $_firstTryCorrect of $total on the first try!',
            accentColor: const Color(0xFF2E855B),
            stars: stars,
            reward: reward,
            onPlayAgain: _startQuiz,
          );
        }
      });
    } else {
      AudioService.instance.playWrong();
      setState(() {
        _hadWrongAttempt = true;
        _pipMood = _PipMood.encourage;
        _wrongSelections.add(choice);
        _feedback = 'Almost! Pip believes in you—try another word.';
      });
    }
  }

  String get _pipAsset {
    switch (_pipMood) {
      case _PipMood.curious:
        return 'assets/images/spelling_mascot/pip_curious.jpg';
      case _PipMood.cheer:
        return 'assets/images/spelling_mascot/pip_cheer.jpg';
      case _PipMood.encourage:
        return 'assets/images/spelling_mascot/pip_encourage.jpg';
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];

    return GameScaffold(
      title: 'Spell Fun',
      accentColor: const Color(0xFF2E855B),
      actions: [
        IconButton(
          key: const Key('spelling_reset_button'),
          tooltip: 'Restart Quiz',
          icon: const Icon(Icons.refresh_rounded, size: 28),
          onPressed: () {
            AudioService.instance.playTap();
            _startQuiz();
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
              SegmentedButton<SpellingDifficulty>(
                key: const Key('spelling_difficulty_selector'),
                segments: [
                  for (final diff in SpellingDifficulty.values)
                    ButtonSegment(value: diff, label: Text(diff.label)),
                ],
                selected: {_difficulty},
                onSelectionChanged: (sel) {
                  AudioService.instance.playTap();
                  setState(() => _difficulty = sel.first);
                  _startQuiz();
                },
              ),
              FilterChip(
                key: const Key('spelling_missing_letter_toggle'),
                avatar: const Icon(Icons.abc_rounded, size: 18),
                label: const Text('Missing Letter'),
                selected: _mode == SpellingMode.missingLetter,
                onSelected: (v) {
                  AudioService.instance.playTap();
                  setState(
                    () => _mode = v
                        ? SpellingMode.missingLetter
                        : SpellingMode.wholeWord,
                  );
                  _startQuiz();
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 22,
                  child: CustomPaint(
                    painter: _BloomingVinePainter(
                      total: _questions.length,
                      completed: _currentIndex + (_solvedCurrent ? 1 : 0),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${_currentIndex + 1} / ${_questions.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: Color(0xFF2D2640),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFDF5E8), Color(0xFFF6E8D8)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFF9BB89E), width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Color(0xFFD8C3AE), offset: Offset(0, 6)),
                ],
              ),
              padding: const EdgeInsets.all(14),
              child: Stack(
                children: [
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutBack,
                          ),
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        key: ValueKey(question.target.word),
                        width: 148,
                        height: 148,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDF9),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFE9B949),
                            width: 4,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33D8C3AE),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          question.target.imageAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.image_rounded,
                            size: 80,
                            color: Color(0xFF2E855B),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Container(
                        key: ValueKey(_pipMood),
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF9BB89E),
                            width: 2.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            _pipAsset,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.pets_rounded,
                              color: Color(0xFF2E855B),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (question.maskedWord != null) ...[
            Container(
              key: const Key('spelling_masked_word'),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _solvedCurrent
                      ? const Color(0xFF2E855B)
                      : const Color(0xFFE9B949),
                  width: 2.5,
                ),
              ),
              child: Text(
                _solvedCurrent
                    ? question.target.word.split('').join(' ')
                    : question.maskedWord!,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                  color: Color(0xFF2D2640),
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            _feedback,
            key: const Key('spelling_feedback_text'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _solvedCurrent
                  ? const Color(0xFF2E855B)
                  : const Color(0xFF2D2640),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final buttonWidth = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final choice in question.choices)
                    SizedBox(
                      width: buttonWidth,
                      height: 60,
                      child: _ChoiceButton(
                        word: choice,
                        isCorrect:
                            _solvedCurrent && choice == question.correctChoice,
                        isWrong: _wrongSelections.contains(choice),
                        onPressed: () => _selectChoice(choice),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _BloomingVinePainter extends CustomPainter {
  const _BloomingVinePainter({required this.total, required this.completed});

  final int total;
  final int completed;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    canvas.drawLine(
      Offset(8, cy),
      Offset(size.width - 8, cy),
      Paint()
        ..color = const Color(0xFF9BB89E)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    final count = math.max(total, 1);
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.5 : i / (count - 1);
      final x = 8 + t * (size.width - 16);
      final bloomed = i < completed;
      canvas.drawCircle(
        Offset(x, cy),
        bloomed ? 5.0 : 3.2,
        Paint()
          ..color = bloomed ? const Color(0xFFE9B949) : const Color(0xFFDDE6DC),
      );
      if (bloomed) {
        canvas.drawCircle(
          Offset(x, cy),
          2.2,
          Paint()..color = const Color(0xFF2E855B),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BloomingVinePainter oldDelegate) =>
      oldDelegate.completed != completed || oldDelegate.total != total;
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.word,
    required this.isCorrect,
    required this.isWrong,
    required this.onPressed,
  });

  final String word;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color cardColor;
    final Color textColor;
    if (isCorrect) {
      cardColor = const Color(0xFF2E855B);
      textColor = Colors.white;
    } else if (isWrong) {
      cardColor = const Color(0xFFF8E6E0);
      textColor = const Color(0xFF7D6761);
    } else {
      cardColor = const Color(0xFFFFFDF7);
      textColor = const Color(0xFF2D2640);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: isWrong ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 280),
      builder: (context, wiggle, child) {
        final dx = isWrong ? math.sin(wiggle * math.pi * 4) * 5.0 : 0.0;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: ToyCard(
        tapKey: Key('spelling_choice_$word'),
        color: cardColor,
        borderRadius: 20,
        depth: isWrong ? 1 : 5,
        onTap: isWrong ? null : onPressed,
        child: Center(
          child: Text(
            word,
            style: TextStyle(
              color: textColor,
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
