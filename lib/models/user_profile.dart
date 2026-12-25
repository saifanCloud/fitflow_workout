/// Tingkat kebugaran pengguna yang dipilih pada tahap setup profil.
enum FitnessLevel {
  beginner('Beginner', 'Baru mulai atau jarang berolahraga'),
  intermediate('Intermediate', 'Rutin berolahraga 2-3 kali seminggu'),
  advanced('Advanced', 'Terbiasa latihan intensitas tinggi');

  const FitnessLevel(this.label, this.description);
  final String label;
  final String description;
}

/// Target utama latihan pengguna.
enum FitnessGoal {
  weightLoss('Weight Loss'),
  muscleGain('Muscle Gain'),
  stayFit('Stay Fit');

  const FitnessGoal(this.label);
  final String label;
}

/// Model data diri & preferensi kebugaran pengguna.
class UserProfile {
  final String name;
  final int age;
  final double heightCm;
  final double weightKg;
  final FitnessLevel fitnessLevel;
  final FitnessGoal goal;

  const UserProfile({
    required this.name,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.fitnessLevel,
    required this.goal,
  });

  /// Menghitung Body Mass Index (BMI) secara otomatis.
  double get bmi {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  UserProfile copyWith({
    String? name,
    int? age,
    double? heightCm,
    double? weightKg,
    FitnessLevel? fitnessLevel,
    FitnessGoal? goal,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      goal: goal ?? this.goal,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'fitnessLevel': fitnessLevel.name,
      'goal': goal.name,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? 'Athlete',
      age: (json['age'] as num?)?.toInt() ?? 20,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 170.0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 65.0,
      fitnessLevel: FitnessLevel.values.firstWhere(
        (e) => e.name == json['fitnessLevel'],
        orElse: () => FitnessLevel.beginner,
      ),
      goal: FitnessGoal.values.firstWhere(
        (e) => e.name == json['goal'],
        orElse: () => FitnessGoal.stayFit,
      ),
    );
  }
}

