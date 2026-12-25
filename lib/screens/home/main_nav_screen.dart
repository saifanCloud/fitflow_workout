import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../models/workout.dart';
import '../../services/local_storage_service.dart';
import 'home_screen.dart';

/// Kerangka Menu Utama dengan Bottom Navigation Bar (Part 3).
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

  void _openCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _currentIndex = 1;
    });
  }

  void _openWorkoutPlaceholder(Workout workout) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Detail "${workout.title}" (${_selectedCategory}) akan hadir di branch feature/workout-list-detail!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        profile: widget.profile,
        storage: widget.storage,
        onSelectCategory: _openCategory,
        onOpenWorkout: _openWorkoutPlaceholder,
        onOpenProfile: () => setState(() => _currentIndex = 3),
      ),
      const _TabPlaceholder(
        icon: Icons.sports_gymnastics_rounded,
        title: 'Daftar & Detail Workout',
        subtitle: 'Akan dibangun di branch feature/workout-list-detail (Part 4).',
      ),
      const _TabPlaceholder(
        icon: Icons.explore_rounded,
        title: 'Eksplorasi Gerakan (API)',
        subtitle: 'Akan dibangun di branch feature/api-explore.',
      ),
      const _TabPlaceholder(
        icon: Icons.history_rounded,
        title: 'Riwayat & Profil',
        subtitle: 'Akan dibangun di branch feature/workout-history & progress.',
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
