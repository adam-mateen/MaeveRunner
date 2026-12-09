import 'package:material_ui/material_ui.dart';

enum HouseScene { exterior, bedroom }

enum ChristmasLightStyle {
  multicolor('Multicolor'),
  warmWhite('Warm Gold'),
  pastelCandy('Pastel Candy'),
  iceBlue('Ice Blue');

  const ChristmasLightStyle(this.label);
  final String label;
}

enum BedFrameId {
  cloudFrame('Cloud Bed'),
  princessCanopy('Canopy Bed'),
  woodenSleigh('Cozy Wood');

  const BedFrameId(this.label);
  final String label;
}

enum BeddingThemeId {
  pastelStars('Pastel Stars', Color(0xFFA78BFA)),
  strawberryGingham('Berry Gingham', Color(0xFFFF7AA2)),
  mintMeadow('Mint Meadow', Color(0xFF4ECDC4)),
  sunnyButtercup('Sunny Gold', Color(0xFFFFD166));

  const BeddingThemeId(this.label, this.color);
  final String label;
  final Color color;
}

enum DecorCategory { yardFlower, wallPicture, pottedPlant, rug }

class PlacedDecorItem {
  const PlacedDecorItem({
    required this.instanceId,
    required this.catalogId,
    required this.category,
    required this.x,
    required this.y,
    this.growthStage = 0,
  });

  final String instanceId;
  final String catalogId;
  final DecorCategory category;
  final double x;
  final double y;
  final int growthStage; // 0..2 for plants/flowers

  PlacedDecorItem copyWith({
    double? x,
    double? y,
    int? growthStage,
  }) {
    return PlacedDecorItem(
      instanceId: instanceId,
      catalogId: catalogId,
      category: category,
      x: x ?? this.x,
      y: y ?? this.y,
      growthStage: (growthStage ?? this.growthStage).clamp(0, 2),
    );
  }

  Map<String, dynamic> toJson() => {
        'instanceId': instanceId,
        'catalogId': catalogId,
        'category': category.name,
        'x': x,
        'y': y,
        'growthStage': growthStage,
      };

  factory PlacedDecorItem.fromJson(Map<String, dynamic> json) {
    return PlacedDecorItem(
      instanceId: json['instanceId'] is String
          ? json['instanceId'] as String
          : 'item_0',
      catalogId:
          json['catalogId'] is String ? json['catalogId'] as String : 'tulip',
      category: DecorCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => DecorCategory.yardFlower,
      ),
      x: json['x'] is num ? (json['x'] as num).toDouble().clamp(0.08, 0.92) : 0.5,
      y: json['y'] is num ? (json['y'] as num).toDouble().clamp(0.15, 0.92) : 0.8,
      growthStage: json['growthStage'] is int
          ? (json['growthStage'] as int).clamp(0, 2)
          : 0,
    );
  }
}

class DreamHouseState {
  const DreamHouseState({
    this.activeScene = HouseScene.exterior,
    this.isNight = false,
    this.christmasLightsOn = true,
    this.lightStyle = ChristmasLightStyle.multicolor,
    this.sidingColorValue = 0xFFFFF3D6,
    this.wallColorValue = 0xFFFFF0F5,
    this.bedFrame = BedFrameId.cloudFrame,
    this.beddingTheme = BeddingThemeId.pastelStars,
    this.lampOn = true,
    this.twinEnabled = false,
    this.twinAvatar = const {
      'hairStyle': 'ponytail',
      'hairColorValue': 0xFF7B4B2A,
      'skinToneValue': 0xFFF3C6A5,
      'eyeColorValue': 0xFF3E6B48,
      'shirtStyle': 'longSleeve',
      'shirtColorValue': 0xFF8B7FF0,
    },
    this.exteriorItems = const [],
    this.bedroomItems = const [],
  });

  final HouseScene activeScene;
  final bool isNight;
  final bool christmasLightsOn;
  final ChristmasLightStyle lightStyle;
  final int sidingColorValue;
  final int wallColorValue;
  final BedFrameId bedFrame;
  final BeddingThemeId beddingTheme;
  final bool lampOn;
  final bool twinEnabled;
  final Map<String, dynamic> twinAvatar;
  final List<PlacedDecorItem> exteriorItems;
  final List<PlacedDecorItem> bedroomItems;

  static DreamHouseState starter() {
    return const DreamHouseState(
      activeScene: HouseScene.exterior,
      isNight: false,
      christmasLightsOn: true,
      exteriorItems: [
        PlacedDecorItem(
          instanceId: 'ext_1',
          catalogId: 'tulip',
          category: DecorCategory.yardFlower,
          x: 0.16,
          y: 0.84,
          growthStage: 1,
        ),
        PlacedDecorItem(
          instanceId: 'ext_2',
          catalogId: 'sunflower',
          category: DecorCategory.yardFlower,
          x: 0.84,
          y: 0.84,
          growthStage: 2,
        ),
      ],
      bedroomItems: [
        PlacedDecorItem(
          instanceId: 'bed_pic_1',
          catalogId: 'pic_unicorn',
          category: DecorCategory.wallPicture,
          x: 0.24,
          y: 0.30,
        ),
        PlacedDecorItem(
          instanceId: 'bed_plant_1',
          catalogId: 'plant_monstera',
          category: DecorCategory.pottedPlant,
          x: 0.14,
          y: 0.72,
          growthStage: 1,
        ),
        PlacedDecorItem(
          instanceId: 'bed_rug_1',
          catalogId: 'rug_cloud',
          category: DecorCategory.rug,
          x: 0.52,
          y: 0.84,
        ),
      ],
    );
  }

  DreamHouseState copyWith({
    HouseScene? activeScene,
    bool? isNight,
    bool? christmasLightsOn,
    ChristmasLightStyle? lightStyle,
    int? sidingColorValue,
    int? wallColorValue,
    BedFrameId? bedFrame,
    BeddingThemeId? beddingTheme,
    bool? lampOn,
    bool? twinEnabled,
    Map<String, dynamic>? twinAvatar,
    List<PlacedDecorItem>? exteriorItems,
    List<PlacedDecorItem>? bedroomItems,
  }) {
    return DreamHouseState(
      activeScene: activeScene ?? this.activeScene,
      isNight: isNight ?? this.isNight,
      christmasLightsOn: christmasLightsOn ?? this.christmasLightsOn,
      lightStyle: lightStyle ?? this.lightStyle,
      sidingColorValue: sidingColorValue ?? this.sidingColorValue,
      wallColorValue: wallColorValue ?? this.wallColorValue,
      bedFrame: bedFrame ?? this.bedFrame,
      beddingTheme: beddingTheme ?? this.beddingTheme,
      lampOn: lampOn ?? this.lampOn,
      twinEnabled: twinEnabled ?? this.twinEnabled,
      twinAvatar: twinAvatar ?? this.twinAvatar,
      exteriorItems: exteriorItems ?? this.exteriorItems,
      bedroomItems: bedroomItems ?? this.bedroomItems,
    );
  }

  Map<String, dynamic> toJson() => {
        'activeScene': activeScene.name,
        'isNight': isNight,
        'christmasLightsOn': christmasLightsOn,
        'lightStyle': lightStyle.name,
        'sidingColorValue': sidingColorValue,
        'wallColorValue': wallColorValue,
        'bedFrame': bedFrame.name,
        'beddingTheme': beddingTheme.name,
        'lampOn': lampOn,
        'twinEnabled': twinEnabled,
        'twinAvatar': twinAvatar,
        'exteriorItems': [for (final i in exteriorItems) i.toJson()],
        'bedroomItems': [for (final i in bedroomItems) i.toJson()],
      };

  factory DreamHouseState.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) return starter();
    final extRaw = json['exteriorItems'];
    final bedRaw = json['bedroomItems'];

    return DreamHouseState(
      activeScene: HouseScene.values.firstWhere(
        (e) => e.name == json['activeScene'],
        orElse: () => HouseScene.exterior,
      ),
      isNight: json['isNight'] == true,
      christmasLightsOn: json['christmasLightsOn'] != false,
      lightStyle: ChristmasLightStyle.values.firstWhere(
        (e) => e.name == json['lightStyle'],
        orElse: () => ChristmasLightStyle.multicolor,
      ),
      sidingColorValue: json['sidingColorValue'] is int
          ? json['sidingColorValue'] as int
          : 0xFFFFF3D6,
      wallColorValue: json['wallColorValue'] is int
          ? json['wallColorValue'] as int
          : 0xFFFFF0F5,
      bedFrame: BedFrameId.values.firstWhere(
        (e) => e.name == json['bedFrame'],
        orElse: () => BedFrameId.cloudFrame,
      ),
      beddingTheme: BeddingThemeId.values.firstWhere(
        (e) => e.name == json['beddingTheme'],
        orElse: () => BeddingThemeId.pastelStars,
      ),
      lampOn: json['lampOn'] != false,
      twinEnabled: json['twinEnabled'] == true,
      twinAvatar: json['twinAvatar'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['twinAvatar'] as Map)
          : const {
              'hairStyle': 'ponytail',
              'hairColorValue': 0xFF7B4B2A,
              'skinToneValue': 0xFFF3C6A5,
              'eyeColorValue': 0xFF3E6B48,
              'shirtStyle': 'longSleeve',
              'shirtColorValue': 0xFF8B7FF0,
            },
      exteriorItems: [
        if (extRaw is List)
          for (final i in extRaw)
            if (i is Map<String, dynamic>) PlacedDecorItem.fromJson(i),
      ],
      bedroomItems: [
        if (bedRaw is List)
          for (final i in bedRaw)
            if (i is Map<String, dynamic>) PlacedDecorItem.fromJson(i),
      ],
    );
  }
}

/// Pure Dart rules for Dream House walk bounds, decor clamping, and plant watering.
class DreamHouseLogic {
  DreamHouseLogic._();

  static Offset clampWalkTarget(HouseScene scene, Offset norm) {
    if (scene == HouseScene.exterior) {
      return Offset(norm.dx.clamp(0.10, 0.90), norm.dy.clamp(0.72, 0.92));
    }
    return Offset(norm.dx.clamp(0.12, 0.88), norm.dy.clamp(0.66, 0.92));
  }

  static Offset clampDecorPosition(DecorCategory category, Offset norm) {
    switch (category) {
      case DecorCategory.yardFlower:
        return Offset(norm.dx.clamp(0.10, 0.90), norm.dy.clamp(0.76, 0.90));
      case DecorCategory.wallPicture:
        return Offset(norm.dx.clamp(0.16, 0.84), norm.dy.clamp(0.22, 0.44));
      case DecorCategory.pottedPlant:
        return Offset(norm.dx.clamp(0.10, 0.90), norm.dy.clamp(0.68, 0.88));
      case DecorCategory.rug:
        return Offset(norm.dx.clamp(0.25, 0.75), norm.dy.clamp(0.78, 0.88));
    }
  }

  static PlacedDecorItem waterPlant(PlacedDecorItem item) {
    return item.copyWith(growthStage: (item.growthStage + 1) % 3);
  }
}
