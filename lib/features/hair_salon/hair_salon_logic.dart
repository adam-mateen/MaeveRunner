import '../avatar/avatar_models.dart';

enum HairTool {
  grow('Grow'),
  cut('Scissors'),
  curl('Curl'),
  straighten('Straighten'),
  dye('Dye'),
  sparkle('Sparkle');

  const HairTool(this.label);
  final String label;
}

class HairChallenge {
  const HairChallenge({
    required this.title,
    this.minLength,
    this.maxLength,
    this.minCurl,
    this.maxCurl,
    this.requireSparkle = false,
  });

  final String title;
  final double? minLength;
  final double? maxLength;
  final double? minCurl;
  final double? maxCurl;
  final bool requireSparkle;
}

/// Pure Dart rules for Hair Salon tools, undo history, and Avatar saving.
class HairSalonLogic {
  HairSalonLogic._();

  static const List<HairChallenge> challenges = [
    HairChallenge(
      title: 'Bouncy Long Curls',
      minLength: 0.70,
      minCurl: 0.55,
    ),
    HairChallenge(
      title: 'Sleek Short Bob',
      maxLength: 0.40,
      maxCurl: 0.05,
    ),
    HairChallenge(
      title: 'Sparkly Fairy Waves',
      minLength: 0.60,
      requireSparkle: true,
    ),
  ];

  static HairDesign applyTool(
    HairDesign current,
    HairTool tool, {
    int? dyeColorValue,
  }) {
    switch (tool) {
      case HairTool.grow:
        return current.copyWith(lengthFactor: current.lengthFactor + 0.14);
      case HairTool.cut:
        return current.copyWith(lengthFactor: current.lengthFactor - 0.14);
      case HairTool.curl:
        return current.copyWith(curliness: current.curliness + 0.25);
      case HairTool.straighten:
        return current.copyWith(curliness: current.curliness - 0.25);
      case HairTool.dye:
        return current.copyWith(
          primaryColorValue: dyeColorValue ?? current.primaryColorValue,
        );
      case HairTool.sparkle:
        return current.copyWith(hasSparkle: !current.hasSparkle);
    }
  }

  static bool matchesChallenge(HairDesign design, HairChallenge challenge) {
    if (challenge.minLength != null &&
        design.lengthFactor < challenge.minLength!) {
      return false;
    }
    if (challenge.maxLength != null &&
        design.lengthFactor > challenge.maxLength!) {
      return false;
    }
    if (challenge.minCurl != null && design.curliness < challenge.minCurl!) {
      return false;
    }
    if (challenge.maxCurl != null && design.curliness > challenge.maxCurl!) {
      return false;
    }
    if (challenge.requireSparkle && !design.hasSparkle) {
      return false;
    }
    return true;
  }

  static AvatarConfig saveAndWearHair(AvatarConfig avatar, HairDesign design) {
    final saved = design.copyWith(
      id: 'hair_${DateTime.now().millisecondsSinceEpoch}',
      name: design.curliness >= 0.5
          ? 'Curly Style'
          : (design.lengthFactor < 0.4 ? 'Cute Bob' : 'Silky Style'),
    );
    final nextSaved = [
      saved,
      ...avatar.savedHairs.where((h) => h.id != saved.id),
    ].take(24).toList();
    return avatar.copyWith(hair: saved, savedHairs: nextSaved);
  }
}
