import 'user_profile.dart';

/// Satu gerakan latihan di dalam program workout.
class Exercise {
  final String id;
  final String name;
  final int durationSeconds;
  final String targetMuscle;
  final String description;

  const Exercise({
    required this.id,
    required this.name,
    required this.durationSeconds,
    required this.targetMuscle,
    required this.description,
  });
}

/// Program workout lengkap beserta daftar gerakannya.
class Workout {
  final String id;
  final String title;
  final String category;
  final FitnessLevel level;
  final int durationMinutes;
  final int caloriesBurned;
  final String description;
  final List<Exercise> exercises;

  const Workout({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.description,
    required this.exercises,
  });

  int get totalDurationSeconds =>
      exercises.fold(0, (sum, item) => sum + item.durationSeconds);
}

