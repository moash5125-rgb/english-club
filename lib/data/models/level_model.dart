class LevelModel {
  final String id;
  final String track;
  final int levelNumber;
  final String title;
  final double mapX;
  final double mapY;
  final bool isUnlockedByDefault;
  final int version;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;

  const LevelModel({
    required this.id,
    required this.track,
    required this.levelNumber,
    required this.title,
    this.mapX = 0.0,
    this.mapY = 0.0,
    this.isUnlockedByDefault = false,
    this.version = 1,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  LevelModel copyWith({
    String? id,
    String? track,
    int? levelNumber,
    String? title,
    double? mapX,
    double? mapY,
    bool? isUnlockedByDefault,
    int? version,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) {
    return LevelModel(
      id: id ?? this.id,
      track: track ?? this.track,
      levelNumber: levelNumber ?? this.levelNumber,
      title: title ?? this.title,
      mapX: mapX ?? this.mapX,
      mapY: mapY ?? this.mapY,
      isUnlockedByDefault: isUnlockedByDefault ?? this.isUnlockedByDefault,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'track': track,
      'level_number': levelNumber,
      'title': title,
      'map_x': mapX,
      'map_y': mapY,
      'is_unlocked_by_default': isUnlockedByDefault ? 1 : 0,
      'version': version,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
    };
  }

  factory LevelModel.fromMap(Map<String, dynamic> map) {
    return LevelModel(
      id: map['id'] as String,
      track: map['track'] as String,
      levelNumber: map['level_number'] as int,
      title: map['title'] as String,
      mapX: (map['map_x'] as num?)?.toDouble() ?? 0.0,
      mapY: (map['map_y'] as num?)?.toDouble() ?? 0.0,
      isUnlockedByDefault: (map['is_unlocked_by_default'] == 1 || map['is_unlocked_by_default'] == true),
      version: (map['version'] as int?) ?? 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      deletedAt: map['deleted_at'] as String?,
    );
  }
}
