import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/workout.dart';

/// Interactive Workout Timer Screen (Start, Pause, Reset).
class WorkoutTimerScreen extends StatefulWidget {
  final Workout workout;
  final Future<void> Function(int elapsedSeconds, int completedExercises)?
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

  /// Starts or resumes the 1-second countdown timer.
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
          // Move to next exercise or finish when countdown reaches zero.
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

  /// Pauses the timer without resetting remaining seconds.
  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  /// Resets the current exercise countdown back to its initial duration.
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

  Future<void> _finishWorkout() async {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isWorkoutDone = true;
    });

    final completedCount = _currentIndex + 1;
    await widget.onWorkoutFinished?.call(_totalElapsedSeconds, completedCount);
    if (!mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Workout Complete!'),
        content: Text(
          'Great job! You completed ${widget.workout.title} in ${_formatTime(_totalElapsedSeconds)}.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop(true);
            },
            child: const Text('Done'),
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
              'Finish',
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
              // Exercise Progress
              Text(
                'Exercise ${_currentIndex + 1} of ${widget.workout.exercises.length}',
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
                            _isRunning ? 'Active' : 'Paused',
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

              // Current Exercise Details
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

              // Total Elapsed Time
              Text(
                'Total session time: ${_formatTime(_totalElapsedSeconds)}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              // Primary Controls: Start / Pause & Reset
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
                      label: Text(_isRunning ? 'Pause' : 'Start'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isRunning ? AppColors.accent : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Previous / Next Exercise
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _currentIndex > 0 ? _previousExercise : null,
                    icon: const Icon(Icons.skip_previous_rounded),
                    label: const Text('Previous'),
                  ),
                  TextButton.icon(
                    onPressed: _nextExercise,
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(
                      _currentIndex < widget.workout.exercises.length - 1
                          ? 'Next'
                          : 'End Session',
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
