import 'dart:math';

enum SpellingDifficulty {
  starter(label: '3-Letter Words'),
  all(label: 'All Words');

  const SpellingDifficulty({required this.label});
  final String label;
}

enum SpellingMode {
  wholeWord(label: 'Whole Word'),
  missingLetter(label: 'Missing Letter');

  const SpellingMode({required this.label});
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
    this.maskedWord,
    this.missingLetter,
  });

  final SpellingWord target;
  final List<String> choices;
  final String? maskedWord;
  final String? missingLetter;

  String get correctChoice => missingLetter ?? target.word;
}

/// Pure Dart word bank (110 words) and quiz builder for Spell Fun.
class SpellingLogic {
  SpellingLogic._();

  static const int defaultRoundLength = 20;

  static const List<SpellingWord> wordBank = [
    // Animals (30)
    SpellingWord(
      word: 'CAT',
      imageAsset: 'assets/images/spelling/cat.png',
      distractors: ['BAT', 'CAR', 'HAT'],
    ),
    SpellingWord(
      word: 'DOG',
      imageAsset: 'assets/images/spelling/dog.png',
      distractors: ['LOG', 'FROG', 'DOT'],
    ),
    SpellingWord(
      word: 'PIG',
      imageAsset: 'assets/images/spelling/pig.png',
      distractors: ['DIG', 'WIG', 'BIG'],
    ),
    SpellingWord(
      word: 'COW',
      imageAsset: 'assets/images/spelling/cow.png',
      distractors: ['BOW', 'NOW', 'OWL'],
    ),
    SpellingWord(
      word: 'FOX',
      imageAsset: 'assets/images/spelling/fox.png',
      distractors: ['BOX', 'SIX', 'FIX'],
    ),
    SpellingWord(
      word: 'BAT',
      imageAsset: 'assets/images/spelling/bat.png',
      distractors: ['CAT', 'HAT', 'RAT'],
    ),
    SpellingWord(
      word: 'BEE',
      imageAsset: 'assets/images/spelling/bee.png',
      distractors: ['SEE', 'TEA', 'PEA'],
    ),
    SpellingWord(
      word: 'ANT',
      imageAsset: 'assets/images/spelling/ant.png',
      distractors: ['ART', 'AND', 'ACT'],
    ),
    SpellingWord(
      word: 'OWL',
      imageAsset: 'assets/images/spelling/owl.png',
      distractors: ['COW', 'OIL', 'BOW'],
    ),
    SpellingWord(
      word: 'HEN',
      imageAsset: 'assets/images/spelling/hen.png',
      distractors: ['PEN', 'TEN', 'MEN'],
    ),
    SpellingWord(
      word: 'BUG',
      imageAsset: 'assets/images/spelling/bug.png',
      distractors: ['RUG', 'MUG', 'HUG'],
    ),
    SpellingWord(
      word: 'FROG',
      imageAsset: 'assets/images/spelling/frog.png',
      distractors: ['DOG', 'FLAG', 'FISH'],
    ),
    SpellingWord(
      word: 'DUCK',
      imageAsset: 'assets/images/spelling/duck.png',
      distractors: ['LUCK', 'BUCK', 'TRUCK'],
    ),
    SpellingWord(
      word: 'BEAR',
      imageAsset: 'assets/images/spelling/bear.png',
      distractors: ['PEAR', 'DEAR', 'EAR'],
    ),
    SpellingWord(
      word: 'LION',
      imageAsset: 'assets/images/spelling/lion.png',
      distractors: ['LINE', 'IRON', 'TIGER'],
    ),
    SpellingWord(
      word: 'FISH',
      imageAsset: 'assets/images/spelling/fish.png',
      distractors: ['DISH', 'WISH', 'FROG'],
    ),
    SpellingWord(
      word: 'CRAB',
      imageAsset: 'assets/images/spelling/crab.png',
      distractors: ['GRAB', 'CRIB', 'STAR'],
    ),
    SpellingWord(
      word: 'DEER',
      imageAsset: 'assets/images/spelling/deer.png',
      distractors: ['BEAR', 'DOOR', 'PEER'],
    ),
    SpellingWord(
      word: 'GOAT',
      imageAsset: 'assets/images/spelling/goat.png',
      distractors: ['BOAT', 'COAT', 'TOAD'],
    ),
    SpellingWord(
      word: 'WOLF',
      imageAsset: 'assets/images/spelling/wolf.png',
      distractors: ['GOLF', 'WOOD', 'WORM'],
    ),
    SpellingWord(
      word: 'SEAL',
      imageAsset: 'assets/images/spelling/seal.png',
      distractors: ['MEAL', 'REAL', 'SEAT'],
    ),
    SpellingWord(
      word: 'SWAN',
      imageAsset: 'assets/images/spelling/swan.png',
      distractors: ['SWIM', 'PLAN', 'SCAN'],
    ),
    SpellingWord(
      word: 'WORM',
      imageAsset: 'assets/images/spelling/worm.png',
      distractors: ['WARM', 'WORD', 'WORK'],
    ),
    SpellingWord(
      word: 'HORSE',
      imageAsset: 'assets/images/spelling/horse.png',
      distractors: ['HOUSE', 'MOUSE', 'HOSE'],
    ),
    SpellingWord(
      word: 'SHEEP',
      imageAsset: 'assets/images/spelling/sheep.png',
      distractors: ['SLEEP', 'SHEET', 'SWEET'],
    ),
    SpellingWord(
      word: 'MOUSE',
      imageAsset: 'assets/images/spelling/mouse.png',
      distractors: ['HOUSE', 'HORSE', 'MOOSE'],
    ),
    SpellingWord(
      word: 'TIGER',
      imageAsset: 'assets/images/spelling/tiger.png',
      distractors: ['LION', 'RIVER', 'TIMER'],
    ),
    SpellingWord(
      word: 'WHALE',
      imageAsset: 'assets/images/spelling/whale.png',
      distractors: ['WHEEL', 'WHITE', 'SHARK'],
    ),
    SpellingWord(
      word: 'SHARK',
      imageAsset: 'assets/images/spelling/shark.png',
      distractors: ['SPARK', 'SHARP', 'WHALE'],
    ),
    SpellingWord(
      word: 'SNAIL',
      imageAsset: 'assets/images/spelling/snail.png',
      distractors: ['TRAIL', 'NAIL', 'TAIL'],
    ),

    // Food & Treats (24)
    SpellingWord(
      word: 'EGG',
      imageAsset: 'assets/images/spelling/egg.png',
      distractors: ['LEG', 'BAG', 'PEG'],
    ),
    SpellingWord(
      word: 'PIE',
      imageAsset: 'assets/images/spelling/pie.png',
      distractors: ['TIE', 'PIG', 'PEA'],
    ),
    SpellingWord(
      word: 'TEA',
      imageAsset: 'assets/images/spelling/tea.png',
      distractors: ['SEA', 'PEA', 'BEE'],
    ),
    SpellingWord(
      word: 'JAM',
      imageAsset: 'assets/images/spelling/jam.png',
      distractors: ['HAM', 'JAR', 'RAM'],
    ),
    SpellingWord(
      word: 'NUT',
      imageAsset: 'assets/images/spelling/nut.png',
      distractors: ['HUT', 'CUT', 'NET'],
    ),
    SpellingWord(
      word: 'PEA',
      imageAsset: 'assets/images/spelling/pea.png',
      distractors: ['TEA', 'SEA', 'PIE'],
    ),
    SpellingWord(
      word: 'CAKE',
      imageAsset: 'assets/images/spelling/cake.png',
      distractors: ['LAKE', 'MAKE', 'BAKE'],
    ),
    SpellingWord(
      word: 'MILK',
      imageAsset: 'assets/images/spelling/milk.png',
      distractors: ['SILK', 'MINT', 'MILL'],
    ),
    SpellingWord(
      word: 'CORN',
      imageAsset: 'assets/images/spelling/corn.png',
      distractors: ['HORN', 'BORN', 'COIN'],
    ),
    SpellingWord(
      word: 'PEAR',
      imageAsset: 'assets/images/spelling/pear.png',
      distractors: ['BEAR', 'DEAR', 'PEAS'],
    ),
    SpellingWord(
      word: 'KIWI',
      imageAsset: 'assets/images/spelling/kiwi.png',
      distractors: ['KING', 'KITE', 'KISS'],
    ),
    SpellingWord(
      word: 'PLUM',
      imageAsset: 'assets/images/spelling/plum.png',
      distractors: ['PLUS', 'DRUM', 'PLAN'],
    ),
    SpellingWord(
      word: 'TACO',
      imageAsset: 'assets/images/spelling/taco.png',
      distractors: ['TAKE', 'TAPE', 'TAIL'],
    ),
    SpellingWord(
      word: 'SOUP',
      imageAsset: 'assets/images/spelling/soup.png',
      distractors: ['SOAP', 'SOFT', 'SOUR'],
    ),
    SpellingWord(
      word: 'RICE',
      imageAsset: 'assets/images/spelling/rice.png',
      distractors: ['MICE', 'NICE', 'ICE'],
    ),
    SpellingWord(
      word: 'MEAT',
      imageAsset: 'assets/images/spelling/meat.png',
      distractors: ['SEAT', 'HEAT', 'NEAT'],
    ),
    SpellingWord(
      word: 'APPLE',
      imageAsset: 'assets/images/spelling/apple.png',
      distractors: ['MAPLE', 'APRIL', 'GRAPE'],
    ),
    SpellingWord(
      word: 'BREAD',
      imageAsset: 'assets/images/spelling/bread.png',
      distractors: ['BREAK', 'BEARD', 'DREAM'],
    ),
    SpellingWord(
      word: 'PIZZA',
      imageAsset: 'assets/images/spelling/pizza.png',
      distractors: ['PLAZA', 'PASTA', 'PRIZE'],
    ),
    SpellingWord(
      word: 'DONUT',
      imageAsset: 'assets/images/spelling/donut.png',
      distractors: ['DOUGH', 'COUNT', 'CANDY'],
    ),
    SpellingWord(
      word: 'GRAPE',
      imageAsset: 'assets/images/spelling/grape.png',
      distractors: ['GREAT', 'GRASS', 'APPLE'],
    ),
    SpellingWord(
      word: 'MANGO',
      imageAsset: 'assets/images/spelling/mango.png',
      distractors: ['MAGIC', 'MELON', 'LEMON'],
    ),
    SpellingWord(
      word: 'LEMON',
      imageAsset: 'assets/images/spelling/lemon.png',
      distractors: ['MELON', 'MANGO', 'LION'],
    ),
    SpellingWord(
      word: 'CANDY',
      imageAsset: 'assets/images/spelling/candy.png',
      distractors: ['SANDY', 'HANDY', 'WINDY'],
    ),

    // Nature & Weather (18)
    SpellingWord(
      word: 'SUN',
      imageAsset: 'assets/images/spelling/sun.png',
      distractors: ['RUN', 'FUN', 'BUN'],
    ),
    SpellingWord(
      word: 'ICE',
      imageAsset: 'assets/images/spelling/ice.png',
      distractors: ['RICE', 'MICE', 'ACE'],
    ),
    SpellingWord(
      word: 'SKY',
      imageAsset: 'assets/images/spelling/sky.png',
      distractors: ['FLY', 'SHY', 'SKI'],
    ),
    SpellingWord(
      word: 'SEA',
      imageAsset: 'assets/images/spelling/sea.png',
      distractors: ['TEA', 'PEA', 'SEE'],
    ),
    SpellingWord(
      word: 'MOON',
      imageAsset: 'assets/images/spelling/moon.png',
      distractors: ['SOON', 'NOON', 'SPOON'],
    ),
    SpellingWord(
      word: 'STAR',
      imageAsset: 'assets/images/spelling/star.png',
      distractors: ['STIR', 'STAY', 'CAR'],
    ),
    SpellingWord(
      word: 'TREE',
      imageAsset: 'assets/images/spelling/tree.png',
      distractors: ['FREE', 'THREE', 'BEE'],
    ),
    SpellingWord(
      word: 'LEAF',
      imageAsset: 'assets/images/spelling/leaf.png',
      distractors: ['LOAF', 'LEFT', 'LEAN'],
    ),
    SpellingWord(
      word: 'RAIN',
      imageAsset: 'assets/images/spelling/rain.png',
      distractors: ['TRAIN', 'PAIN', 'MAIN'],
    ),
    SpellingWord(
      word: 'SNOW',
      imageAsset: 'assets/images/spelling/snow.png',
      distractors: ['SLOW', 'SHOW', 'GROW'],
    ),
    SpellingWord(
      word: 'FIRE',
      imageAsset: 'assets/images/spelling/fire.png',
      distractors: ['TIRE', 'WIRE', 'FIVE'],
    ),
    SpellingWord(
      word: 'ROCK',
      imageAsset: 'assets/images/spelling/rock.png',
      distractors: ['SOCK', 'LOCK', 'CLOCK'],
    ),
    SpellingWord(
      word: 'ROSE',
      imageAsset: 'assets/images/spelling/rose.png',
      distractors: ['NOSE', 'HOSE', 'ROPE'],
    ),
    SpellingWord(
      word: 'SEED',
      imageAsset: 'assets/images/spelling/seed.png',
      distractors: ['FEED', 'WEED', 'READ'],
    ),
    SpellingWord(
      word: 'WOOD',
      imageAsset: 'assets/images/spelling/wood.png',
      distractors: ['GOOD', 'FOOD', 'WOOL'],
    ),
    SpellingWord(
      word: 'CLOUD',
      imageAsset: 'assets/images/spelling/cloud.png',
      distractors: ['CLOWN', 'CROWD', 'LOUD'],
    ),
    SpellingWord(
      word: 'PLANT',
      imageAsset: 'assets/images/spelling/plant.png',
      distractors: ['PLANE', 'PLATE', 'PAINT'],
    ),
    SpellingWord(
      word: 'EARTH',
      imageAsset: 'assets/images/spelling/earth.png',
      distractors: ['HEART', 'WATER', 'WORLD'],
    ),

    // Vehicles & Everyday Things (20)
    SpellingWord(
      word: 'CAR',
      imageAsset: 'assets/images/spelling/car.png',
      distractors: ['CAT', 'JAR', 'STAR'],
    ),
    SpellingWord(
      word: 'BUS',
      imageAsset: 'assets/images/spelling/bus.png',
      distractors: ['BUG', 'BUN', 'CUP'],
    ),
    SpellingWord(
      word: 'VAN',
      imageAsset: 'assets/images/spelling/van.png',
      distractors: ['CAN', 'FAN', 'PAN'],
    ),
    SpellingWord(
      word: 'KEY',
      imageAsset: 'assets/images/spelling/key.png',
      distractors: ['BEE', 'HEY', 'KITE'],
    ),
    SpellingWord(
      word: 'BED',
      imageAsset: 'assets/images/spelling/bed.png',
      distractors: ['RED', 'FED', 'BAD'],
    ),
    SpellingWord(
      word: 'BOX',
      imageAsset: 'assets/images/spelling/box.png',
      distractors: ['FOX', 'BOY', 'SIX'],
    ),
    SpellingWord(
      word: 'CUP',
      imageAsset: 'assets/images/spelling/cup.png',
      distractors: ['CAP', 'PUP', 'CUT'],
    ),
    SpellingWord(
      word: 'HAT',
      imageAsset: 'assets/images/spelling/hat.png',
      distractors: ['CAT', 'MAT', 'BAT'],
    ),
    SpellingWord(
      word: 'PEN',
      imageAsset: 'assets/images/spelling/pen.png',
      distractors: ['HEN', 'TEN', 'PAN'],
    ),
    SpellingWord(
      word: 'MAP',
      imageAsset: 'assets/images/spelling/map.png',
      distractors: ['CAP', 'NAP', 'TAP'],
    ),
    SpellingWord(
      word: 'BIKE',
      imageAsset: 'assets/images/spelling/bike.png',
      distractors: ['LIKE', 'HIKE', 'KITE'],
    ),
    SpellingWord(
      word: 'BOAT',
      imageAsset: 'assets/images/spelling/boat.png',
      distractors: ['COAT', 'GOAT', 'BOOT'],
    ),
    SpellingWord(
      word: 'SHIP',
      imageAsset: 'assets/images/spelling/ship.png',
      distractors: ['SHOP', 'CHIP', 'SKIP'],
    ),
    SpellingWord(
      word: 'TAXI',
      imageAsset: 'assets/images/spelling/taxi.png',
      distractors: ['TALL', 'TENT', 'TACO'],
    ),
    SpellingWord(
      word: 'BOOK',
      imageAsset: 'assets/images/spelling/book.png',
      distractors: ['LOOK', 'COOK', 'BOOT'],
    ),
    SpellingWord(
      word: 'BALL',
      imageAsset: 'assets/images/spelling/ball.png',
      distractors: ['BELL', 'TALL', 'FALL'],
    ),
    SpellingWord(
      word: 'BELL',
      imageAsset: 'assets/images/spelling/bell.png',
      distractors: ['BALL', 'WELL', 'SELL'],
    ),
    SpellingWord(
      word: 'DOOR',
      imageAsset: 'assets/images/spelling/door.png',
      distractors: ['DEER', 'POOR', 'FLOOR'],
    ),
    SpellingWord(
      word: 'LAMP',
      imageAsset: 'assets/images/spelling/lamp.png',
      distractors: ['CAMP', 'JUMP', 'LUMP'],
    ),
    SpellingWord(
      word: 'KITE',
      imageAsset: 'assets/images/spelling/kite.png',
      distractors: ['BIKE', 'BITE', 'SITE'],
    ),

    // Clothes, Toys & More (18)
    SpellingWord(
      word: 'BAG',
      imageAsset: 'assets/images/spelling/bag.png',
      distractors: ['BUG', 'BIG', 'TAG'],
    ),
    SpellingWord(
      word: 'BOW',
      imageAsset: 'assets/images/spelling/bow.png',
      distractors: ['COW', 'BOX', 'ROW'],
    ),
    SpellingWord(
      word: 'CAP',
      imageAsset: 'assets/images/spelling/cap.png',
      distractors: ['CUP', 'MAP', 'CAT'],
    ),
    SpellingWord(
      word: 'FAN',
      imageAsset: 'assets/images/spelling/fan.png',
      distractors: ['VAN', 'CAN', 'FUN'],
    ),
    SpellingWord(
      word: 'MOP',
      imageAsset: 'assets/images/spelling/mop.png',
      distractors: ['TOP', 'HOP', 'MAP'],
    ),
    SpellingWord(
      word: 'SHOE',
      imageAsset: 'assets/images/spelling/shoe.png',
      distractors: ['SHOW', 'SHOP', 'SOCK'],
    ),
    SpellingWord(
      word: 'SOCK',
      imageAsset: 'assets/images/spelling/sock.png',
      distractors: ['ROCK', 'LOCK', 'SHOE'],
    ),
    SpellingWord(
      word: 'COAT',
      imageAsset: 'assets/images/spelling/coat.png',
      distractors: ['BOAT', 'GOAT', 'COLD'],
    ),
    SpellingWord(
      word: 'RING',
      imageAsset: 'assets/images/spelling/ring.png',
      distractors: ['SING', 'KING', 'WING'],
    ),
    SpellingWord(
      word: 'DRUM',
      imageAsset: 'assets/images/spelling/drum.png',
      distractors: ['PLUM', 'DROP', 'SWIM'],
    ),
    SpellingWord(
      word: 'GIFT',
      imageAsset: 'assets/images/spelling/gift.png',
      distractors: ['LIFT', 'SOFT', 'GOLD'],
    ),
    SpellingWord(
      word: 'FLAG',
      imageAsset: 'assets/images/spelling/flag.png',
      distractors: ['FROG', 'FLAT', 'BAG'],
    ),
    SpellingWord(
      word: 'COIN',
      imageAsset: 'assets/images/spelling/coin.png',
      distractors: ['CORN', 'JOIN', 'GOLD'],
    ),
    SpellingWord(
      word: 'LOCK',
      imageAsset: 'assets/images/spelling/lock.png',
      distractors: ['ROCK', 'SOCK', 'LOOK'],
    ),
    SpellingWord(
      word: 'TRAIN',
      imageAsset: 'assets/images/spelling/train.png',
      distractors: ['BRAIN', 'RAIN', 'TRAIL'],
    ),
    SpellingWord(
      word: 'PLANE',
      imageAsset: 'assets/images/spelling/plane.png',
      distractors: ['PLANT', 'PLATE', 'TRAIN'],
    ),
    SpellingWord(
      word: 'CLOCK',
      imageAsset: 'assets/images/spelling/clock.png',
      distractors: ['BLOCK', 'ROCK', 'CLOUD'],
    ),
    SpellingWord(
      word: 'CROWN',
      imageAsset: 'assets/images/spelling/crown.png',
      distractors: ['CLOWN', 'BROWN', 'CLOUD'],
    ),
  ];

  static List<SpellingQuestion> buildQuiz(
    SpellingDifficulty difficulty, {
    SpellingMode mode = SpellingMode.wholeWord,
    int questionCount = defaultRoundLength,
    Random? random,
  }) {
    final rng = random ?? Random();
    final filtered = difficulty == SpellingDifficulty.starter
        ? wordBank.where((w) => w.word.length == 3).toList()
        : List<SpellingWord>.from(wordBank);

    filtered.shuffle(rng);
    final selected = filtered.take(questionCount.clamp(1, filtered.length));

    if (mode == SpellingMode.missingLetter) {
      const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
      return selected.map((entry) {
        final word = entry.word;
        final hideIndex = word.length > 2 ? 1 + rng.nextInt(word.length - 1) : 0;
        final answer = word[hideIndex];
        final masked = [
          for (var i = 0; i < word.length; i++) i == hideIndex ? '_' : word[i],
        ].join(' ');
        final pool = <String>{answer};
        while (pool.length < 4) {
          pool.add(alphabet[rng.nextInt(alphabet.length)]);
        }
        final choices = pool.toList()..shuffle(rng);
        return SpellingQuestion(
          target: entry,
          choices: choices,
          maskedWord: masked,
          missingLetter: answer,
        );
      }).toList();
    }

    return selected.map((entry) {
      final choices = <String>[entry.word, ...entry.distractors]..shuffle(rng);
      return SpellingQuestion(target: entry, choices: choices);
    }).toList();
  }
}
