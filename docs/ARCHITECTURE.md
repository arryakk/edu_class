# Arsitektur Aplikasi — EduClass

## 1. Pola Berlapis (Layered Architecture)
```
lib/
├── models/          # Entitas data (ClassModel, TaskModel, ProfileModel, QuoteModel, AcademicModels)
├── services/        # Klien eksternal (SupabaseService, ApiService)
├── repositories/    # Abstraksi sumber data (ClassRepository, TaskRepository, AcademicRepository)
├── providers/       # State management ChangeNotifier (AuthProvider, ClassProvider, TaskProvider, AcademicProvider)
├── screens/         # 16 halaman fungsional UI + validasi form
└── widgets/         # Komponen UI reusable (AppDrawer, ResponsiveScaffold, TaskCard, StatusBadge, JoinClassDialog)
```

## 2. Daftar 16 Screen Fungsional
1. `AuthScreen` — Login, registrasi, dan mode demo.
2. `MainNavigationScreen` — Shell navigasi utama responsif (BottomBar / NavigationRail).
3. `HomeScreen` — Dashboard statistik, menu akademik cepat, quote motivasi, filter tugas.
4. `ClassListScreen` — Daftar kelas aktif & salin token.
5. `ClassDetailScreen` — Detail mata kuliah (tab tugas, materi, akses presensi & forum).
6. `TaskDetailScreen` — Detail tugas, instruksi, status pengumpulan, hapus pengumpulan.
7. `SubmitTaskScreen` — Upload berkas tugas via kamera atau dokumen.
8. `ScheduleScreen` — Jadwal kuliah mingguan & tambah agenda belajar pribadi.
9. `AttendanceScreen` — Form presensi kuliah & riwayat kehadiran.
10. `MaterialViewerScreen` — Daftar modul materi, pembaca ringkasan & progres belajar.
11. `ForumScreen` — Forum diskusi kelas, buat topik & kirim balasan.
12. `GradeRecapScreen` — Rekap nilai tugas/kuis/proyek & rata-rata nilai.
13. `NotificationScreen` — Pemberitahuan tenggat waktu & status pengumpulan.
14. `ProfileScreen` — Edit data mahasiswa & foto profil.
15. `SettingsScreen` — Pengaturan mode gelap, notifikasi, dan sinkronisasi Supabase.
16. `AboutScreen` — Informasi aplikasi, logo resmi, arsitektur, serta NIM & nama seluruh anggota.

## 3. Skema Database Supabase (Ringkasan)
- `profiles`: `id (uuid PK -> auth.users)`, `full_name`, `nim`, `prodi`, `fakultas`, `email`, `updated_at`
- `classes`: `id (text PK)`, `name`, `code (unique)`, `lecturer`, `room`, `semester`, `description`
- `class_members`: `id`, `user_id (uuid)`, `class_id (text)`
- `submissions`: `id`, `user_id (uuid)`, `task_id`, `file_name`, `file_type`, `file_url`, `submitted_at`
- Storage bucket `assignments` untuk menyimpan file lampiran tugas.

## 4. Konfigurasi Keamanan
- `lib/main.dart` membaca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` melalui `String.fromEnvironment(...)`.
- Nilai asli disimpan di `.env.json` (masuk `.gitignore`), sedangkan template dibagikan lewat `.env.json.example`.
