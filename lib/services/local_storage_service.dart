import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/workout_history.dart';

/// Mengelola penyimpanan lokal persisten menggunakan SharedPreferences.
class LocalStorageService {
  static const String _keyOnboardingDone = 'onboarding_completed';
  static const String _keyUserProfile = 'user_profile';
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyWorkoutHistory = 'workout_history_list';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> isOnboardingCompleted() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyOnboardingDone) ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyOnboardingDone, value);
  }

  Future<bool> isDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyDarkMode, value);
  }

  Future<UserProfile?> getUserProfile() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await _prefs;
    await prefs.setString(_keyUserProfile, jsonEncode(profile.toJson()));
  }

  Future<void> clearUserProfile() async {
    final prefs = await _prefs;
    await prefs.remove(_keyUserProfile);
  }

  Future<List<WorkoutHistory>> getWorkoutHistory() async {
    final prefs = await _prefs;
    final rawList = prefs.getStringList(_keyWorkoutHistory) ?? [];
    final history = <WorkoutHistory>[];

    for (final item in rawList) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        history.add(WorkoutHistory.fromJson(map));
      } catch (_) {
        // Lewati entri yang korup agar aplikasi tetap stabil.
      }
    }

    history.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return history;
  }

  Future<void> addWorkoutHistory(WorkoutHistory entry) async {
    final prefs = await _prefs;
    final current = prefs.getStringList(_keyWorkoutHistory) ?? [];
    current.add(jsonEncode(entry.toJson()));
    await prefs.setStringList(_keyWorkoutHistory, current);
  }

  Future<void> deleteWorkoutHistory(String id) async {
    final prefs = await _prefs;
    final current = prefs.getStringList(_keyWorkoutHistory) ?? [];
    current.removeWhere((item) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        return map['id'] == id;
      } catch (_) {
        return false;
      }
    });
    await prefs.setStringList(_keyWorkoutHistory, current);
  }

  Future<void> clearWorkoutHistory() async {
    final prefs = await _prefs;
    await prefs.remove(_keyWorkoutHistory);
  }
}

