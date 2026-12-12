# AGENTS.md — Aturan Kerja Agen AI Proyek EduClass (UAS Mobile)

Dokumen ini menjadi pedoman bersama bagi seluruh anggota kelompok dan asisten AI agar arsitektur, gaya kode, keamanan, dan pencatatan kontribusi tetap seragam.

## 1. Arsitektur & Standar Kode
- Gunakan pola berlapis **Screen - Provider - Repository - Service**:
  - `lib/screens/`: hanya UI, validasi form, loading/empty/error state, dan pemanggilan Provider.
  - `lib/providers/`: state management dengan `ChangeNotifier`, tanpa memanggil HTTP/Supabase langsung.
  - `lib/repositories/` & `lib/services/`: akses data Supabase, REST API, atau penyimpanan lokal.
  - `lib/models/`: definisi data model dan `fromJson`/`toJson`.
- Dilarang melakukan *one-shot prompt* untuk membuat seluruh aplikasi sekaligus; kerjakan bertahap sesuai ID task di `docs/TASKS.md`.
- Setiap anggota wajib memeriksa dan menjalankan kode di HP/emulator serta memahami kode sebelum `commit`.

## 2. Keamanan Kredensial
- Dilarang menuliskan `SUPABASE_URL`, `anonKey`, token, atau password secara *hardcoded* di dalam file yang di-commit ke GitHub.
- Gunakan `--dart-define-from-file=.env.json` dengan `.env.json` berada di `.gitignore`, dan `.env.json.example` sebagai template.

## Aturan Wajib Pencatatan AI-Log (Otomatis oleh Agen)
Setiap kali selesai mengerjakan satu task, fitur, atau perbaikan bug:
1. Agen WAJIB otomatis menambahkan catatan baru (append, jangan hapus catatan lama) ke berkas `docs/ai-log/<NIM_atau_Nama>.md`.
2. Isi setiap catatan wajib singkat dan memuat:
   - Tanggal & ID Task (misal: 2026-12-10 | T03 - Form Laporan)
   - Prompt Asli: (salin persis perintah pengguna apa adanya, jangan diubah)
   - Tindakan Agen: (maks. 4 baris: ringkasan solusi & daftar file yang diubah)
   - Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]
3. Dilarang menulis API key, token, atau password ke dalam ai-log.
