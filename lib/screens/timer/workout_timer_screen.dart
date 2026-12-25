import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/workout.dart';

/// Halaman Timer Latihan (Wajib Kembangkan Sendiri #1: Mulai, Jeda, Reset).
class WorkoutTimerScreen extends StatefulWidget {
  final Workout workout;
  final void Function(int elapsedSeconds, int completedExercises)?
      onWorkoutFinished;

  const WorkoutTimerScreen({
    super.key,
    required this.workout,
    this.onWorkoutFinished,
  });

  @override
  State<WorkoutTimerScreen> createState() => _WorkoutTimerScreenState();
}

class _WorkoutTimerScreenState extends State<WorkoutTimerScreen> {
  Timer? _timer;
  int _currentIndex = 0;
  late int _remainingSeconds;
  int _totalElapsedSeconds = 0;
  bool _isRunning = false;
  bool _isWorkoutDone = false;

  Exercise get _currentExercise => widget.workout.exercises[_currentIndex];

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _currentExercise.durationSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Memulai atau melanjutkan hitungan mundur setiap 1 detik.
  void _startTimer() {
    if (_isRunning || _isWorkoutDone) return;
    setState(() => _isRunning = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _totalElapsedSeconds++;
        if (_remainingSeconds > 1) {
          _remainingSeconds--;
        } else {
          // Waktu gerakan saat ini habis: pindah ke gerakan berikutnya atau selesai.
          _remainingSeconds = 0;
          if (_currentIndex < widget.workout.exercises.length - 1) {
            _currentIndex++;
            _remainingSeconds = _currentExercise.durationSeconds;
          } else {
            _finishWorkout();
          }
        }
      });
    });
  }

  /// Menjeda timer tanpa mereset sisa waktu.
  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  /// Mengembalikan timer gerakan saat ini ke durasi awal.
  void _resetCurrentExercise() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isWorkoutDone = false;
      _remainingSeconds = _currentExercise.durationSeconds;
    });
  }

  void _nextExercise() {
    if (_currentIndex >= widget.workout.exercises.length - 1) {
      _finishWorkout();
      return;
    }
    setState(() {
      _currentIndex++;
      _remainingSeconds = _currentExercise.durationSeconds;
    });
  }

  void _previousExercise() {
    if (_currentIndex <= 0) return;
    setState(() {
      _currentIndex--;
      _remainingSeconds = _currentExercise.durationSeconds;
    });
  }

  void _finishWorkout() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isWorkoutDone = true;
    });

    final completedCount = _currentIndex + 1;
    widget.onWorkoutFinished?.call(_totalElapsedSeconds, completedCount);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Latihan Selesai!'),
        content: Text(
          'Hebat! Kamu menyelesaikan ${widget.workout.title} selama ${_formatTime(_totalElapsedSeconds)}.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop(true);
            },
            child: const Text('Kembali'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final totalDuration = _currentExercise.durationSeconds;
    final progress =
        totalDuration > 0 ? _remainingSeconds / totalDuration : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workout.title),
        actions: [
          TextButton(
            onPressed: _finishWorkout,
            child: const Text(
              'Selesai',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Column(
            children: [
              // Indikator progres gerakan
              Text(
                'Gerakan ${_currentIndex + 1} dari ${widget.workout.exercises.length}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (_currentIndex + 1) / widget.workout.exercises.length,
                minHeight: 8,
                borderRadius: BorderRadius.circular(99),
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              ),

              const Spacer(),

              // Circular Timer
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _isRunning ? AppColors.primary : AppColors.accent,
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatTime(_remainingSeconds),
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isRunning ? 'Sedang Berjalan' : 'Dijeda',
                            style: TextStyle(
                              color: _isRunning
                                  ? AppColors.primary
                                  : AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Nama & instruksi gerakan saat ini
              Text(
                _currentExercise.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _currentExercise.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  height: 1.45,
                ),
              ),

              const Spacer(),

              // Total waktu berjalan
              Text(
                'Total waktu sesi: ${_formatTime(_totalElapsedSeconds)}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              // Kontrol Utama: Mulai / Jeda & Reset
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _resetCurrentExercise,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reset'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isRunning ? _pauseTimer : _startTimer,
                      icon: Icon(
                        _isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(_isRunning ? 'Jeda' : 'Mulai'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isRunning ? AppColors.accent : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Navigasi antar gerakan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _currentIndex > 0 ? _previousExercise : null,
                    icon: const Icon(Icons.skip_previous_rounded),
                    label: const Text('Sebelumnya'),
                  ),
                  TextButton.icon(
                    onPressed: _nextExercise,
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(
                      _currentIndex < widget.workout.exercises.length - 1
                          ? 'Berikutnya'
                          : 'Akhiri Sesi',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
