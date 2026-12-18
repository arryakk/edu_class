# Daftar Tugas & Pembagian Anggota (`docs/TASKS.md`)

> Kelompok terdiri dari 3 orang (Kelas TRPL 5A): I Putu Arya Dipta Yudistira (`@arryakk`), Putu Rangga Raditya Putra (`@ranggaraditya377`), dan Didat Akmal Fatron (`@didatfatron`).

| ID | Modul / Fitur | Penanggung Jawab | Screen / File Terkait | Kriteria Uji | Status |
|---|---|---|---|---|---|
| T01 | Setup arsitektur, keamanan `.env.json`, Auth & Navigasi Responsif | I Putu Arya Dipta Yudistira (2455011002 - Ketua) | `lib/main.dart`, `auth_screen.dart`, `main_navigation_screen.dart`, `responsive_layout.dart` | Login/Daftar/Demo berjalan, API key tidak di-hardcode | Done |
| T02 | Pemasangan Logo Resmi & Ikon Multi-Platform | I Putu Arya Dipta Yudistira (2455011002 - Ketua) | `assets/images/`, `pubspec.yaml`, `android/.../res/`, `web/`, `windows/` | Logo tampil di launcher icon, splash, dan UI | Done |
| T03 | Dashboard Beranda & Quote REST API | Putu Rangga Raditya Putra (2455011007) | `home_screen.dart`, `api_service.dart`, `quote_model.dart` | Ringkasan kelas/tugas & filter tampil akurat | Done |
| T04 | Daftar Kelas, Gabung Token, Detail Kelas & Materi | Putu Rangga Raditya Putra (2455011007) | `class_list_screen.dart`, `class_detail_screen.dart`, `material_viewer_screen.dart`, `class_provider.dart`, `class_repository.dart` | Gabung token tervalidasi, materi bisa dibaca & diunduh | Done |
| T05 | Detail Tugas, Upload Kamera/File & CRUD Supabase | I Putu Arya Dipta Yudistira (2455011002 - Ketua) | `task_detail_screen.dart`, `submit_task_screen.dart`, `task_provider.dart`, `task_repository.dart` | Kamera/file picker jalan, status sinkron ke Beranda | Done |
| T06 | Jadwal Kuliah & Agenda Belajar (Waktu Device) | Didat Akmal Fatron (2455011012) | `schedule_screen.dart`, `device_time_helper.dart`, `academic_provider.dart` | Filter hari & tambah agenda mengikuti waktu device | Done |
| T07 | Presensi Kuliah (GPS & Alamat Terbaca) | Didat Akmal Fatron (2455011012) | `attendance_screen.dart`, `location_service.dart`, `academic_models.dart` | Lokasi GPS terbaca untuk Hadir; Izin/Sakit tanpa lokasi | Done |
| T08 | Forum Diskusi Kelas Multi-Device | Didat Akmal Fatron (2455011012) | `forum_screen.dart`, `supabase_service.dart`, `docs/supabase_forum_schema.sql` | Diskusi tersinkron antar HP dengan token kelas sama | Done |
| T09 | Rekap Nilai Semester & Per Mata Kuliah | Putu Rangga Raditya Putra (2455011007) | `grade_recap_screen.dart`, `academic_repository.dart` | Rata-rata semester & tiap MK serta penjelasan tampil | Done |
| T10 | Profil, Pengaturan, Notifikasi & Halaman About Tim | Seluruh Anggota | `profile_screen.dart`, `settings_screen.dart`, `notification_screen.dart`, `about_screen.dart` | Dark mode jalan, About muat NIM & nama 3 anggota | Done |
| T11 | Pengujian Widget & Analisis Kode | Seluruh Anggota | `test/widget_test.dart` | `dart analyze` bersih & `flutter test` lulus | Done |
| T12 | Kolaborasi GitHub, Rilis APK & PDF Form 1-6 | Seluruh Anggota | `README.md`, GitHub Releases, PDF Worksheet | Commit tiap anggota ada, APK siap pasang di HP | Done |
