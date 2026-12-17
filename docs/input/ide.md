# Ide Awal & Latar Belakang Proyek — EduClass

## Identitas Kelompok
1. Nama Aplikasi: EduClass (Ruang Kelas Digital)
2. Kelas: TRPL 5A
3. Ketua Kelompok: I Putu Arya Dipta Yudistira (`2455011002`)
4. Anggota 2: Putu Rangga Raditya Putra (`2455011007`)
5. Anggota 3: Didat Akmal Fatron (`2455011012`)

---

## 1. Inspirasi Awal (Terinspirasi dari Google Classroom)
Ide pembuatan EduClass berawal dari pengalaman kami sehari-hari sebagai mahasiswa saat menggunakan Google Classroom di perkuliahan. Kami menyukai cara kerja Google Classroom yang sederhana dan praktis—mahasiswa cukup memasukkan kode kelas (token) untuk bergabung, lalu bisa langsung membaca materi dari dosen dan mengumpulkan tugas di satu tempat.

Namun, selama menjalani perkuliahan di kampus, kami menyadari masih ada beberapa kebutuhan harian mahasiswa yang belum tercakup langsung di dalamnya, sehingga mahasiswa tetap harus membuka banyak aplikasi atau grup chat berbeda, seperti:
1. Mengecek jadwal kuliah harian yang menyesuaikan jam perangkat dan menambah catatan agenda belajar pribadi.
2. Melakukan presensi kehadiran kuliah berbasis lokasi GPS di kampus (maupun mengajukan Izin/Sakit dengan cepat).
3. Melihat rekap nilai seluruh mata kuliah beserta rata-rata nilai dan penjelasan penilaian dalam satu semester.

Dari pengalaman tersebut, muncul ide untuk membangun EduClass: aplikasi ruang kelas digital berbasis Flutter yang mengambil kemudahan konsep Google Classroom, lalu melengkapinya dengan fitur jadwal harian, presensi GPS otomatis, forum diskusi kelas, serta rekap nilai semester dalam satu aplikasi yang ringan dan mudah digunakan.

---

## 2. Permasalahan Nyata yang Ingin Diselesaikan
1. Informasi Perkuliahan Tercecer: Pengumuman kelas, materi PDF, jadwal pengganti, dan instruksi tugas sering tersebar di berbagai grup pesan instan sehingga mudah tertumpuk dan terlewat.
2. Rawan Terlambat Mengumpulkan Tugas: Mahasiswa sering lupa tenggat waktu (deadline) karena tidak adanya ringkasan status tugas (`Belum Dikumpulkan`, `Sudah Dikumpulkan`, `Terlambat`) yang jelas di satu layar utama.
3. Presensi, Materi, dan Nilai Terpisah-pisah: Mahasiswa harus berpindah platform antara tempat absen, tempat mengunduh materi, ruang diskusi kelas, dan halaman evaluasi nilai.

---

## 3. Gambaran Solusi EduClass
EduClass menyatukan seluruh aktivitas perkuliahan mahasiswa ke dalam satu alur aplikasi yang rapi:
1. Masuk Akun: Mahasiswa login menggunakan akunnya (atau mencoba langsung lewat Mode Demo).
2. Gabung Kelas Pakai Token: Seperti di Google Classroom, mahasiswa cukup memasukkan kode token kelas (misalnya `MOBILE-2026`) untuk masuk ke ruang mata kuliah.
3. Pantau Jadwal & Presensi GPS: Melihat kelas yang berlangsung hari ini sesuai jam HP, lalu melakukan presensi `Hadir` dengan alamat GPS otomatis (atau memilih `Izin`/`Sakit` tanpa perlu mengisi lokasi).
4. Belajar & Berdiskusi: Membaca atau mengunduh file materi dosen ke HP, serta berdiskusi bersama teman sekelas yang bergabung di token kelas yang sama.
5. Kumpul Tugas & Cek Nilai: Mengunggah tugas lewat foto kamera, galeri, atau file dokumen, lalu memantau notifikasi tenggat waktu dan rekap rata-rata nilai per mata kuliah.

---

## 4. Pengguna Sasaran
1. Mahasiswa (Pengguna Utama): Menggunakan aplikasi untuk bergabung ke kelas, memantau jadwal, mencatat presensi GPS, mengunduh materi, berdiskusi di forum kelas, mengumpulkan tugas, serta melihat rekap nilai semester.
2. Dosen / Pengampu (Konteks Ekosistem Kelas): Sebagai penyedia kode token kelas, materi perkuliahan, daftar tugas, serta rincian umpan balik nilai mahasiswa.

---

## 5. Batasan Proyek
1. Aplikasi dibangun menggunakan Flutter dengan pola arsitektur berlapis `Screen - Provider - Repository - Service` agar kode rapi dan mudah dipahami seluruh anggota tim.
2. Terhubung dengan Supabase (Autentikasi, Database PostgreSQL, dan Storage file tugas) serta REST API publik untuk kutipan motivasi harian di beranda.
3. Seluruh kunci rahasia (API Key / URL Supabase) tidak ditulis di dalam kode sumber, melainkan dimuat secara aman melalui konfigurasi `.env.json` yang diabaikan oleh Git (`.gitignore`).
