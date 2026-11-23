class UserProgressModel {
  final String id;
  final String userId;
  final String levelId;
  final String skill;
  final bool completed;
  final int score;
  final String updatedAt;
  final String syncStatus;

  const UserProgressModel({
    required this.id,
    required this.userId,
    required this.levelId,
    required this.skill,
    this.completed = false,
    this.score = 0,
    required this.updatedAt,
    this.syncStatus = 'pending_push',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'level_id': levelId,
      'skill': skill,
      'completed': completed ? 1 : 0,
      'score': score,
      'updated_at': updatedAt,
      'sync_status': syncStatus,
    };
  }

  factory UserProgressModel.fromMap(Map<String, dynamic> map) {
    return UserProgressModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      levelId: map['level_id'] as String,
      skill: map['skill'] as String,
      completed: (map['completed'] == 1 || map['completed'] == true),
      score: (map['score'] as int?) ?? 0,
      updatedAt: map['updated_at'] as String,
      syncStatus: (map['sync_status'] as String?) ?? 'synced',
    );
  }
}
