import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/workout.dart';
import '../../services/local_storage_service.dart';
import '../history/history_screen.dart';
import '../workout/workout_detail_screen.dart';
import '../workout/workout_list_screen.dart';
import 'home_screen.dart';

/// Kerangka Menu Utama dengan Bottom Navigation Bar (Part 3 & 4).
class MainNavScreen extends StatefulWidget {
  final UserProfile profile;
  final LocalStorageService storage;
  final ValueChanged<UserProfile> onProfileUpdated;
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const MainNavScreen({
    super.key,
    required this.profile,
    required this.storage,
    required this.onProfileUpdated,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;
  String _selectedCategory = 'Semua';
  int _refreshTick = 0;

  void _openCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _currentIndex = 1;
    });
  }

  Future<void> _openWorkoutDetail(Workout workout) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(workout: workout),
      ),
    );
    if (updated == true && mounted) {
      setState(() => _refreshTick++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        profile: widget.profile,
        storage: widget.storage,
        onSelectCategory: _openCategory,
        onOpenWorkout: _openWorkoutDetail,
        onOpenProfile: () => setState(() => _currentIndex = 3),
        refreshTick: _refreshTick,
      ),
      WorkoutListScreen(
        initialCategory: _selectedCategory,
        onOpenWorkout: _openWorkoutDetail,
      ),
      const _TabPlaceholder(
        icon: Icons.explore_rounded,
        title: 'Eksplorasi Gerakan (API)',
        subtitle: 'Akan dibangun di branch feature/api-explore.',
      ),
      HistoryScreen(
        storage: widget.storage,
        refreshTick: _refreshTick,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon:
                Icon(Icons.fitness_center_rounded, color: AppColors.primary),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: AppColors.primary),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded, color: AppColors.primary),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}

class _TabPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _TabPlaceholder({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 64, color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
