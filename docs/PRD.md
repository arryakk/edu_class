# Product Requirements Document (PRD) — EduClass

## 1. Ringkasan Produk
**EduClass** adalah aplikasi mobile pembelajaran terpadu berbasis Flutter untuk membantu mahasiswa mengelola kelas perkuliahan, jadwal, presensi, materi ajar, pengumpulan tugas berbasis kamera/file, forum diskusi, dan rekap nilai dalam satu aplikasi.

## 2. Tujuan & Masalah yang Diselesaikan
- Menyatukan informasi kelas, tugas, materi, jadwal, presensi, dan diskusi ke satu alur yang terstruktur.
- Mengurangi keterlambatan pengumpulan tugas melalui pemantauan status (`Menunggu`, `Selesai`, `Terlambat`) dan layar notifikasi.
- Mendukung kolaborasi dan keamanan kredensial sesuai standar proyek perangkat lunak.

## 3. User Story Utama
| ID | User Story | Acceptance Criteria |
|---|---|---|
| US-01 | Sebagai mahasiswa, saya ingin masuk/mendaftar akun agar data kelas dan tugas saya tersimpan aman. | Validasi email & password berjalan; error koneksi/kredensial ditangani jelas; tersedia Mode Demo. |
| US-02 | Sebagai mahasiswa, saya ingin melihat ringkasan kelas, tugas, dan menu akademik di beranda. | Kartu statistik, filter tugas, quote motivasi, dan menu cepat 1-ketuk tampil responsif. |
| US-03 | Sebagai mahasiswa, saya ingin bergabung ke kelas via token dan melihat detail kelas. | Input token tervalidasi, mencegah duplikasi kelas, dan membuka detail tugas & materi kelas. |
| US-04 | Sebagai mahasiswa, saya ingin mengumpulkan tugas menggunakan kamera atau file dokumen. | Mendukung kamera/galeri & file picker, preview berkas, serta update/hapus pengumpulan. |
| US-05 | Sebagai mahasiswa, saya ingin memantau jadwal kuliah dan menambah agenda belajar pribadi. | Filter per hari berjalan, form tambah agenda tervalidasi, dan tersimpan di state. |
| US-06 | Sebagai mahasiswa, saya ingin mencatat presensi perkuliahan beserta lokasi & catatan. | Validasi input lokasi/catatan berjalan dan riwayat presensi langsung ter-update. |
| US-07 | Sebagai mahasiswa, saya ingin membaca materi kuliah dan berdiskusi di forum kelas. | Progres materi terhitung otomatis; topik & balasan forum dapat dibuat dengan validasi. |
| US-08 | Sebagai mahasiswa, saya ingin melihat rekap nilai, notifikasi, pengaturan tema, profil, dan info tim. | Nilai rata-rata terhitung, dark mode berfungsi, serta halaman About menampilkan NIM & nama tim. |

## 4. Ruang Lingkup Teknis
- **Platform:** Android (target rilis APK), Web, Windows, iOS/macOS.
- **Keamanan:** API key tidak disimpan di kode sumber (memakai `--dart-define-from-file=.env.json`).
- **Jumlah Halaman Aktif:** 16 screen fungsional yang saling terhubung.
