# FitFlow — Workout & Fitness Tracker (Flutter)

**FitFlow** adalah aplikasi mobile Workout & Fitness berbasis Flutter dengan tema kustom (*Electric Emerald & Deep Slate*, mendukung Light & Dark Mode), timer latihan interaktif, penyimpanan riwayat latihan persisten, grafik progres mingguan, penghitung *daily streak*, serta integrasi API publik untuk eksplorasi gerakan latihan.

---

## Fitur Utama

1. **Onboarding (Part 1)**
   - 3 slide pengenalan aplikasi dengan animasi indikator dan tombol *Lewati / Mulai Sekarang*.
   - Status onboarding disimpan secara lokal sehingga hanya muncul saat pertama kali membuka aplikasi.
2. **Setup Profil & Level Fitness (Part 2)**
   - Pemilihan level (*Beginner*, *Intermediate*, *Advanced*) dan target latihan (*Weight Loss*, *Muscle Gain*, *Stay Fit*).
   - Input data diri (nama, usia, tinggi, berat) dengan validasi form dan kalkulasi BMI otomatis.
3. **Menu Utama & Home Dashboard (Part 3)**
   - `NavigationBar` 5 tab: **Home**, **Workouts**, **Explore**, **Riwayat**, dan **Profil**.
   - Sapaan personal, ringkasan statistik, **Daily Streak**, **Grafik Progres 7 Hari**, kategori latihan, dan rekomendasi workout sesuai level pengguna.
4. **Daftar & Detail Workout (Part 4)**
   - Pencarian program workout serta filter berdasarkan kategori dan level.
   - Halaman detail berisi deskripsi program, estimasi kalori, durasi, dan daftar gerakan.
5. **Timer Latihan (Fitur Mandiri #1)**
   - Hitung mundur interaktif (*Circular Progress*) dengan tombol **Mulai**, **Jeda**, dan **Reset**.
   - Otomatis berpindah ke gerakan berikutnya saat waktu habis, serta tombol navigasi *Sebelumnya / Berikutnya / Selesai*.
6. **Riwayat Latihan Persisten (Fitur Mandiri #2)**
   - Setiap sesi latihan yang selesai otomatis disimpan ke `SharedPreferences` dalam format JSON.
   - Data tetap tersimpan meskipun aplikasi ditutup dan dibuka kembali, lengkap dengan fitur hapus satuan atau hapus semua.
7. **Nilai Tambah (Opsional)**
   - **Explore API:** Mengambil katalog gerakan dari API publik [Wger Exercise API](https://wger.de/api/v2/exerciseinfo/) lengkap dengan *loading indicator*, *error state*, dan tombol *Coba Lagi*.
   - **Grafik Progres & Daily Streak:** Visualisasi menit latihan 7 hari terakhir dan penghitung hari beruntun.
   - **Dark Mode Toggle:** Pengaturan tema terang/gelap yang tersimpan secara lokal.

---

## Struktur Folder Project

```text
lib/
├── main.dart                                  # Entry point, ThemeMode, dan _AppEntryGate
├── core/
│   ├── constants/workout_data.dart            # Data program workout & gerakan lokal
│   └── theme/app_theme.dart                   # Palet warna FitFlow (Light & Dark Theme)
├── models/
│   ├── user_profile.dart                      # Model UserProfile, FitnessLevel, FitnessGoal
│   ├── workout.dart                           # Model Workout & Exercise
│   └── workout_history.dart                   # Model WorkoutHistory (toJson / fromJson)
├── services/
│   ├── local_storage_service.dart             # Persistence dengan SharedPreferences
│   └── exercise_api_service.dart              # HTTP client untuk Wger Exercise API
├── widgets/
│   ├── workout_card.dart                      # Kartu ringkasan workout reusable
│   └── weekly_progress_chart.dart           # Grafik batang 7 hari & kalkulasi streak
└── screens/
    ├── onboarding/onboarding_screen.dart      # Halaman Onboarding (Part 1)
    ├── profile_setup/profile_setup_screen.dart# Setup level & data diri (Part 2)
    ├── home/
    │   ├── main_nav_screen.dart               # Kerangka Bottom Navigation
    │   └── home_screen.dart                   # Dashboard Home (Part 3)
    ├── workout/
    │   ├── workout_list_screen.dart           # Daftar & filter workout (Part 4)
    │   └── workout_detail_screen.dart         # Detail gerakan & tombol mulai (Part 4)
    ├── timer/workout_timer_screen.dart        # Timer Mulai, Jeda, Reset
    ├── history/history_screen.dart            # Daftar riwayat tersimpan
    ├── explore/explore_screen.dart            # Katalog gerakan dari API publik
    └── profile/profile_screen.dart            # Info profil & toggle Dark Mode
```

---

## Panduan Belajar Membaca Kode (Persiapan Video Demo)

### 1. Bagaimana Cara Kerja Timer (`lib/screens/timer/workout_timer_screen.dart`)?
- Timer menggunakan `Timer.periodic(const Duration(seconds: 1), ...)` dari `dart:async`.
- Setiap 1 detik, `_totalElapsedSeconds` bertambah 1 dan `_remainingSeconds` berkurang 1 di dalam `setState()`.
- **Mulai (`_startTimer`):** Mengaktifkan `Timer.periodic` jika belum berjalan (`!_isRunning`).
- **Jeda (`_pauseTimer`):** Memanggil `_timer?.cancel()` tanpa mengubah `_remainingSeconds`, sehingga saat ditekan **Mulai** lagi hitungan berlanjut dari detik terakhir.
- **Reset (`_resetCurrentExercise`):** Memanggil `_timer?.cancel()` dan mengembalikan `_remainingSeconds` ke `durationSeconds` gerakan saat ini.
- **Saat waktu gerakan habis (`_remainingSeconds == 0`):** Jika masih ada gerakan berikutnya, `_currentIndex` bertambah; jika sudah gerakan terakhir, `_finishWorkout()` dipanggil.
- **`dispose()`:** Memastikan `_timer?.cancel()` dipanggil saat layar ditutup agar tidak terjadi *memory leak*.

### 2. Bagaimana Riwayat Tersimpan Permanen (`lib/services/local_storage_service.dart`)?
- Saat latihan selesai di `WorkoutTimerScreen`, callback `onWorkoutFinished` di `WorkoutDetailScreen` membuat objek `WorkoutHistory`.
- `WorkoutHistory.toJson()` mengubah objek menjadi `Map`, lalu `jsonEncode()` mengubahnya menjadi `String` JSON.
- `LocalStorageService.addWorkoutHistory()` menyimpan daftar string JSON tersebut ke `SharedPreferences` dengan key `'workout_history_list'`.
- Saat aplikasi dibuka kembali, `HistoryScreen` dan `HomeScreen` memanggil `getWorkoutHistory()`, membaca `getStringList('workout_history_list')`, lalu mengubah tiap JSON kembali menjadi objek `WorkoutHistory` menggunakan `WorkoutHistory.fromJson()`.

---

## Cara Menjalankan & Build APK

```powershell
# 1. Install dependencies
flutter pub get

# 2. Cek analisis kode (pastikan 0 error)
flutter analyze

# 3. Jalankan di emulator / HP
flutter run

# 4. Build file APK release untuk dikumpulkan
flutter build apk --release
```
File APK hasil build berada di:
`build/app/outputs/flutter-apk/app-release.apk`
