import 'dart:math';

enum SpellingDifficulty {
  starter(label: '3-Letter Words'),
  all(label: 'All Words');

  const SpellingDifficulty({required this.label});
  final String label;
}

class SpellingWord {
  const SpellingWord({
    required this.word,
    required this.imageAsset,
    required this.distractors,
  });

  final String word;
  final String imageAsset;
  final List<String> distractors;
}

class SpellingQuestion {
  const SpellingQuestion({
    required this.target,
    required this.choices,
  });

  final SpellingWord target;
  final List<String> choices;
}

/// Pure Dart word bank and quiz builder for the picture Spelling Test.
class SpellingLogic {
  SpellingLogic._();

  static const List<SpellingWord> wordBank = [
    SpellingWord(
      word: 'CAT',
      imageAsset: 'assets/images/spelling/cat.jpg',
      distractors: ['BAT', 'CAR', 'HAT'],
    ),
    SpellingWord(
      word: 'DOG',
      imageAsset: 'assets/images/spelling/dog.jpg',
      distractors: ['LOG', 'FROG', 'DUCK'],
    ),
    SpellingWord(
      word: 'SUN',
      imageAsset: 'assets/images/spelling/sun.jpg',
      distractors: ['RUN', 'FUN', 'BUN'],
    ),
    SpellingWord(
      word: 'CAR',
      imageAsset: 'assets/images/spelling/car.jpg',
      distractors: ['CAT', 'JAR', 'STAR'],
    ),
    SpellingWord(
      word: 'HAT',
      imageAsset: 'assets/images/spelling/hat.jpg',
      distractors: ['CAT', 'MAT', 'BAT'],
    ),
    SpellingWord(
      word: 'FISH',
      imageAsset: 'assets/images/spelling/fish.jpg',
      distractors: ['DISH', 'WISH', 'FROG'],
    ),
    SpellingWord(
      word: 'FROG',
      imageAsset: 'assets/images/spelling/frog.jpg',
      distractors: ['DOG', 'FISH', 'FLAG'],
    ),
    SpellingWord(
      word: 'CAKE',
      imageAsset: 'assets/images/spelling/cake.jpg',
      distractors: ['LAKE', 'MAKE', 'BIKE'],
    ),
  ];

  static List<SpellingQuestion> buildQuiz(
    SpellingDifficulty difficulty, {
    Random? random,
  }) {
    final rng = random ?? Random();
    final filtered = difficulty == SpellingDifficulty.starter
        ? wordBank.where((w) => w.word.length == 3).toList()
        : List<SpellingWord>.from(wordBank);

    filtered.shuffle(rng);

    return filtered.map((entry) {
      final choices = <String>[entry.word, ...entry.distractors]..shuffle(rng);
      return SpellingQuestion(target: entry, choices: choices);
    }).toList();
  }
}
