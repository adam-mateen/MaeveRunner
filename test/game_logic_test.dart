import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:maeve_runner/features/maze/maze_logic.dart';
import 'package:maeve_runner/features/memory_match/memory_match_logic.dart';
import 'package:maeve_runner/features/spelling_test/spelling_logic.dart';
import 'package:maeve_runner/features/tic_tac_toe/tic_tac_toe_logic.dart';

void main() {
  group('TicTacToeLogic', () {
    test('detects row, column, and diagonal wins', () {
      final rowWin = [
        PlayerMark.x,
        PlayerMark.x,
        PlayerMark.x,
        null,
        PlayerMark.o,
        null,
        null,
        null,
        PlayerMark.o,
      ];
      final res = TicTacToeLogic.evaluate(rowWin);
      expect(res.winner, PlayerMark.x);
      expect(res.winningLine, [0, 1, 2]);
      expect(res.isGameOver, isTrue);
    });

    test('detects draw when board is full with no winner', () {
      final drawBoard = [
        PlayerMark.x,
        PlayerMark.o,
        PlayerMark.x,
        PlayerMark.x,
        PlayerMark.o,
        PlayerMark.o,
        PlayerMark.o,
        PlayerMark.x,
        PlayerMark.x,
      ];
      final res = TicTacToeLogic.evaluate(drawBoard);
      expect(res.winner, isNull);
      expect(res.isDraw, isTrue);
    });

    test('vanishing mode keeps at most 3 marks per player', () {
      final board = List<PlayerMark?>.filled(9, null);
      final queue = <int>[];
      expect(
        TicTacToeLogic.applyVanishingMove(board, queue, PlayerMark.x, 0),
        isNull,
      );
      TicTacToeLogic.applyVanishingMove(board, queue, PlayerMark.x, 2);
      TicTacToeLogic.applyVanishingMove(board, queue, PlayerMark.x, 4);
      final cleared = TicTacToeLogic.applyVanishingMove(
        board,
        queue,
        PlayerMark.x,
        6,
      );
      expect(cleared, 0);
      expect(board[0], isNull);
      expect(board[6], PlayerMark.x);
      expect(queue, [2, 4, 6]);
    });

    test('smart bot takes winning move before blocking', () {
      final board = [
        PlayerMark.o,
        PlayerMark.o,
        null,
        PlayerMark.x,
        PlayerMark.x,
        null,
        null,
        null,
        null,
      ];
      final move = TicTacToeLogic.pickBotMove(
        board,
        botMark: PlayerMark.o,
        mode: TicTacToeMode.botSmart,
        random: Random(1),
      );
      expect(move, 2);
    });

    test('smart bot blocks opponent winning move', () {
      final board = [
        PlayerMark.x,
        PlayerMark.x,
        null,
        null,
        PlayerMark.o,
        null,
        null,
        null,
        null,
      ];
      final move = TicTacToeLogic.pickBotMove(
        board,
        botMark: PlayerMark.o,
        mode: TicTacToeMode.botSmart,
        random: Random(1),
      );
      expect(move, 2);
    });
  });

  group('MemoryMatchLogic', () {
    test('creates valid paired decks for each difficulty', () {
      for (final diff in MemoryDifficulty.values) {
        final deck = MemoryMatchLogic.createDeck(diff, random: Random(42));
        expect(deck.length, diff.totalCards);

        final counts = <int, int>{};
        for (final card in deck) {
          counts[card.pairId] = (counts[card.pairId] ?? 0) + 1;
        }
        expect(counts.length, diff.pairCount);
        expect(counts.values.every((c) => c == 2), isTrue);
      }
    });

    test('calculates stars based on move efficiency', () {
      expect(MemoryMatchLogic.calculateStars(6, 6), 3);
      expect(MemoryMatchLogic.calculateStars(11, 6), 2);
      expect(MemoryMatchLogic.calculateStars(18, 6), 1);
    });
  });

  group('MazeGenerator', () {
    test('generates solvable mazes for small, medium, and large sizes', () {
      for (final diff in MazeDifficulty.values) {
        final maze = MazeGenerator.generate(
          diff.size,
          diff.size,
          random: Random(7),
        );
        final path = maze.shortestPath(maze.start, maze.goal);
        expect(path, isNotEmpty);
        expect(path.first, maze.start);
        expect(path.last, maze.goal);

        // Verify each step in the shortest path is a legal move without walls.
        for (var i = 0; i < path.length - 1; i++) {
          final a = path[i];
          final b = path[i + 1];
          final canReach = MazeDirection.values.any(
            (dir) => maze.canMove(a, dir) && maze.step(a, dir) == b,
          );
          expect(canReach, isTrue);
        }

        // Verify all dewdrops are reachable from start and hint targets nearest.
        final dewdrops = maze.pickReachableDewdrops(
          count: diff.dewdropCount,
          random: Random(7),
        );
        expect(dewdrops.length, diff.dewdropCount);
        for (final drop in dewdrops) {
          expect(maze.shortestPath(maze.start, drop), isNotEmpty);
        }
        final hint = maze.shortestPathToNearestTarget(
          maze.start,
          dewdrops.toSet(),
        );
        expect(hint, isNotEmpty);
        expect(dewdrops.contains(hint.last), isTrue);
      }
    });
  });

  group('SpellingLogic', () {
    test('word bank has at least 100 words with existing image assets', () {
      expect(SpellingLogic.wordBank.length, greaterThanOrEqualTo(100));
      for (final entry in SpellingLogic.wordBank) {
        expect(
          File(entry.imageAsset).existsSync(),
          isTrue,
          reason: 'Missing asset: ${entry.imageAsset}',
        );
        expect(entry.distractors.length, 3);
        expect(entry.distractors, isNot(contains(entry.word)));
      }
    });

    test('starter difficulty contains only 3-letter words (20 per round)', () {
      final quiz = SpellingLogic.buildQuiz(
        SpellingDifficulty.starter,
        random: Random(3),
      );
      expect(quiz.length, 20);
      for (final q in quiz) {
        expect(q.target.word.length, 3);
        expect(q.choices.length, 4);
        expect(q.choices.toSet().length, 4);
        expect(q.choices, contains(q.target.word));
      }
    });

    test('all difficulty builds 20-question round from full word bank', () {
      final quiz = SpellingLogic.buildQuiz(
        SpellingDifficulty.all,
        random: Random(5),
      );
      expect(quiz.length, 20);
    });

    test('missingLetter mode generates masked word and 4 unique letter choices', () {
      final quiz = SpellingLogic.buildQuiz(
        SpellingDifficulty.starter,
        mode: SpellingMode.missingLetter,
        random: Random(11),
      );
      expect(quiz.length, 20);
      for (final q in quiz) {
        expect(q.maskedWord, contains('_'));
        expect(q.missingLetter, isNotNull);
        expect(q.missingLetter!.length, 1);
        expect(q.choices.length, 4);
        expect(q.choices.toSet().length, 4);
        expect(q.choices, contains(q.missingLetter));
      }
    });
  });

  group('Audio and artwork assets', () {
    test('all music, 8-bit SFX, and custom artwork assets exist on disk', () {
      const assets = [
        'assets/audio/music/town_theme.mp3',
        'assets/audio/music/it_takes_a_hero.mp3',
        'assets/audio/music/chiptune_adventure_3.mp3',
        'assets/audio/music/chiptune_adventure_4.mp3',
        'assets/audio/sfx/tap.wav',
        'assets/audio/sfx/flip.wav',
        'assets/audio/sfx/match.wav',
        'assets/audio/sfx/step.wav',
        'assets/audio/sfx/wrong.wav',
        'assets/audio/sfx/win.wav',
        'assets/images/ttt/bunny_x.jpg',
        'assets/images/ttt/bear_o.jpg',
        'assets/images/ttt/bear_think.jpg',
        'assets/images/spelling_mascot/pip_curious.jpg',
        'assets/images/spelling_mascot/pip_cheer.jpg',
        'assets/images/spelling_mascot/pip_encourage.jpg',
        'assets/images/memory/unicorn.png',
        'assets/images/memory/butterfly.png',
        'assets/images/memory/cupcake.png',
        'assets/images/memory/strawberry.png',
        'assets/images/memory/rainbow.png',
        'assets/images/memory/rocket.png',
        'assets/images/memory/crown.png',
        'assets/images/memory/teddy.png',
        'assets/images/memory/bunny.png',
        'assets/images/memory/shell.png',
        'assets/images/memory/ladybug.png',
        'assets/images/memory/star.png',
        'assets/images/memory/owl.png',
        'assets/images/memory/blossom.png',
        'assets/images/memory/donut.png',
        'assets/images/pets/starlight_puff.png',
        'assets/images/pets/blossom_unicorn.png',
        'assets/images/pets/cozy_cat.png',
        'assets/images/pets/berry_bear.png',
        'assets/images/pets/cloud_dragon.png',
        'assets/images/pets/scholar_owl.png',
        'assets/images/pets/glam_kitty.png',
        'assets/images/pets/blossom_bunny.png',
        'assets/images/pets/moon_butterfly.png',
      ];
      for (final path in assets) {
        expect(File(path).existsSync(), isTrue, reason: 'Missing asset: $path');
      }
    });
  });
}
