import 'package:material_ui/material_ui.dart';
import '../../app/audio_service.dart';
import '../../app/theme.dart';
import '../../shared/widgets/celebration_dialog.dart';
import '../../shared/widgets/game_scaffold.dart';
import '../../shared/widgets/toy_button.dart';
import 'spelling_logic.dart';

class SpellingTestScreen extends StatefulWidget {
  const SpellingTestScreen({super.key});

  @override
  State<SpellingTestScreen> createState() => _SpellingTestScreenState();
}

class _SpellingTestScreenState extends State<SpellingTestScreen> {
  SpellingDifficulty _difficulty = SpellingDifficulty.all;
  late List<SpellingQuestion> _questions;
  int _currentIndex = 0;
  int _firstTryCorrect = 0;
  bool _hadWrongAttempt = false;
  bool _solvedCurrent = false;
  final Set<String> _wrongSelections = {};
  String _feedback = 'Which word matches the picture?';

  @override
  void initState() {
    super.initState();
    _startQuiz();
  }

  void _startQuiz() {
    setState(() {
      _questions = SpellingLogic.buildQuiz(_difficulty);
      _currentIndex = 0;
      _firstTryCorrect = 0;
      _hadWrongAttempt = false;
      _solvedCurrent = false;
      _wrongSelections.clear();
      _feedback = 'Which word matches the picture?';
    });
  }

  void _selectChoice(String choice) {
    if (_solvedCurrent) return;
    final question = _questions[_currentIndex];

    if (choice == question.target.word) {
      AudioService.instance.playMatch();
      setState(() {
        _solvedCurrent = true;
        if (!_hadWrongAttempt) {
          _firstTryCorrect++;
        }
        _feedback = 'Great job! That is ${question.target.word}!';
      });

      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        if (_currentIndex + 1 < _questions.length) {
          setState(() {
            _currentIndex++;
            _hadWrongAttempt = false;
            _solvedCurrent = false;
            _wrongSelections.clear();
            _feedback = 'Which word matches the picture?';
          });
        } else {
          final total = _questions.length;
          final stars = _firstTryCorrect >= total - 1
              ? 3
              : _firstTryCorrect >= (total / 2).ceil()
                  ? 2
                  : 1;
          showCelebrationDialog(
            context: context,
            title: 'Spelling Star!',
            message: 'You got $_firstTryCorrect of $total on the first try!',
            accentColor: MaeveTheme.blue,
            stars: stars,
            onPlayAgain: _startQuiz,
          );
        }
      });
    } else {
      AudioService.instance.playWrong();
      setState(() {
        _hadWrongAttempt = true;
        _wrongSelections.add(choice);
        _feedback = 'Almost! Try another word.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];

    return GameScaffold(
      title: 'Spelling Test',
      accentColor: MaeveTheme.blue,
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
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _questions.length,
                    minHeight: 12,
                    backgroundColor: Colors.white,
                    color: MaeveTheme.blue,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_currentIndex + 1} / ${_questions.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: MaeveTheme.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0xFFF1F7FF)],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    offset: Offset(0, 6),
                    blurRadius: 12,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: Image.asset(
                    question.target.imageAsset,
                    key: ValueKey(question.target.word),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_rounded,
                        size: 96,
                        color: MaeveTheme.blue,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _feedback,
            key: const Key('spelling_feedback_text'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _solvedCurrent ? MaeveTheme.green : MaeveTheme.ink,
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
                      height: 62,
                      child: _ChoiceButton(
                        word: choice,
                        isCorrect:
                            _solvedCurrent && choice == question.target.word,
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
      cardColor = MaeveTheme.green;
      textColor = Colors.white;
    } else if (isWrong) {
      cardColor = const Color(0xFFDDE1E8);
      textColor = Colors.black45;
    } else {
      cardColor = MaeveTheme.blue;
      textColor = Colors.white;
    }

    return ToyCard(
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
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
