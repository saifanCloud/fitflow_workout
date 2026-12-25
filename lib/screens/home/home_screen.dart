import 'package:flutter/material.dart';
import '../../core/constants/workout_data.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/workout.dart';
import '../../models/workout_history.dart';
import '../../services/local_storage_service.dart';
import '../../widgets/weekly_progress_chart.dart';

/// Home Dashboard Screen (Part 3).
class HomeScreen extends StatefulWidget {
  final UserProfile profile;
  final LocalStorageService storage;
  final void Function(String category) onSelectCategory;
  final void Function(Workout workout) onOpenWorkout;
  final VoidCallback onOpenProfile;
  final int refreshTick;

  const HomeScreen({
    super.key,
    required this.profile,
    required this.storage,
    required this.onSelectCategory,
    required this.onOpenWorkout,
    required this.onOpenProfile,
    this.refreshTick = 0,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<WorkoutHistory> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) {
      _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    final items = await widget.storage.getWorkoutHistory();
    if (!mounted) return;
    setState(() => _history = items);
  }

  @override
  Widget build(BuildContext context) {
    final recommended = WorkoutData.workouts
        .where((w) => w.level == widget.profile.fitnessLevel)
        .toList();
    final displayWorkouts =
        recommended.isNotEmpty ? recommended : WorkoutData.workouts;

    final totalMinutes =
        _history.fold<int>(0, (sum, item) => sum + item.durationSeconds) ~/ 60;
    final totalCalories =
        _history.fold<int>(0, (sum, item) => sum + item.caloriesBurned);
    final streak = calculateDailyStreak(_history);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadHistory,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              // Greeting & Profile Avatar
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${widget.profile.name}!',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.profile.goal.label} • ${widget.profile.fitnessLevel.label}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: widget.onOpenProfile,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Activity Summary Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: AppColors.brandGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Activity Summary',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: Colors.amberAccent,
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$streak Day Streak',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StatItem(
                          value: '${_history.length}',
                          label: 'Workouts',
                        ),
                        _StatItem(
                          value: '$totalMinutes min',
                          label: 'Total Time',
                        ),
                        _StatItem(
                          value: '$totalCalories kcal',
                          label: 'Calories Burned',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Weekly Progress Chart
              WeeklyProgressChart(history: _history),
              const SizedBox(height: 24),

              // Categories
              Text(
                'Categories',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: WorkoutData.categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = WorkoutData.categories[index];
                    return ActionChip(
                      label: Text(category),
                      onPressed: () => widget.onSelectCategory(category),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Recommended Workouts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recommended For You',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  TextButton(
                    onPressed: () => widget.onSelectCategory('All'),
                    child: const Text('See All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...displayWorkouts.map(
                (workout) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.fitness_center_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(
                      workout.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${workout.category} • ${workout.durationMinutes} min • ${workout.caloriesBurned} kcal',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => widget.onOpenWorkout(workout),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
