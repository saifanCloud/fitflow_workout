import 'package:flutter/material.dart';
import '../../core/constants/workout_data.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/workout.dart';
import '../../widgets/workout_card.dart';

/// Halaman Daftar Workout dengan pencarian serta filter kategori & level (Part 4).
class WorkoutListScreen extends StatefulWidget {
  final String initialCategory;
  final ValueChanged<Workout> onOpenWorkout;

  const WorkoutListScreen({
    super.key,
    required this.initialCategory,
    required this.onOpenWorkout,
  });

  @override
  State<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends State<WorkoutListScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  FitnessLevel? _selectedLevel;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void didUpdateWidget(covariant WorkoutListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategory != widget.initialCategory) {
      _selectedCategory = widget.initialCategory;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Workout> get _filteredWorkouts {
    final query = _searchController.text.trim().toLowerCase();
    return WorkoutData.workouts.where((w) {
      final matchesCategory =
          _selectedCategory == 'Semua' || w.category == _selectedCategory;
      final matchesLevel = _selectedLevel == null || w.level == _selectedLevel;
      final matchesQuery = query.isEmpty ||
          w.title.toLowerCase().contains(query) ||
          w.category.toLowerCase().contains(query);
      return matchesCategory && matchesLevel && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final workouts = _filteredWorkouts;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Workout')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari program workout...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Filter Kategori
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: WorkoutData.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = WorkoutData.categories[index];
                final selected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              },
            ),
          ),

          // Filter Level
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Row(
              children: [
                const Text(
                  'Level:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('Semua'),
                          selected: _selectedLevel == null,
                          onSelected: (_) =>
                              setState(() => _selectedLevel = null),
                        ),
                        const SizedBox(width: 6),
                        ...FitnessLevel.values.map(
                          (level) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              label: Text(level.label),
                              selected: _selectedLevel == level,
                              onSelected: (_) =>
                                  setState(() => _selectedLevel = level),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Daftar Hasil
          Expanded(
            child: workouts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Tidak ada workout yang cocok',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Coba ubah kata kunci atau filter kategori.',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: workouts.length,
                    itemBuilder: (context, index) {
                      final workout = workouts[index];
                      return WorkoutCard(
                        workout: workout,
                        onTap: () => widget.onOpenWorkout(workout),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
