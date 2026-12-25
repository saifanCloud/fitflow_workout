import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'models/user_profile.dart';
import 'screens/home/main_nav_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/profile_setup/profile_setup_screen.dart';
import 'services/local_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FitFlowApp());
}

class FitFlowApp extends StatefulWidget {
  const FitFlowApp({super.key});

  @override
  State<FitFlowApp> createState() => _FitFlowAppState();
}

class _FitFlowAppState extends State<FitFlowApp> {
  final LocalStorageService _storage = LocalStorageService();
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final isDark = await _storage.isDarkMode();
    if (!mounted) return;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _toggleDarkMode(bool isDark) async {
    await _storage.setDarkMode(isDark);
    if (!mounted) return;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitflow Workout',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: _AppEntryGate(
        storage: _storage,
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleDarkMode: _toggleDarkMode,
      ),
    );
  }
}

/// Menentukan layar awal berdasarkan status onboarding dan data profil user.
class _AppEntryGate extends StatefulWidget {
  final LocalStorageService storage;
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const _AppEntryGate({
    required this.storage,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<_AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<_AppEntryGate> {
  bool _isLoading = true;
  bool _onboardingDone = false;
  UserProfile? _userProfile;

  @override
  void initState() {
    super.initState();
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    final done = await widget.storage.isOnboardingCompleted();
    final profile = await widget.storage.getUserProfile();
    if (!mounted) return;
    setState(() {
      _onboardingDone = done;
      _userProfile = profile;
      _isLoading = false;
    });
  }

  Future<void> _completeOnboarding() async {
    await widget.storage.setOnboardingCompleted(true);
    if (!mounted) return;
    setState(() {
      _onboardingDone = true;
    });
  }

  void _onProfileSaved(UserProfile profile) {
    setState(() {
      _userProfile = profile;
    });
  }

  Future<void> _logout() async {
    await widget.storage.clearUserProfile();
    if (!mounted) return;
    setState(() {
      _userProfile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_onboardingDone) {
      return OnboardingScreen(onCompleted: _completeOnboarding);
    }

    if (_userProfile == null) {
      return ProfileSetupScreen(
        storage: widget.storage,
        onSaved: _onProfileSaved,
      );
    }

    return MainNavScreen(
      profile: _userProfile!,
      storage: widget.storage,
      onProfileUpdated: _onProfileSaved,
      onLogout: _logout,
      isDarkMode: widget.isDarkMode,
      onToggleDarkMode: widget.onToggleDarkMode,
    );
  }
}
