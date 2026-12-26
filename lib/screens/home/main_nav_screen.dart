import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/workout.dart';
import '../../services/local_storage_service.dart';
import '../explore/explore_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../workout/workout_detail_screen.dart';
import '../workout/workout_list_screen.dart';
import 'home_screen.dart';

/// Main Bottom Navigation Shell with 5 tabs.
class MainNavScreen extends StatefulWidget {
  final UserProfile profile;
  final LocalStorageService storage;
  final ValueChanged<UserProfile> onProfileUpdated;
  final VoidCallback onLogout;
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const MainNavScreen({
    super.key,
    required this.profile,
    required this.storage,
    required this.onProfileUpdated,
    required this.onLogout,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;
  String _selectedCategory = 'All';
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
        onOpenProfile: () => setState(() => _currentIndex = 4),
        refreshTick: _refreshTick,
      ),
      WorkoutListScreen(
        initialCategory: _selectedCategory,
        onOpenWorkout: _openWorkoutDetail,
      ),
      const ExploreScreen(),
      HistoryScreen(
        storage: widget.storage,
        refreshTick: _refreshTick,
      ),
      ProfileScreen(
        profile: widget.profile,
        storage: widget.storage,
        onProfileUpdated: widget.onProfileUpdated,
        onLogout: widget.onLogout,
        isDarkMode: widget.isDarkMode,
        onToggleDarkMode: widget.onToggleDarkMode,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        indicatorColor: AppColors.primary.withValues(alpha: 0.16),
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
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
