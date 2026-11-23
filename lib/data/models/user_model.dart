class UserModel {
  final String id;
  final String fullName;
  final String username;
  final String role;
  final String avatarPath;
  final String pinHash;
  final String pinSalt;
  final int stars;
  final int trophies;
  final int streak;
  final int currentKidsLevel;
  final int currentYouthLevel;
  final String createdAt;
  final String updatedAt;
  final String syncStatus;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.role = 'student',
    this.avatarPath = 'assets/avatars/avatar_lion.png',
    required this.pinHash,
    required this.pinSalt,
    this.stars = 0,
    this.trophies = 0,
    this.streak = 1,
    this.currentKidsLevel = 1,
    this.currentYouthLevel = 1,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 'pending_push',
  });

  bool get isAdmin => role == 'admin';

  UserModel copyWith({
    String? id,
    String? fullName,
    String? username,
    String? role,
    String? avatarPath,
    String? pinHash,
    String? pinSalt,
    int? stars,
    int? trophies,
    int? streak,
    int? currentKidsLevel,
    int? currentYouthLevel,
    String? createdAt,
    String? updatedAt,
    String? syncStatus,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      role: role ?? this.role,
      avatarPath: avatarPath ?? this.avatarPath,
      pinHash: pinHash ?? this.pinHash,
      pinSalt: pinSalt ?? this.pinSalt,
      stars: stars ?? this.stars,
      trophies: trophies ?? this.trophies,
      streak: streak ?? this.streak,
      currentKidsLevel: currentKidsLevel ?? this.currentKidsLevel,
      currentYouthLevel: currentYouthLevel ?? this.currentYouthLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'username': username,
      'role': role,
      'avatar_path': avatarPath,
      'pin_hash': pinHash,
      'pin_salt': pinSalt,
      'stars': stars,
      'trophies': trophies,
      'streak': streak,
      'current_kids_level': currentKidsLevel,
      'current_youth_level': currentYouthLevel,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      fullName: map['full_name'] as String,
      username: map['username'] as String,
      role: (map['role'] as String?) ?? 'student',
      avatarPath: (map['avatar_path'] as String?) ?? 'assets/avatars/avatar_lion.png',
      pinHash: (map['pin_hash'] as String?) ?? '',
      pinSalt: (map['pin_salt'] as String?) ?? '',
      stars: (map['stars'] as int?) ?? 0,
      trophies: (map['trophies'] as int?) ?? 0,
      streak: (map['streak'] as int?) ?? 1,
      currentKidsLevel: (map['current_kids_level'] as int?) ?? 1,
      currentYouthLevel: (map['current_youth_level'] as int?) ?? 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      syncStatus: (map['sync_status'] as String?) ?? 'synced',
    );
  }
}
