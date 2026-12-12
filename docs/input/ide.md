# Ide Awal & Rumusan Masalah — EduClass

- **Nama Aplikasi:** EduClass
- **Kelompok / Kelas:** Kelas TRPL 5A
- **Ketua Kelompok:** I Putu Arya Dipta Yudistira (2455011002)
- **Anggota:** Putu Rangga Raditya Putra (2455011007), Didat Akmal Fatron (2455011012)

## Permasalahan Nyata
Mahasiswa sering kesulitan memantau tugas kuliah, tenggat waktu pengumpulan, materi pembelajaran, jadwal kelas, presensi, diskusi kelas, serta rekap nilai karena informasi tersebar di banyak grup chat dan platform terpisah.

## Pengguna Sasaran
1. **Mahasiswa:** bergabung ke kelas dengan kode token, melihat jadwal & materi, mencatat presensi, mengumpulkan tugas (foto kamera/dokumen), berdiskusi di forum, memantau notifikasi tenggat waktu, dan melihat rekap nilai.
2. **Dosen / Pengampu (perluasan):** menyediakan katalog kelas, deskripsi mata kuliah, tugas, dan umpan balik penilaian.

## Batasan Proyek
- Menggunakan Flutter dengan arsitektur `Screen - Provider - Repository`.
- Backend menggunakan Supabase (Auth, Database, Storage) + REST API kutipan motivasi.
- Kredensial backend disimpan di luar repository melalui `.env.json` (`--dart-define-from-file`).
