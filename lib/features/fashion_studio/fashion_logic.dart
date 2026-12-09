import '../avatar/avatar_models.dart';

class FashionChallenge {
  const FashionChallenge({
    required this.title,
    required this.requiredCut,
    required this.requiredPattern,
    this.requiredDecal,
  });

  final String title;
  final ShirtCut requiredCut;
  final ShirtPattern requiredPattern;
  final ShirtDecal? requiredDecal;
}

/// Pure Dart logic for Fashion Studio challenges and Wardrobe saving.
class FashionLogic {
  FashionLogic._();

  static const List<FashionChallenge> challenges = [
    FashionChallenge(
      title: 'Polka-Dot Crop Top',
      requiredCut: ShirtCut.cropTop,
      requiredPattern: ShirtPattern.polkaDots,
      requiredDecal: ShirtDecal.heart,
    ),
    FashionChallenge(
      title: 'Tie-Dye Long Sleeve',
      requiredCut: ShirtCut.longSleeve,
      requiredPattern: ShirtPattern.tieDye,
      requiredDecal: ShirtDecal.star,
    ),
    FashionChallenge(
      title: 'Striped V-Neck',
      requiredCut: ShirtCut.vNeck,
      requiredPattern: ShirtPattern.stripes,
      requiredDecal: ShirtDecal.butterfly,
    ),
    FashionChallenge(
      title: 'Ombre Crown Tee',
      requiredCut: ShirtCut.shortSleeve,
      requiredPattern: ShirtPattern.ombre,
      requiredDecal: ShirtDecal.crown,
    ),
  ];

  static bool matchesChallenge(ShirtDesign design, FashionChallenge challenge) {
    if (design.cut != challenge.requiredCut) return false;
    if (design.pattern != challenge.requiredPattern) return false;
    if (challenge.requiredDecal != null &&
        design.decal != challenge.requiredDecal) {
      return false;
    }
    return true;
  }

  static AvatarConfig saveAndWearShirt(AvatarConfig avatar, ShirtDesign design) {
    final saved = design.copyWith(
      id: 'shirt_${DateTime.now().millisecondsSinceEpoch}',
      name: '${design.pattern.label} ${design.cut.label}',
    );
    final nextSaved = [
      saved,
      ...avatar.savedShirts.where((s) => s.id != saved.id),
    ].take(24).toList();
    return avatar.copyWith(shirt: saved, savedShirts: nextSaved);
  }
}
