import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/workout.dart';
import '../../models/workout_history.dart';
import '../../services/local_storage_service.dart';
import '../timer/workout_timer_screen.dart';

/// Workout Detail Screen showing exercises and Start Workout CTA (Part 4).
class WorkoutDetailScreen extends StatelessWidget {
  final Workout workout;
  final VoidCallback? onStartWorkout;

  const WorkoutDetailScreen({
    super.key,
    required this.workout,
    this.onStartWorkout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(workout.title)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                // Workout Header Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: AppColors.brandGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${workout.category} • ${workout.level.label}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        workout.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _DetailStat(
                            icon: Icons.schedule_rounded,
                            label: '${workout.durationMinutes} min',
                          ),
                          const SizedBox(width: 20),
                          _DetailStat(
                            icon: Icons.local_fire_department_rounded,
                            label: '${workout.caloriesBurned} kcal',
                          ),
                          const SizedBox(width: 20),
                          _DetailStat(
                            icon: Icons.fitness_center_rounded,
                            label: '${workout.exercises.length} exercises',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Exercises List
                Text(
                  'Exercises',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                ...List.generate(workout.exercises.length, (index) {
                  final exercise = workout.exercises[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        exercise.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${exercise.durationSeconds} sec',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Target: ${exercise.targetMuscle}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.secondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  exercise.description,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Start Workout Button
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Workout'),
                    onPressed: onStartWorkout ??
                        () async {
                          final storage = LocalStorageService();
                          final finished =
                              await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => WorkoutTimerScreen(
                                workout: workout,
                                onWorkoutFinished: (elapsedSeconds,
                                    completedExercises) async {
                                  final totalExercises =
                                      workout.exercises.length;
                                  final ratio = totalExercises > 0
                                      ? completedExercises / totalExercises
                                      : 1.0;
                                  final estimatedCalories =
                                      (workout.caloriesBurned * ratio)
                                          .round()
                                          .clamp(5, workout.caloriesBurned);

                                  final entry = WorkoutHistory(
                                    id: DateTime.now()
                                        .millisecondsSinceEpoch
                                        .toString(),
                                    workoutId: workout.id,
                                    workoutTitle: workout.title,
                                    category: workout.category,
                                    durationSeconds:
                                        elapsedSeconds > 0 ? elapsedSeconds : 1,
                                    caloriesBurned: estimatedCalories,
                                    completedAt: DateTime.now(),
                                    completedExercises: completedExercises,
                                    totalExercises: totalExercises,
                                  );
                                  await storage.addWorkoutHistory(entry);
                                },
                              ),
                            ),
                          );
                          if (finished == true && context.mounted) {
                            Navigator.of(context).pop(true);
                          }
                        },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
