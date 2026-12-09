import 'package:material_ui/material_ui.dart';

enum ShirtCut {
  shortSleeve('Short Sleeve'),
  longSleeve('Long Sleeve'),
  vNeck('V-Neck'),
  cropTop('Crop Top');

  const ShirtCut(this.label);
  final String label;
}

enum ShirtPattern {
  solid('Solid'),
  stripes('Stripes'),
  polkaDots('Polka Dots'),
  hearts('Hearts'),
  stars('Stars'),
  tieDye('Tie-Dye'),
  ombre('Ombre');

  const ShirtPattern(this.label);
  final String label;
}

enum ShirtDecal {
  none('None'),
  star('Star'),
  heart('Heart'),
  butterfly('Butterfly'),
  crown('Crown');

  const ShirtDecal(this.label);
  final String label;
}

class ShirtDesign {
  const ShirtDesign({
    required this.id,
    required this.name,
    this.cut = ShirtCut.shortSleeve,
    this.baseColorValue = 0xFFFF6B6B,
    this.accentColorValue = 0xFFFFD166,
    this.pattern = ShirtPattern.solid,
    this.decal = ShirtDecal.heart,
  });

  final String id;
  final String name;
  final ShirtCut cut;
  final int baseColorValue;
  final int accentColorValue;
  final ShirtPattern pattern;
  final ShirtDecal decal;

  ShirtDesign copyWith({
    String? id,
    String? name,
    ShirtCut? cut,
    int? baseColorValue,
    int? accentColorValue,
    ShirtPattern? pattern,
    ShirtDecal? decal,
  }) {
    return ShirtDesign(
      id: id ?? this.id,
      name: name ?? this.name,
      cut: cut ?? this.cut,
      baseColorValue: baseColorValue ?? this.baseColorValue,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      pattern: pattern ?? this.pattern,
      decal: decal ?? this.decal,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'cut': cut.name,
        'baseColorValue': baseColorValue,
        'accentColorValue': accentColorValue,
        'pattern': pattern.name,
        'decal': decal.name,
      };

  factory ShirtDesign.fromJson(Map<String, dynamic> json) {
    return ShirtDesign(
      id: json['id'] is String ? json['id'] as String : 'starter_shirt',
      name: json['name'] is String ? json['name'] as String : 'Cozy Tee',
      cut: ShirtCut.values.firstWhere(
        (e) => e.name == json['cut'],
        orElse: () => ShirtCut.shortSleeve,
      ),
      baseColorValue: json['baseColorValue'] is int
          ? json['baseColorValue'] as int
          : 0xFFFF6B6B,
      accentColorValue: json['accentColorValue'] is int
          ? json['accentColorValue'] as int
          : 0xFFFFD166,
      pattern: ShirtPattern.values.firstWhere(
        (e) => e.name == json['pattern'],
        orElse: () => ShirtPattern.solid,
      ),
      decal: ShirtDecal.values.firstWhere(
        (e) => e.name == json['decal'],
        orElse: () => ShirtDecal.heart,
      ),
    );
  }
}

class HairDesign {
  const HairDesign({
    this.id = 'starter_hair',
    this.name = 'Long Waves',
    this.lengthFactor = 0.72,
    this.curliness = 0.25,
    this.primaryColorValue = 0xFF6B4226,
    this.highlightColorValue,
    this.hasSparkle = false,
    this.accessoryId = 'pink_bow',
  });

  final String id;
  final String name;
  final double lengthFactor; // 0.15 (pixie) .. 1.0 (long)
  final double curliness; // -0.2 (sleek straight) .. 1.0 (bouncy curls)
  final int primaryColorValue;
  final int? highlightColorValue;
  final bool hasSparkle;
  final String accessoryId; // 'none', 'pink_bow', 'star_clip', 'crown', 'butterfly_clip'

  HairDesign copyWith({
    String? id,
    String? name,
    double? lengthFactor,
    double? curliness,
    int? primaryColorValue,
    int? highlightColorValue,
    bool clearHighlight = false,
    bool? hasSparkle,
    String? accessoryId,
  }) {
    return HairDesign(
      id: id ?? this.id,
      name: name ?? this.name,
      lengthFactor: (lengthFactor ?? this.lengthFactor).clamp(0.15, 1.0),
      curliness: (curliness ?? this.curliness).clamp(-0.2, 1.0),
      primaryColorValue: primaryColorValue ?? this.primaryColorValue,
      highlightColorValue: clearHighlight
          ? null
          : (highlightColorValue ?? this.highlightColorValue),
      hasSparkle: hasSparkle ?? this.hasSparkle,
      accessoryId: accessoryId ?? this.accessoryId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'lengthFactor': lengthFactor,
        'curliness': curliness,
        'primaryColorValue': primaryColorValue,
        'highlightColorValue': highlightColorValue,
        'hasSparkle': hasSparkle,
        'accessoryId': accessoryId,
      };

  factory HairDesign.fromJson(Map<String, dynamic> json) {
    return HairDesign(
      id: json['id'] is String ? json['id'] as String : 'starter_hair',
      name: json['name'] is String ? json['name'] as String : 'Long Waves',
      lengthFactor: json['lengthFactor'] is num
          ? (json['lengthFactor'] as num).toDouble().clamp(0.15, 1.0)
          : 0.72,
      curliness: json['curliness'] is num
          ? (json['curliness'] as num).toDouble().clamp(-0.2, 1.0)
          : 0.25,
      primaryColorValue: json['primaryColorValue'] is int
          ? json['primaryColorValue'] as int
          : 0xFF6B4226,
      highlightColorValue: json['highlightColorValue'] is int
          ? json['highlightColorValue'] as int
          : null,
      hasSparkle: json['hasSparkle'] == true,
      accessoryId:
          json['accessoryId'] is String ? json['accessoryId'] as String : 'pink_bow',
    );
  }
}

enum BottomStyle { skirt, shorts, leggings }

enum EarringStyle { none, pearlStuds, heartStuds, starDrops }

enum NecklaceStyle { none, pearlStrand, heartPendant, rainbowChoker }

enum HeadwearStyle { none, pinkBow, flowerCrown, princessTiara, catEars }

class AvatarConfig {
  const AvatarConfig({
    this.skinToneId = 'peach',
    this.eyeColorId = 'warmBrown',
    this.hair = const HairDesign(),
    this.shirt = const ShirtDesign(id: 'starter_shirt', name: 'Cozy Tee'),
    this.bottomStyle = BottomStyle.skirt,
    this.bottomColorValue = 0xFF457B9D,
    this.earring = EarringStyle.pearlStuds,
    this.necklace = NecklaceStyle.heartPendant,
    this.headwear = HeadwearStyle.pinkBow,
    this.savedShirts = const [],
    this.savedHairs = const [],
  });

  final String skinToneId;
  final String eyeColorId;
  final HairDesign hair;
  final ShirtDesign shirt;
  final BottomStyle bottomStyle;
  final int bottomColorValue;
  final EarringStyle earring;
  final NecklaceStyle necklace;
  final HeadwearStyle headwear;
  final List<ShirtDesign> savedShirts;
  final List<HairDesign> savedHairs;

  static const Map<String, Color> skinTones = {
    'porcelain': Color(0xFFFFE5D9),
    'peach': Color(0xFFFCD5B5),
    'honey': Color(0xFFE8B48A),
    'caramel': Color(0xFFC68652),
    'chestnut': Color(0xFF8D5524),
    'espresso': Color(0xFF5C3820),
    'rosy': Color(0xFFF7C9B6),
    'olive': Color(0xFFD8B08C),
  };

  static const Map<String, Color> eyeColors = {
    'warmBrown': Color(0xFF5C3A21),
    'hazel': Color(0xFF8E6D3B),
    'skyBlue': Color(0xFF3B82F6),
    'emerald': Color(0xFF10B981),
    'violet': Color(0xFF8B5CF6),
    'amber': Color(0xFFD97706),
  };

  Color get skinColor => skinTones[skinToneId] ?? skinTones['peach']!;
  Color get eyeColor => eyeColors[eyeColorId] ?? eyeColors['warmBrown']!;

  AvatarConfig copyWith({
    String? skinToneId,
    String? eyeColorId,
    HairDesign? hair,
    ShirtDesign? shirt,
    BottomStyle? bottomStyle,
    int? bottomColorValue,
    EarringStyle? earring,
    NecklaceStyle? necklace,
    HeadwearStyle? headwear,
    List<ShirtDesign>? savedShirts,
    List<HairDesign>? savedHairs,
  }) {
    return AvatarConfig(
      skinToneId: skinToneId ?? this.skinToneId,
      eyeColorId: eyeColorId ?? this.eyeColorId,
      hair: hair ?? this.hair,
      shirt: shirt ?? this.shirt,
      bottomStyle: bottomStyle ?? this.bottomStyle,
      bottomColorValue: bottomColorValue ?? this.bottomColorValue,
      earring: earring ?? this.earring,
      necklace: necklace ?? this.necklace,
      headwear: headwear ?? this.headwear,
      savedShirts: savedShirts ?? this.savedShirts,
      savedHairs: savedHairs ?? this.savedHairs,
    );
  }

  Map<String, dynamic> toJson() => {
        'skinToneId': skinToneId,
        'eyeColorId': eyeColorId,
        'hair': hair.toJson(),
        'shirt': shirt.toJson(),
        'bottomStyle': bottomStyle.name,
        'bottomColorValue': bottomColorValue,
        'earring': earring.name,
        'necklace': necklace.name,
        'headwear': headwear.name,
        'savedShirts': [for (final s in savedShirts) s.toJson()],
        'savedHairs': [for (final h in savedHairs) h.toJson()],
      };

  factory AvatarConfig.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) return const AvatarConfig();
    final rawShirts = json['savedShirts'];
    final rawHairs = json['savedHairs'];

    return AvatarConfig(
      skinToneId: json['skinToneId'] is String &&
              skinTones.containsKey(json['skinToneId'])
          ? json['skinToneId'] as String
          : 'peach',
      eyeColorId: json['eyeColorId'] is String &&
              eyeColors.containsKey(json['eyeColorId'])
          ? json['eyeColorId'] as String
          : 'warmBrown',
      hair: json['hair'] is Map<String, dynamic>
          ? HairDesign.fromJson(json['hair'] as Map<String, dynamic>)
          : const HairDesign(),
      shirt: json['shirt'] is Map<String, dynamic>
          ? ShirtDesign.fromJson(json['shirt'] as Map<String, dynamic>)
          : const ShirtDesign(id: 'starter_shirt', name: 'Cozy Tee'),
      bottomStyle: BottomStyle.values.firstWhere(
        (e) => e.name == json['bottomStyle'],
        orElse: () => BottomStyle.skirt,
      ),
      bottomColorValue: json['bottomColorValue'] is int
          ? json['bottomColorValue'] as int
          : 0xFF457B9D,
      earring: EarringStyle.values.firstWhere(
        (e) => e.name == json['earring'],
        orElse: () => EarringStyle.pearlStuds,
      ),
      necklace: NecklaceStyle.values.firstWhere(
        (e) => e.name == json['necklace'],
        orElse: () => NecklaceStyle.heartPendant,
      ),
      headwear: HeadwearStyle.values.firstWhere(
        (e) => e.name == json['headwear'],
        orElse: () => HeadwearStyle.pinkBow,
      ),
      savedShirts: [
        if (rawShirts is List)
          for (final item in rawShirts)
            if (item is Map<String, dynamic>) ShirtDesign.fromJson(item),
      ],
      savedHairs: [
        if (rawHairs is List)
          for (final item in rawHairs)
            if (item is Map<String, dynamic>) HairDesign.fromJson(item),
      ],
    );
  }
}
