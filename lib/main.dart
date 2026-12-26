import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'models/user_profile.dart';
import 'screens/home/main_nav_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/profile_setup/profile_setup_screen.dart';
import 'screens/profile_setup/welcome_back_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorageService();
  final isDark = await storage.isDarkMode();
  runApp(FitFlowApp(initialDarkMode: isDark));
}

class FitFlowApp extends StatefulWidget {
  final bool initialDarkMode;

  const FitFlowApp({
    super.key,
    this.initialDarkMode = false,
  });

  @override
  State<FitFlowApp> createState() => _FitFlowAppState();
}

class _FitFlowAppState extends State<FitFlowApp> {
  final LocalStorageService _storage = LocalStorageService();
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialDarkMode ? ThemeMode.dark : ThemeMode.light;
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
  bool _isLoggedOut = false;
  UserProfile? _userProfile;

  @override
  void initState() {
    super.initState();
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    final results = await Future.wait([
      widget.storage.isOnboardingCompleted(),
      widget.storage.getUserProfile(),
      widget.storage.isLoggedOut(),
      Future<void>.delayed(const Duration(milliseconds: 1500)),
    ]);
    if (!mounted) return;
    setState(() {
      _onboardingDone = results[0] as bool;
      _userProfile = results[1] as UserProfile?;
      _isLoggedOut = results[2] as bool;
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

  Future<void> _onProfileSaved(UserProfile profile) async {
    await widget.storage.setLoggedOut(false);
    if (!mounted) return;
    setState(() {
      _userProfile = profile;
      _isLoggedOut = false;
    });
  }

  Future<void> _continueExistingAccount() async {
    await widget.storage.setLoggedOut(false);
    if (!mounted) return;
    setState(() {
      _isLoggedOut = false;
    });
  }

  Future<void> _createNewAccount() async {
    await widget.storage.clearUserProfile();
    await widget.storage.clearWorkoutHistory();
    await widget.storage.setLoggedOut(false);
    if (!mounted) return;
    setState(() {
      _userProfile = null;
      _isLoggedOut = false;
    });
  }

  Future<void> _logout() async {
    await widget.storage.setLoggedOut(true);
    if (!mounted) return;
    setState(() {
      _isLoggedOut = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SplashScreen();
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

    if (_isLoggedOut) {
      return WelcomeBackScreen(
        profile: _userProfile!,
        onContinue: _continueExistingAccount,
        onCreateNew: _createNewAccount,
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
