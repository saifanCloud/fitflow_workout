import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'models/user_profile.dart';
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: _AppEntryGate(storage: _storage),
    );
  }
}

/// Menentukan layar awal berdasarkan status onboarding dan data profil user.
class _AppEntryGate extends StatefulWidget {
  final LocalStorageService storage;

  const _AppEntryGate({required this.storage});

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

    // Placeholder sementara sebelum Branch 4 (feature/home-navigation) dibuat.
    return Scaffold(
      appBar: AppBar(title: const Text('FitFlow')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.person_pin_rounded,
                color: AppColors.primary,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Halo, ${_userProfile!.name}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Level: ${_userProfile!.fitnessLevel.label} • Target: ${_userProfile!.goal.label}\nBMI: ${_userProfile!.bmi.toStringAsFixed(1)}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Lanjut ke branch feature/home-navigation untuk Menu & Home.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
