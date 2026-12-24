class ChecklistEntry {
  const ChecklistEntry({
    required this.id,
    required this.category,
    required this.text,
    this.done = false,
    this.isCustom = false,
  });

  final String id;
  final String category;
  final String text;
  final bool done;
  final bool isCustom;

  ChecklistEntry copyWith({bool? done}) => ChecklistEntry(
        id: id,
        category: category,
        text: text,
        done: done ?? this.done,
        isCustom: isCustom,
      );

  Map<String, Object?> toMap(String userId) => {
        'id': id,
        'user_id': userId,
        'category': category,
        'label': text,
        'is_custom': isCustom ? 1 : 0,
        'checked': done ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      };

  factory ChecklistEntry.fromMap(Map<String, Object?> map) => ChecklistEntry(
        id: map['id'] as String,
        category: map['category'] as String,
        text: map['label'] as String,
        isCustom: (map['is_custom'] as int?) == 1,
        done: (map['checked'] as int?) == 1,
      );
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.userId,
    required this.score,
    required this.total,
    required this.category,
    required this.takenAtIso,
  });

  final String id;
  final String userId;
  final int score;
  final int total;
  final String category;
  final String takenAtIso;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'score': score,
        'total': total,
        'category': category,
        'taken_at': takenAtIso,
      };

  factory QuizAttempt.fromMap(Map<String, Object?> map) => QuizAttempt(
        id: map['id'] as String,
        userId: map['user_id'] as String,
        score: map['score'] as int,
        total: map['total'] as int,
        category: map['category'] as String,
        takenAtIso: map['taken_at'] as String,
      );
}
