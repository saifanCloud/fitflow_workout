import '../../models/user_profile.dart';
import '../../models/workout.dart';

/// Built-in workout programs for Fitflow Workout.
class WorkoutData {
  WorkoutData._();

  static const List<String> categories = [
    'All',
    'Full Body',
    'Cardio',
    'Core',
    'Upper Body',
    'Flexibility',
  ];

  static const List<Workout> workouts = [
    Workout(
      id: 'w1',
      title: 'Morning Energy Flow',
      category: 'Full Body',
      level: FitnessLevel.beginner,
      durationMinutes: 10,
      caloriesBurned: 95,
      description:
          'A full-body warm-up designed to boost your morning energy and improve blood circulation.',
      exercises: [
        Exercise(
          id: 'e1',
          name: 'Jumping Jacks',
          durationSeconds: 30,
          targetMuscle: 'Full Body',
          description: 'Jump while spreading your legs and raising both arms overhead.',
        ),
        Exercise(
          id: 'e2',
          name: 'Bodyweight Squats',
          durationSeconds: 40,
          targetMuscle: 'Legs & Glutes',
          description: 'Lower your hips back as if sitting in a chair while keeping your chest up.',
        ),
        Exercise(
          id: 'e3',
          name: 'Incline Push-Ups',
          durationSeconds: 30,
          targetMuscle: 'Chest & Arms',
          description: 'Perform a controlled push-up with hands elevated or knees resting on the mat.',
        ),
        Exercise(
          id: 'e4',
          name: 'Plank Hold',
          durationSeconds: 30,
          targetMuscle: 'Core',
          description: 'Hold a straight body line supported by your forearms and toes.',
        ),
      ],
    ),
    Workout(
      id: 'w2',
      title: 'Fat Burn HIIT Express',
      category: 'Cardio',
      level: FitnessLevel.intermediate,
      durationMinutes: 15,
      caloriesBurned: 180,
      description:
          'Moderate-to-high intensity cardio circuit to burn calories efficiently in minimal time.',
      exercises: [
        Exercise(
          id: 'e5',
          name: 'High Knees',
          durationSeconds: 40,
          targetMuscle: 'Cardio & Legs',
          description: 'Jog in place while driving your knees up toward hip height.',
        ),
        Exercise(
          id: 'e6',
          name: 'Mountain Climbers',
          durationSeconds: 40,
          targetMuscle: 'Core & Cardio',
          description: 'From a plank position, alternate driving your knees rapidly toward your chest.',
        ),
        Exercise(
          id: 'e7',
          name: 'Burpees',
          durationSeconds: 35,
          targetMuscle: 'Full Body',
          description: 'Drop into a plank, jump back to your feet, and leap straight up.',
        ),
        Exercise(
          id: 'e8',
          name: 'Jump Squats',
          durationSeconds: 35,
          targetMuscle: 'Legs & Glutes',
          description: 'Lower into a squat and explode upward into a controlled jump.',
        ),
      ],
    ),
    Workout(
      id: 'w3',
      title: 'Core & Abs Sculptor',
      category: 'Core',
      level: FitnessLevel.beginner,
      durationMinutes: 12,
      caloriesBurned: 110,
      description:
          'Focused routine to strengthen your abdominals, lower back, and core stability.',
      exercises: [
        Exercise(
          id: 'e9',
          name: 'Crunches',
          durationSeconds: 40,
          targetMuscle: 'Upper Abs',
          description: 'Lift your shoulders gently off the mat by contracting your upper abs.',
        ),
        Exercise(
          id: 'e10',
          name: 'Leg Raises',
          durationSeconds: 35,
          targetMuscle: 'Lower Abs',
          description: 'Lie flat on your back, raise both straight legs up, then lower slowly.',
        ),
        Exercise(
          id: 'e11',
          name: 'Russian Twists',
          durationSeconds: 40,
          targetMuscle: 'Obliques',
          description: 'Sit slightly leaned back and rotate your torso from side to side.',
        ),
        Exercise(
          id: 'e12',
          name: 'Forearm Plank',
          durationSeconds: 45,
          targetMuscle: 'Deep Core',
          description: 'Hold a tight plank position with steady breathing and engaged core.',
        ),
      ],
    ),
    Workout(
      id: 'w4',
      title: 'Upper Body Power',
      category: 'Upper Body',
      level: FitnessLevel.advanced,
      durationMinutes: 20,
      caloriesBurned: 210,
      description:
          'Challenging upper-body strength session targeting chest, shoulders, and triceps.',
      exercises: [
        Exercise(
          id: 'e13',
          name: 'Diamond Push-Ups',
          durationSeconds: 40,
          targetMuscle: 'Triceps & Chest',
          description: 'Bring your hands close together under your chest forming a diamond shape.',
        ),
        Exercise(
          id: 'e14',
          name: 'Pike Push-Ups',
          durationSeconds: 40,
          targetMuscle: 'Shoulders',
          description: 'Form an inverted V with your hips high and lower your head toward the floor.',
        ),
        Exercise(
          id: 'e15',
          name: 'Shoulder Taps',
          durationSeconds: 45,
          targetMuscle: 'Shoulders & Core',
          description: 'In a high plank, tap opposite shoulders alternately without swaying your hips.',
        ),
        Exercise(
          id: 'e16',
          name: 'Wide Push-Ups',
          durationSeconds: 40,
          targetMuscle: 'Chest',
          description: 'Place your hands wider than shoulder-width to emphasize chest engagement.',
        ),
      ],
    ),
    Workout(
      id: 'w5',
      title: 'Evening Mobility & Stretch',
      category: 'Flexibility',
      level: FitnessLevel.beginner,
      durationMinutes: 10,
      caloriesBurned: 55,
      description:
          'Gentle stretching routine to release muscle tension and unwind after a long day.',
      exercises: [
        Exercise(
          id: 'e17',
          name: 'Cat-Cow Stretch',
          durationSeconds: 45,
          targetMuscle: 'Spine & Back',
          description: 'Alternate arching and rounding your spine slowly with deep breaths.',
        ),
        Exercise(
          id: 'e18',
          name: 'Child’s Pose',
          durationSeconds: 45,
          targetMuscle: 'Back & Hips',
          description: 'Sit back onto your heels and reach both arms forward along the mat.',
        ),
        Exercise(
          id: 'e19',
          name: 'Cobra Stretch',
          durationSeconds: 40,
          targetMuscle: 'Abs & Chest',
          description: 'Lie face down and gently press your chest upward using your palms.',
        ),
      ],
    ),
  ];
}
