import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_theme.dart';
import '../models/workout_history.dart';

/// Menghitung jumlah hari beruntun (daily streak) pengguna menyelesaikan latihan.
int calculateDailyStreak(List<WorkoutHistory> history) {
  if (history.isEmpty) return 0;

  final uniqueDays = history
      .map((h) => DateTime(
            h.completedAt.year,
            h.completedAt.month,
            h.completedAt.day,
          ))
      .toSet();

  final now = DateTime.now();
  var cursor = DateTime(now.year, now.month, now.day);

  // Jika hari ini belum latihan, cek mulai dari kemarin agar streak tidak langsung 0.
  if (!uniqueDays.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!uniqueDays.contains(cursor)) return 0;
  }

  var streak = 0;
  while (uniqueDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

/// Grafik batang sederhana untuk menampilkan durasi latihan 7 hari terakhir.
class WeeklyProgressChart extends StatelessWidget {
  final List<WorkoutHistory> history;

  const WeeklyProgressChart({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final minutesPerDay = days.map((day) {
      final totalSeconds = history
          .where((h) =>
              h.completedAt.year == day.year &&
              h.completedAt.month == day.month &&
              h.completedAt.day == day.day)
          .fold<int>(0, (sum, h) => sum + h.durationSeconds);
      return (totalSeconds / 60).ceil();
    }).toList();

    final maxMinutes =
        minutesPerDay.reduce((a, b) => a > b ? a : b).clamp(10, 999);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progres 7 Hari Terakhir',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Text(
                  'Menit / hari',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (index) {
                  final minutes = minutesPerDay[index];
                  final ratio = minutes / maxMinutes;
                  final barHeight = minutes == 0 ? 6.0 : (72 * ratio).clamp(10.0, 72.0);
                  final dayLabel = DateFormat('E').format(days[index]);

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        minutes > 0 ? '$minutes' : '',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 22,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: minutes > 0
                              ? AppColors.primary
                              : AppColors.textMuted.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dayLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
