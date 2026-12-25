# Fitflow Workout

<p align="center">
  <img src="assets/images/fitflow_logo.png" alt="Fitflow Workout Logo" width="140" />
</p>

**Fitflow Workout** adalah aplikasi mobile Workout & Fitness berbasis Flutter dengan tema kustom **Cyan–Emerald (`#06B6D4` → `#10B981`)** dan **Deep Navy (`#0B1120`)** yang mendukung **Light & Dark Mode**, timer latihan interaktif, penyimpanan riwayat latihan persisten, grafik progres mingguan, *daily streak*, serta integrasi API publik untuk eksplorasi gerakan latihan.

---

## Fitur Utama

### Fitur Wajib (Part 1–4)
1. **Onboarding (`OnboardingScreen`)**
   - 3 slide pengenalan aplikasi dengan indikator animasi serta tombol *Skip*, *Next*, dan *Get Started*.
   - Status onboarding disimpan lokal di `SharedPreferences` sehingga hanya muncul saat aplikasi pertama kali dibuka.
2. **Fitness Level & Profile Setup (`ProfileSetupScreen`)**
   - Pemilihan level (*Beginner*, *Intermediate*, *Advanced*) dan target utama (*Weight Loss*, *Muscle Gain*, *Stay Fit*).
   - Input data diri (*Name*, *Age*, *Height*, *Weight*) lengkap dengan validasi form dan kalkulasi BMI otomatis.
3. **Menu Utama & Home Dashboard (`MainNavScreen` & `HomeScreen`)**
   - `NavigationBar` 5 tab: **Home**, **Workouts**, **Explore**, **History**, dan **Profile**.
   - Sapaan personal, *Activity Summary* (*Workouts*, *Total Time*, *Calories Burned*), badge **Daily Streak**, **Last 7 Days Progress** chart, filter kategori, dan daftar rekomendasi workout sesuai level pengguna.
4. **Workout List & Detail (`WorkoutListScreen` & `WorkoutDetailScreen`)**
   - Pencarian program workout serta filter berdasarkan kategori dan level.
   - Halaman detail menampilkan deskripsi program, estimasi durasi, kalori, dan daftar gerakan secara berurutan.

### Fitur Mandiri (Dikembangkan Sendiri)
5. **Interactive Workout Timer (`WorkoutTimerScreen`)**
   - Hitung mundur interaktif dengan *Circular Progress* serta kontrol **Start**, **Pause**, dan **Reset**.
   - Berpindah otomatis ke gerakan berikutnya saat timer habis, dilengkapi navigasi *Previous / Next / Finish* dan penghitung *total session time*.
6. **Persistent Workout History (`HistoryScreen` & `LocalStorageService`)**
   - Setiap sesi latihan yang selesai otomatis disimpan ke `SharedPreferences` dalam format JSON.
   - Data tetap tersimpan meskipun aplikasi ditutup dan dibuka kembali, lengkap dengan fitur hapus satuan atau *Clear All History*.
7. **Tema & Branding Kustom (`AppTheme`)**
   - Nama aplikasi **Fitflow Workout**, logo kustom `assets/images/fitflow_logo.png`, serta palet warna Cyan–Teal & Deep Navy.

### Nilai Tambah
8. **Public API Explorer (`ExploreScreen` & `ExerciseApiService`)**
   - Mengambil katalog gerakan latihan dari [Wger Exercise API](https://wger.de/api/v2/exerciseinfo/) lengkap dengan *loading indicator*, *error state*, tombol *Try Again*, pencarian, dan *muscle target chips*.
9. **Weekly Progress Chart, Daily Streak, Dark Mode & Log Out**
   - Grafik batang durasi latihan 7 hari terakhir (`WeeklyProgressChart`) dan kalkulasi *daily streak* (`calculateDailyStreak`).
   - Halaman **Profile** (`ProfileScreen`) dilengkapi **Edit Profile**, toggle **Dark Mode**, dan tombol **Log Out** dengan dialog konfirmasi.

---

## Tech Stack & Packages

- **Flutter** (Material 3) & **Dart**
- `shared_preferences` — Penyimpanan lokal persisten (onboarding, profil user, dark mode, riwayat latihan)
- `http` — Request HTTP ke Wger Public API
- `google_fonts` — Tipografi `Plus Jakarta Sans`
- `intl` — Format tanggal & waktu pada riwayat latihan dan grafik mingguan

---

## Struktur Folder Project

```text
lib/
├── main.dart                                   # Entry point, ThemeMode, & _AppEntryGate
├── core/
│   ├── constants/workout_data.dart             # Data program workout & gerakan bawaan
│   └── theme/app_theme.dart                    # Palet warna & Light/Dark ThemeData
├── models/
│   ├── user_profile.dart                       # Model UserProfile, FitnessLevel, FitnessGoal
│   ├── workout.dart                            # Model Workout & Exercise
│   └── workout_history.dart                    # Model WorkoutHistory (toJson / fromJson)
├── services/
│   ├── local_storage_service.dart              # CRUD penyimpanan lokal SharedPreferences
│   └── exercise_api_service.dart               # HTTP client untuk Wger Exercise API
├── widgets/
│   ├── workout_card.dart                       # Kartu ringkasan workout reusable
│   └── weekly_progress_chart.dart            # Grafik batang 7 hari & kalkulasi streak
└── screens/
    ├── onboarding/onboarding_screen.dart       # Part 1: Onboarding
    ├── profile_setup/profile_setup_screen.dart # Part 2: Setup level & data diri
    ├── home/
    │   ├── main_nav_screen.dart                # Kerangka 5 tab Bottom Navigation
    │   └── home_screen.dart                    # Part 3: Home Dashboard
    ├── workout/
    │   ├── workout_list_screen.dart            # Part 4: Daftar & filter workout
    │   └── workout_detail_screen.dart          # Part 4: Detail gerakan & Start Workout
    ├── timer/workout_timer_screen.dart         # Timer: Start, Pause, Reset
    ├── history/history_screen.dart             # Daftar riwayat latihan persisten
    ├── explore/explore_screen.dart             # Katalog gerakan dari API publik
    └── profile/profile_screen.dart             # Profil, Dark Mode toggle, & Log Out
```

---

## Panduan Belajar Kode (Untuk Demo 2–3 Menit)

### 1. Cara Kerja Timer (`lib/screens/timer/workout_timer_screen.dart`)
- Menggunakan `Timer.periodic(const Duration(seconds: 1), ...)` dari `dart:async`.
- Setiap detik, `_totalElapsedSeconds` bertambah `1` dan `_remainingSeconds` berkurang `1` di dalam `setState()`.
- **Start (`_startTimer`):** Memulai `Timer.periodic` jika belum berjalan (`!_isRunning`).
- **Pause (`_pauseTimer`):** Memanggil `_timer?.cancel()` tanpa mereset `_remainingSeconds`, sehingga saat **Start** ditekan lagi hitungan berlanjut dari detik terakhir.
- **Reset (`_resetCurrentExercise`):** Menghentikan timer dan mengembalikan `_remainingSeconds` ke `durationSeconds` gerakan saat ini.
- **Auto-Next & Finish:** Ketika `_remainingSeconds` mencapai `0`, aplikasi otomatis lanjut ke gerakan berikutnya atau memanggil `_finishWorkout()` jika sudah gerakan terakhir.
- **`dispose()`:** Memanggil `_timer?.cancel()` agar tidak terjadi *memory leak* saat halaman ditutup.

### 2. Cara Kerja Riwayat Persisten (`lib/services/local_storage_service.dart`)
- Saat latihan selesai di `WorkoutTimerScreen`, callback `onWorkoutFinished` di `WorkoutDetailScreen` membuat objek `WorkoutHistory` (judul, kategori, durasi, estimasi kalori, jumlah gerakan, dan timestamp).
- `WorkoutHistory.toJson()` + `jsonEncode()` mengubah objek menjadi string JSON, lalu disimpan oleh `LocalStorageService.addWorkoutHistory()` ke `SharedPreferences` pada key `'workout_history_list'`.
- Saat aplikasi dibuka ulang, `HistoryScreen` dan `HomeScreen` memanggil `getWorkoutHistory()`, membaca `getStringList('workout_history_list')`, lalu mengonversi tiap JSON kembali menjadi `WorkoutHistory` via `WorkoutHistory.fromJson()`.

---

## Cara Menjalankan & Build APK

```powershell
# 1. Install dependencies
flutter pub get

# 2. Cek analisis kode & unit test
flutter analyze
flutter test

# 3. Jalankan aplikasi
flutter run

# 4. Build APK release
flutter build apk --release
```

Output file APK release:
`build/app/outputs/flutter-apk/app-release.apk`
