import '../../models/user_profile.dart';
import '../../models/workout.dart';

/// Kumpulan program workout bawaan aplikasi FitFlow.
class WorkoutData {
  WorkoutData._();

  static const List<String> categories = [
    'Semua',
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
          'Pemanasan tubuh menyeluruh untuk meningkatkan energi dan melancarkan sirkulasi darah di pagi hari.',
      exercises: [
        Exercise(
          id: 'e1',
          name: 'Jumping Jacks',
          durationSeconds: 30,
          targetMuscle: 'Full Body',
          description: 'Lompat sambil membuka kaki dan mengangkat kedua tangan ke atas.',
        ),
        Exercise(
          id: 'e2',
          name: 'Bodyweight Squats',
          durationSeconds: 40,
          targetMuscle: 'Legs & Glutes',
          description: 'Turunkan pinggul seperti duduk di kursi, jaga punggung tetap lurus.',
        ),
        Exercise(
          id: 'e3',
          name: 'Incline Push-Ups',
          durationSeconds: 30,
          targetMuscle: 'Chest & Arms',
          description: 'Push-up ringan dengan tumpuan tangan lebih tinggi atau lutut menempel.',
        ),
        Exercise(
          id: 'e4',
          name: 'Plank Hold',
          durationSeconds: 30,
          targetMuscle: 'Core',
          description: 'Tahan posisi tubuh lurus bertumpu pada lengan bawah dan ujung kaki.',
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
          'Latihan kardio intensitas sedang-tinggi untuk membakar kalori secara efektif dalam waktu singkat.',
      exercises: [
        Exercise(
          id: 'e5',
          name: 'High Knees',
          durationSeconds: 40,
          targetMuscle: 'Cardio & Legs',
          description: 'Lari di tempat sambil mengangkat lutut setinggi pinggang.',
        ),
        Exercise(
          id: 'e6',
          name: 'Mountain Climbers',
          durationSeconds: 40,
          targetMuscle: 'Core & Cardio',
          description: 'Posisi plank, tarik lutut kanan dan kiri ke arah dada secara bergantian.',
        ),
        Exercise(
          id: 'e7',
          name: 'Burpees',
          durationSeconds: 35,
          targetMuscle: 'Full Body',
          description: 'Turun ke posisi plank, kembali berdiri, lalu lompat ke atas.',
        ),
        Exercise(
          id: 'e8',
          name: 'Jump Squats',
          durationSeconds: 35,
          targetMuscle: 'Legs & Glutes',
          description: 'Lakukan squat lalu dorong tubuh melompat ke atas saat naik.',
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
          'Fokus memperkuat otot perut, punggung bawah, dan stabilitas tubuh inti.',
      exercises: [
        Exercise(
          id: 'e9',
          name: 'Crunches',
          durationSeconds: 40,
          targetMuscle: 'Upper Abs',
          description: 'Angkat bahu perlahan dari matras dengan kontraksi otot perut.',
        ),
        Exercise(
          id: 'e10',
          name: 'Leg Raises',
          durationSeconds: 35,
          targetMuscle: 'Lower Abs',
          description: 'Berbaring terlentang, angkat kedua kaki lurus ke atas lalu turunkan perlahan.',
        ),
        Exercise(
          id: 'e11',
          name: 'Russian Twists',
          durationSeconds: 40,
          targetMuscle: 'Obliques',
          description: 'Duduk condong ke belakang, putar tubuh ke kanan dan kiri secara bergantian.',
        ),
        Exercise(
          id: 'e12',
          name: 'Forearm Plank',
          durationSeconds: 45,
          targetMuscle: 'Deep Core',
          description: 'Tahan posisi plank dengan perut terkunci dan napas teratur.',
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
          'Latihan kekuatan tubuh bagian atas untuk membangun otot dada, bahu, dan lengan.',
      exercises: [
        Exercise(
          id: 'e13',
          name: 'Diamond Push-Ups',
          durationSeconds: 40,
          targetMuscle: 'Triceps & Chest',
          description: 'Rapatkan kedua telapak tangan membentuk segitiga di bawah dada.',
        ),
        Exercise(
          id: 'e14',
          name: 'Pike Push-Ups',
          durationSeconds: 40,
          targetMuscle: 'Shoulders',
          description: 'Bentuk tubuh seperti huruf V terbalik dan tekuk siku mengarah ke lantai.',
        ),
        Exercise(
          id: 'e15',
          name: 'Shoulder Taps',
          durationSeconds: 45,
          targetMuscle: 'Shoulders & Core',
          description: 'Dari posisi push-up, sentuh bahu berlawanan bergantian tanpa menggoyangkan pinggul.',
        ),
        Exercise(
          id: 'e16',
          name: 'Wide Push-Ups',
          durationSeconds: 40,
          targetMuscle: 'Chest',
          description: 'Buka jarak tangan lebih lebar dari bahu untuk menargetkan otot dada.',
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
          'Peregangan ringan untuk meredakan ketegangan otot setelah beraktivitas seharian.',
      exercises: [
        Exercise(
          id: 'e17',
          name: 'Cat-Cow Stretch',
          durationSeconds: 45,
          targetMuscle: 'Spine & Back',
          description: 'Lengkungkan dan turunkan punggung secara perlahan mengikuti tarikan napas.',
        ),
        Exercise(
          id: 'e18',
          name: 'Child’s Pose',
          durationSeconds: 45,
          targetMuscle: 'Back & Hips',
          description: 'Duduk di atas tumit dan panjangkan kedua lengan ke depan di matras.',
        ),
        Exercise(
          id: 'e19',
          name: 'Cobra Stretch',
          durationSeconds: 40,
          targetMuscle: 'Abs & Chest',
          description: 'Tengkurap lalu angkat dada perlahan dengan tumpuan telapak tangan.',
        ),
      ],
    ),
  ];
}
