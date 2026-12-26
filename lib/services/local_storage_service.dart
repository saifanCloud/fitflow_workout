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
  static const String _keyLoggedOut = 'is_logged_out';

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

  Future<bool> isLoggedOut() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyLoggedOut) ?? false;
  }

  Future<void> setLoggedOut(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyLoggedOut, value);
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
    final raw = prefs.get(_keyWorkoutHistory);
    final history = <WorkoutHistory>[];

    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            history.add(WorkoutHistory.fromJson(item));
          }
        }
      } catch (_) {}
    } else if (raw is List) {
      for (final item in raw) {
        try {
          final map = jsonDecode(item.toString()) as Map<String, dynamic>;
          history.add(WorkoutHistory.fromJson(map));
        } catch (_) {}
      }
    }

    history.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return history;
  }

  Future<void> _saveHistoryList(List<WorkoutHistory> history) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_keyWorkoutHistory, encoded);
  }

  Future<void> addWorkoutHistory(WorkoutHistory entry) async {
    final current = await getWorkoutHistory();
    current.insert(0, entry);
    await _saveHistoryList(current);
  }

  Future<void> deleteWorkoutHistory(String id) async {
    final current = await getWorkoutHistory();
    current.removeWhere((item) => item.id == id);
    await _saveHistoryList(current);
  }

  Future<void> clearWorkoutHistory() async {
    final prefs = await _prefs;
    await prefs.remove(_keyWorkoutHistory);
  }
}

