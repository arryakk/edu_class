# Product Requirements Document (PRD) — EduClass

> Ringkasan Singkat: Dokumen ini menjelaskan tujuan, inspirasi, alur penggunaan, dan daftar fitur utama aplikasi EduClass dengan bahasa yang ringkas agar mudah dibaca dan dipedomani oleh seluruh anggota tim.

---

## 1. Gambaran Umum & Inspirasi Produk
EduClass (Ruang Kelas Digital) adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu mahasiswa mengelola seluruh kegiatan perkuliahan dalam satu genggaman.

Ide utama aplikasi ini terinspirasi dari Google Classroom, khususnya pada kemudahan bergabung ke kelas menggunakan kode token, pembagian materi kuliah, forum diskusi kelas, dan pengumpulan tugas secara digital. Di EduClass, konsep tersebut disederhanakan untuk layar HP dan dilengkapi dengan fitur akademik harian kampus yang sering dibutuhkan mahasiswa.

### Berikut Beberapa Fitur Utama Aplikasi EduClass:
1. Gabung kelas dengan kode token yang diberikan dosen sesuai mata kuliah masing-masing.
2. Jadwal Kuliah Real-Time mengikuti tanggal & jam perangkat HP serta agenda belajar pribadi.
3. Akses & unduh materi perkuliahan yang diunggah dosen.
4. Presensi kehadiran GPS dengan alamat otomatis yang mudah dibaca (serta mode praktis untuk Izin/Sakit).
5. Pengumpulan tugas menggunakan dokumen atau foto kamera/galeri.
6. Rekap Nilai Semester lengkap dengan rata-rata nilai tiap mata kuliah dan penjelasannya.
7. Forum diskusi kelas antar anggota yang bergabung di kode kelas yang sama.
8. Dashboard motivasi & pengingat berisi kutipan harian (REST API) dan status tugas di satu beranda.

---

## 2. Tujuan Produk
1. Memusatkan Aktivitas Kuliah: Menyatukan kelas, jadwal, presensi, materi, pengumpulan tugas, diskusi, dan nilai agar mahasiswa tidak perlu berpindah-pindah aplikasi.
2. Mencegah Tugas Terlewat: Menampilkan indikator status tugas yang jelas (`Belum Dikumpulkan`, `Sudah Dikumpulkan`, `Terlambat`) beserta halaman notifikasi pengingat.
3. Mendukung Aktivitas Nyata di Perangkat Mobile: Memanfaatkan fitur asli HP Android seperti Kamera, File Picker, GPS Lokasi, Penyimpanan Lokal, dan Jam Perangkat.

---

## 3. Alur Penggunaan Aplikasi (User Flow)
Alur aplikasi dibuat berurutan dan intuitif dari awal hingga selesai:
1. Login / Daftar Akun: Mahasiswa masuk dengan email & kata sandi (tersedia juga Mode Demo untuk pengujian cepat).
2. Beranda (Dashboard): Melihat sapaan, kutipan motivasi, ringkasan jumlah kelas & tugas, pintasan menu akademik, serta filter daftar tugas.
3. Gabung & Buka Kelas: Memasukkan token kelas (contoh: `MOBILE-2026`) untuk mengakses daftar tugas, materi ajar, presensi, dan ruang diskusi kelas tersebut.
4. Kegiatan Harian Kelas: Mengecek jadwal hari ini, mengisi presensi kehadiran berbasis alamat GPS (atau Izin/Sakit), membaca/mengunduh materi, dan berdiskusi di forum kelas bersama teman dari HP masing-masing.
5. Pengumpulan Tugas: Memotret lembar tugas langsung dengan kamera HP atau memilih file PDF/dokumen, lalu mengirimkannya ke server hingga status di Beranda otomatis berubah menjadi Sudah Dikumpulkan.
6. Evaluasi & Pengaturan: Memantau rata-rata nilai per mata kuliah di menu Rekap Nilai, memperbarui profil mahasiswa, atau mengganti tampilan ke Mode Gelap (Dark Mode).

---

## 4. Kebutuhan Fitur & User Story Utama
1. US-01 (Autentikasi Akun): Sebagai mahasiswa, saya ingin mendaftar dan masuk ke akun saya agar data kelas serta tugas tersimpan aman. (Kriteria: validasi email & sandi berjalan, pesan error jaringan jelas, dan tersedia Mode Demo).
2. US-02 (Dashboard Beranda): Sebagai mahasiswa, saya ingin melihat ringkasan kelas, tugas, kutipan motivasi, dan menu cepat di Beranda. (Kriteria: statistik kelas/tugas akurat, kutipan motivasi dari API tampil, dan filter tugas berfungsi).
3. US-03 (Gabung Kelas via Token): Sebagai mahasiswa, saya ingin bergabung ke mata kuliah menggunakan kode token seperti di Google Classroom. (Kriteria: token diverifikasi, mencegah gabung ganda, dan membuka detail kelas).
4. US-04 (Kumpul Tugas Kamera/File): Sebagai mahasiswa, saya ingin mengumpulkan tugas lewat foto kamera, galeri, atau file dokumen dari HP. (Kriteria: berkas berhasil diunggah ke Supabase, dapat diperbarui/dihapus, dan status di Beranda langsung berubah).
5. US-05 (Jadwal Kuliah Device): Sebagai mahasiswa, saya ingin melihat jadwal kuliah sesuai hari/jam HP saya serta mencatat agenda belajar. (Kriteria: hari aktif mengikuti waktu perangkat, menandai kelas berlangsung, dan dapat menambah agenda).
6. US-06 (Presensi GPS & Izin/Sakit): Sebagai mahasiswa, saya ingin mengisi presensi kuliah menggunakan lokasi GPS HP maupun mengajukan Izin/Sakit. (Kriteria: status Hadir membaca GPS & mengubahnya ke alamat terbaca; Izin/Sakit tidak wajib mengisi lokasi & catatan).
7. US-07 (Materi & Forum Kelas): Sebagai mahasiswa, saya ingin membaca atau mengunduh materi dosen serta berdiskusi di forum kelas. (Kriteria: materi dapat dibaca & diunduh ke HP; forum tersinkronisasi antar perangkat pada token kelas yang sama).
8. US-08 (Nilai, Notifikasi & Profil): Sebagai mahasiswa, saya ingin melihat rekap nilai semester, notifikasi tugas, pengaturan tema, profil, dan info tim. (Kriteria: rata-rata nilai semester & tiap MK tampil beserta penjelasannya, Dark Mode berjalan, dan halaman About memuat NIM & nama 3 anggota).

---

## 5. Daftar 16 Halaman (Screen) Fungsional
Seluruh fitur di atas diwujudkan ke dalam 16 halaman aktif yang saling terhubung:
1. Akses & Navigasi Utama (3 Screen): `AuthScreen` (Login/Daftar), `MainNavigationScreen` (Navigasi Bawah & Drawer), `HomeScreen` (Beranda).
2. Manajemen Kelas & Tugas (4 Screen): `ClassListScreen` (Daftar & Gabung Kelas), `ClassDetailScreen` (Detail Kelas), `TaskDetailScreen` (Rincian Tugas), `SubmitTaskScreen` (Unggah Tugas Kamera/File).
3. Aktivitas Akademik & Evaluasi (5 Screen): `ScheduleScreen` (Jadwal & Agenda), `AttendanceScreen` (Presensi GPS), `MaterialViewerScreen` (Baca & Unduh Materi), `ForumScreen` (Diskusi Kelas Multi-HP), `GradeRecapScreen` (Rekap Nilai Semester & MK).
4. Pengguna & Informasi Aplikasi (4 Screen): `NotificationScreen` (Pengingat Tenggat), `ProfileScreen` (Profil Mahasiswa), `SettingsScreen` (Pengaturan & Tema Gelap), `AboutScreen` (Tentang Aplikasi & Identitas Tim).

---

## 6. Standar Teknis & Keamanan
1. Arsitektur Kode: Menggunakan pola berlapis `Screen - Provider - Repository - Service` agar pemisahan antara tampilan UI, pengelolaan state, dan akses database tetap bersih.
2. Layanan Data: Supabase (Auth, PostgreSQL Database, Storage) + REST API publik (`dummyjson.com/quotes`) + OpenStreetMap Nominatim (reverse geocoding alamat GPS).
3. Keamanan Kredensial: URL dan anonKey Supabase tidak pernah ditulis langsung (hardcoded) di kode repository, melainkan dibaca dari konfigurasi lokal `.env.json` yang terdaftar di `.gitignore`.
