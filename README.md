# EduClass — Ruang Kelas Digital (Proyek UAS Mobile)

Aplikasi mobile pembelajaran berbasis **Flutter** untuk membantu mahasiswa mengelola kelas, jadwal, presensi, materi, pengumpulan tugas via kamera/dokumen, forum diskusi, dan rekap nilai dalam satu aplikasi.

## Fitur Utama (16 Screen Fungsional)
- **Autentikasi & Mode Demo** (`AuthScreen`)
- **Navigasi Responsif** Mobile `NavigationBar` + `Drawer` & Tablet/Desktop `NavigationRail` (`MainNavigationScreen`)
- **Beranda & Quote Motivasi REST API** (`HomeScreen`)
- **Manajemen Kelas & Gabung Token** (`ClassListScreen`, `ClassDetailScreen`)
- **Tugas & Pengumpulan Kamera/File** (`TaskDetailScreen`, `SubmitTaskScreen`)
- **Jadwal Kuliah & Agenda** (`ScheduleScreen`)
- **Presensi Perkuliahan** (`AttendanceScreen`)
- **Materi & Progres Belajar** (`MaterialViewerScreen`)
- **Forum Diskusi Kelas** (`ForumScreen`)
- **Rekap Nilai Akademik** (`GradeRecapScreen`)
- **Notifikasi, Profil, Pengaturan Tema & Tentang Tim** (`NotificationScreen`, `ProfileScreen`, `SettingsScreen`, `AboutScreen`)

## Arsitektur
Menggunakan pola **Screen - Provider - Repository - Service**:
- `lib/screens/` — UI dan validasi input
- `lib/providers/` — State management (`AuthProvider`, `ClassProvider`, `TaskProvider`, `AcademicProvider`)
- `lib/repositories/` & `lib/services/` — Abstraksi data, Supabase, dan REST API
- `lib/models/` — Model data aplikasi

## Menjalankan Aplikasi dengan Aman (Tanpa Hardcode API Key)
1. Salin template konfigurasi ke file lokal (keduanya diabaikan `.gitignore`):
   ```bash
   cp assets/config/env.example.json assets/config/env.json
   ```
   *(Opsional: bisa juga memakai `.env.json` dari `.env.json.example`)*
2. Isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` milik proyek Supabase aktif pada `assets/config/env.json`.
3. Jalankan atau build APK langsung tanpa perlu flag tambahan (atau tetap bisa pakai `--dart-define-from-file=.env.json`):
   ```bash
   flutter run
   flutter build apk --release
   ```

## Dokumen Proyek (AIDLC / Worksheet 11b)
- `AGENTS.md` — Aturan kerja agen AI & pencatatan AI-Log otomatis
- `docs/input/ide.md` — Ide awal & permasalahan
- `docs/PRD.md` — Product Requirements Document
- `docs/ARCHITECTURE.md` — Rancangan arsitektur & skema database
- `docs/TASKS.md` — Breakdown task & pembagian anggota kelompok
- `docs/ai-log/` — Catatan kolaborasi AI per anggota

## Rilis APK Android (GitHub Releases) & Video Demo
- **Tag Rilis:** `v1.0.0`
- **Halaman Rilis:** https://github.com/arryakk/edu_class/releases/tag/v1.0.0
- **Unduh Langsung APK:** https://github.com/arryakk/edu_class/releases/download/v1.0.0/EduClass-v1.0.0.apk
- **Video Demo Aplikasi (YouTube):** https://youtu.be/fdbxkKTqKoA

## Tim Pengembang (Kelas TRPL 5A)
- **Ketua:** I Putu Arya Dipta Yudistira (`2455011002`) — GitHub: [@arryakk](https://github.com/arryakk)
- **Anggota 2:** Putu Rangga Raditya Putra (`2455011007`) — GitHub: [@ranggaraditya377](https://github.com/ranggaraditya377)
- **Anggota 3:** Didat Akmal Fatron (`2455011012`) — GitHub: [@didatfatron](https://github.com/didatfatron)
