import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/local_storage_service.dart';
import '../profile_setup/profile_setup_screen.dart';

/// Halaman Profil Pengguna & Pengaturan Tema (Dark Mode Toggle).
class ProfileScreen extends StatelessWidget {
  final UserProfile profile;
  final LocalStorageService storage;
  final ValueChanged<UserProfile> onProfileUpdated;
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.storage,
    required this.onProfileUpdated,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  });

  String _bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          // Kartu Profil Utama
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                    child: Text(
                      profile.name.isNotEmpty
                          ? profile.name[0].toUpperCase()
                          : 'F',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${profile.fitnessLevel.label} • ${profile.goal.label}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit Profil',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProfileSetupScreen(
                            storage: storage,
                            initialProfile: profile,
                            onSaved: (updated) {
                              onProfileUpdated(updated);
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Data Tubuh
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BodyMetric(label: 'Usia', value: '${profile.age} thn'),
                  _BodyMetric(
                    label: 'Tinggi',
                    value: '${profile.heightCm.toStringAsFixed(0)} cm',
                  ),
                  _BodyMetric(
                    label: 'Berat',
                    value: '${profile.weightKg.toStringAsFixed(0)} kg',
                  ),
                  _BodyMetric(
                    label: 'BMI (${_bmiCategory(profile.bmi)})',
                    value: profile.bmi.toStringAsFixed(1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Pengaturan Tema
          Text(
            'Tampilan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text(
                'Dark Mode',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Ubah tema aplikasi antara terang dan gelap',
              ),
              secondary: Icon(
                isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: AppColors.primary,
              ),
              value: isDarkMode,
              onChanged: onToggleDarkMode,
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyMetric extends StatelessWidget {
  final String label;
  final String value;

  const _BodyMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
