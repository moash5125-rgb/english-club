class ExerciseModel {
  final String id;
  final String levelId;
  final String skill; // listening, speaking, reading, writing
  final String type;
  final String promptText;
  final String? audioText;
  final String? optionsJson;
  final String correctAnswer;
  final int orderIndex;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;

  const ExerciseModel({
    required this.id,
    required this.levelId,
    required this.skill,
    required this.type,
    required this.promptText,
    this.audioText,
    this.optionsJson,
    required this.correctAnswer,
    this.orderIndex = 0,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'level_id': levelId,
      'skill': skill,
      'type': type,
      'prompt_text': promptText,
      'audio_text': audioText,
      'options_json': optionsJson,
      'correct_answer': correctAnswer,
      'order_index': orderIndex,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
    };
  }

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] as String,
      levelId: map['level_id'] as String,
      skill: map['skill'] as String,
      type: map['type'] as String,
      promptText: map['prompt_text'] as String,
      audioText: map['audio_text'] as String?,
      optionsJson: map['options_json'] as String?,
      correctAnswer: map['correct_answer'] as String,
      orderIndex: (map['order_index'] as int?) ?? 0,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      deletedAt: map['deleted_at'] as String?,
    );
  }
}
