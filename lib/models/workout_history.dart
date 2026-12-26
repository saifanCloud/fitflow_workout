/// Catatan satu sesi latihan yang telah diselesaikan pengguna.
class WorkoutHistory {
  final String id;
  final String workoutId;
  final String workoutTitle;
  final String category;
  final int durationSeconds;
  final int caloriesBurned;
  final DateTime completedAt;
  final int completedExercises;
  final int totalExercises;

  const WorkoutHistory({
    required this.id,
    required this.workoutId,
    required this.workoutTitle,
    required this.category,
    required this.durationSeconds,
    required this.caloriesBurned,
    required this.completedAt,
    required this.completedExercises,
    required this.totalExercises,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workoutId': workoutId,
      'workoutTitle': workoutTitle,
      'category': category,
      'durationSeconds': durationSeconds,
      'caloriesBurned': caloriesBurned,
      'completedAt': completedAt.toIso8601String(),
      'completedExercises': completedExercises,
      'totalExercises': totalExercises,
    };
  }

  factory WorkoutHistory.fromJson(Map<String, dynamic> json) {
    return WorkoutHistory(
      id: json['id'] as String,
      workoutId: json['workoutId'] as String,
      workoutTitle: json['workoutTitle'] as String,
      category: json['category'] as String? ?? 'General',
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      caloriesBurned: (json['caloriesBurned'] as num).toInt(),
      completedAt: DateTime.parse(json['completedAt'] as String),
      completedExercises: (json['completedExercises'] as num?)?.toInt() ?? 0,
      totalExercises: (json['totalExercises'] as num?)?.toInt() ?? 0,
    );
  }
}

