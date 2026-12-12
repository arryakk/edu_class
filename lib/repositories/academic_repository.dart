import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/academic_models.dart';
import '../services/location_service.dart';
import '../services/supabase_service.dart';
import '../utils/device_time_helper.dart';

/// Repository supplying initial academic records, device GPS, file downloads, and Supabase forum sync.
class AcademicRepository {
  final SupabaseService _supabaseService;
  final LocationService _locationService;

  AcademicRepository({
    SupabaseService? supabaseService,
    LocationService? locationService,
  })  : _supabaseService = supabaseService ?? SupabaseService(),
        _locationService = locationService ?? LocationService();

  bool get hasActiveSupabaseSession => _supabaseService.currentUser != null;

  Future<DeviceLocationResult> getCurrentDeviceLocation() =>
      _locationService.getCurrentDeviceLocation();

  Future<bool> openDeviceLocationSettings() =>
      _locationService.openLocationSettings();

  Future<bool> openDeviceAppSettings() => _locationService.openAppSettings();

  List<ClassMaterialModel> getInitialMaterials() {
    return const [
      ClassMaterialModel(
        id: 'mat-1',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        title: 'Pertemuan 1-4: Flutter Layout, Widget Tree & Responsive UI',
        summary:
            'Pembahasan struktur widget tree, Stateless vs StatefulWidget, LayoutBuilder, serta adaptasi tampilan mobile dan tablet.',
        weekLabel: 'Minggu 1 - 4',
        fileType: 'PDF Slide',
        durationOrPages: '28 Halaman',
        fileName: 'Modul_01_Flutter_Responsive_UI.txt',
        contentBody:
            '1. Konsep Widget Tree & BuildContext\n'
            'Setiap elemen UI di Flutter adalah Widget yang tersusun membentuk pohon widget.\n\n'
            '2. Responsive Layout\n'
            '- Gunakan MediaQuery atau LayoutBuilder untuk menyesuaikan breakpoint (< 768px memakai BottomNavigationBar & Drawer, >= 768px memakai NavigationRail).\n'
            '- Hindari ukuran lebar tetap yang menyebabkan RenderFlex overflow pada layar HP kecil.\n\n'
            '3. Tugas Praktik\n'
            'Pastikan seluruh halaman dapat digulir (scrollable) dengan baik pada perangkat Android.',
        isCompleted: true,
      ),
      ClassMaterialModel(
        id: 'mat-2',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        title: 'Pertemuan 5-8: State Management Provider & Repository Pattern',
        summary:
            'Pemisahan layer Screen, Provider, dan Repository untuk menjaga kode modular, mudah diuji, dan konsisten dalam tim.',
        weekLabel: 'Minggu 5 - 8',
        fileType: 'Modul Praktikum',
        durationOrPages: '22 Halaman',
        fileName: 'Modul_02_Provider_Repository_Pattern.txt',
        contentBody:
            '1. Screen Layer\n'
            'Hanya menangani tampilan UI, validasi form, loading/empty/error state, serta memanggil method Provider.\n\n'
            '2. Provider Layer (ChangeNotifier)\n'
            'Menyimpan state aplikasi dan memanggil notifyListeners() setiap terjadi perubahan data.\n\n'
            '3. Repository & Service Layer\n'
            'Mengabstraksi komunikasi ke Supabase, REST API, maupun penyimpanan lokal perangkat.',
        isCompleted: false,
      ),
      ClassMaterialModel(
        id: 'mat-3',
        classId: 'cls-basdat-2026',
        className: 'Basis Data Lanjut',
        title: 'Normalisasi Skema, Indexing & Row Level Security Supabase',
        summary:
            'Penerapan relasi tabel PostgreSQL, indexing untuk query cepat, dan kebijakan Row Level Security (RLS).',
        weekLabel: 'Minggu 6',
        fileType: 'PDF Ringkasan',
        durationOrPages: '19 Halaman',
        fileName: 'Modul_03_Supabase_RLS_Indexing.txt',
        contentBody:
            '1. Normalisasi Relasional (1NF - BCNF)\n'
            'Pisahkan entitas kelas, anggota kelas, tugas, dan forum diskusi dengan foreign key yang konsisten.\n\n'
            '2. Row Level Security (RLS)\n'
            'Gunakan policy berbasis auth.uid() untuk tabel pribadi dan policy terverifikasi anggota kelas untuk forum diskusi.',
        isCompleted: false,
      ),
      ClassMaterialModel(
        id: 'mat-4',
        classId: 'cls-jarkom-2026',
        className: 'Jaringan Komputer & Cloud',
        title: 'REST API, HTTPS/TLS & Autentikasi Token JWT',
        summary:
            'Cara kerja request-response HTTP/HTTPS, validasi sertifikat TLS, serta pengelolaan token JWT pada aplikasi mobile.',
        weekLabel: 'Minggu 7',
        fileType: 'Materi Catatan',
        durationOrPages: '15 Menit',
        fileName: 'Modul_04_REST_API_JWT.txt',
        contentBody:
            '1. Siklus Request & Response HTTPS\n'
            'Pastikan izin INTERNET terpasang pada AndroidManifest.xml.\n\n'
            '2. Keamanan Token\n'
            'Jangan pernah menyimpan API key/secret langsung di repositori kode sumber.',
        isCompleted: true,
      ),
    ];
  }

  Future<List<ClassMaterialModel>> fetchSyncedMaterials(
    List<String> classIds,
  ) async {
    final base = getInitialMaterials();
    try {
      final rows = await _supabaseService.fetchMaterials(classIds);
      if (rows.isEmpty) return base;
      final remote = rows.map(ClassMaterialModel.fromJson).toList();
      final remoteIds = remote.map((m) => m.id).toSet();
      return [
        ...remote,
        ...base.where((m) => !remoteIds.contains(m.id)),
      ];
    } catch (_) {
      return base;
    }
  }

  /// Downloads lecturer material file from [material.fileUrl] if present,
  /// or saves the readable module document locally on the device.
  Future<String> downloadMaterialToDevice(ClassMaterialModel material) async {
    final safeName = (material.fileName?.trim().isNotEmpty == true
            ? material.fileName!
            : '${material.id}_${material.title}')
        .replaceAll(RegExp(r'[^\w\.\-]+'), '_');

    Uint8List bytes;
    if (material.fileUrl != null &&
        material.fileUrl!.trim().startsWith('http')) {
      final response = await http
          .get(Uri.parse(material.fileUrl!.trim()))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Gagal mengunduh file (HTTP ${response.statusCode}).');
      }
      bytes = response.bodyBytes;
    } else {
      final text = '${material.title}\n'
          'Mata Kuliah: ${material.className} (${material.weekLabel})\n'
          'Tipe: ${material.fileType}\n'
          '====================================================\n\n'
          'Ringkasan:\n${material.summary}\n\n'
          'Isi Materi:\n${material.contentBody ?? material.summary}\n';
      bytes = Uint8List.fromList(text.codeUnits);
    }

    if (kIsWeb) {
      return 'web://$safeName';
    }

    Directory? targetDir;
    if (Platform.isAndroid) {
      targetDir = await getExternalStorageDirectory();
    }
    targetDir ??= await getApplicationDocumentsDirectory();

    final materialsDir = Directory('${targetDir.path}/educlass_materi');
    if (!await materialsDir.exists()) {
      await materialsDir.create(recursive: true);
    }
    final file = File('${materialsDir.path}/$safeName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<List<ForumPostModel>> fetchSyncedForumPosts(
    List<String> classCodes,
  ) async {
    final rows = await _supabaseService.fetchForumPosts(classCodes);
    return rows.map((row) {
      final rawReplies = (row['replies'] as List?) ?? const [];
      final replies = rawReplies
          .map((r) => ForumReplyModel.fromJson(Map<String, dynamic>.from(r)))
          .toList();
      return ForumPostModel.fromJson(row, replies);
    }).toList();
  }

  Future<ForumPostModel> createSyncedForumPost({
    required String classId,
    required String classCode,
    required String className,
    required String authorName,
    required String title,
    required String content,
  }) async {
    final row = await _supabaseService.createForumPost(
      classId: classId,
      classCode: classCode,
      className: className,
      authorName: authorName,
      title: title,
      content: content,
    );
    return ForumPostModel.fromJson(row, const []);
  }

  Future<ForumReplyModel> createSyncedForumReply({
    required String postId,
    required String authorName,
    required String message,
  }) async {
    final row = await _supabaseService.createForumReply(
      postId: postId,
      authorName: authorName,
      message: message,
    );
    return ForumReplyModel.fromJson(row);
  }

  List<ScheduleItemModel> getInitialSchedules() {
    final tz = DeviceTimeHelper.timeZoneLabel();
    return [
      ScheduleItemModel(
        id: 'sch-1',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        day: 'Senin',
        timeRange: '08:00 - 10:30 $tz',
        startMinutes: 8 * 60,
        endMinutes: 10 * 60 + 30,
        room: 'Lab Komputer 03',
        lecturer: 'Dr. Ir. Hendra Wijaya, M.T.',
        topic: 'Integrasi Kamera, Storage & Deployment APK',
      ),
      ScheduleItemModel(
        id: 'sch-2',
        classId: 'cls-basdat-2026',
        className: 'Basis Data Lanjut',
        day: 'Selasa',
        timeRange: '10:30 - 12:10 $tz',
        startMinutes: 10 * 60 + 30,
        endMinutes: 12 * 60 + 10,
        room: 'Lab Database 02',
        lecturer: 'Siti Rahmawati, S.Kom., M.Cs.',
        topic: 'Query Optimasi & Trigger PostgreSQL',
      ),
      ScheduleItemModel(
        id: 'sch-3',
        classId: 'cls-jarkom-2026',
        className: 'Jaringan Komputer & Cloud',
        day: 'Rabu',
        timeRange: '13:00 - 15:30 $tz',
        startMinutes: 13 * 60,
        endMinutes: 15 * 60 + 30,
        room: 'Lab Jaringan 01',
        lecturer: 'Ahmad Fauzi, M.Kom.',
        topic: 'Cloud Deployment & Keamanan API',
      ),
      ScheduleItemModel(
        id: 'sch-4',
        classId: 'cls-ai-2026',
        className: 'Kecerdasan Buatan & ML',
        day: 'Kamis',
        timeRange: '09:00 - 11:30 $tz',
        startMinutes: 9 * 60,
        endMinutes: 11 * 60 + 30,
        room: 'Lab Riset AI 04',
        lecturer: 'Prof. Budi Santoso, Ph.D.',
        topic: 'Evaluasi Model Klasifikasi & Prediksi',
      ),
      ScheduleItemModel(
        id: 'sch-5',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        day: 'Jumat',
        timeRange: '14:00 - 16:00 $tz',
        startMinutes: 14 * 60,
        endMinutes: 16 * 60,
        room: 'Lab Komputer 03',
        lecturer: 'Dr. Ir. Hendra Wijaya, M.T.',
        topic: 'Asistensi Proyek UAS & Review Kode Tim',
      ),
    ];
  }

  List<AttendanceRecordModel> getInitialAttendance() {
    return [
      AttendanceRecordModel(
        id: 'att-1',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        status: 'Hadir',
        note: 'Mengikuti praktikum Flutter & Supabase di laboratorium.',
        locationLabel: 'Kampus Jinengdalem • Lab Komputer 03',
        timestamp: DateTime.now().subtract(const Duration(days: 3, hours: 2)),
      ),
      AttendanceRecordModel(
        id: 'att-2',
        classId: 'cls-basdat-2026',
        className: 'Basis Data Lanjut',
        status: 'Hadir',
        note: 'Praktikum perancangan ERD dan relasi tabel.',
        locationLabel: 'Kampus Jinengdalem • Lab Database 02',
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
      ),
    ];
  }

  List<ForumPostModel> getInitialForumPosts() {
    return const [
      ForumPostModel(
        id: 'frm-1',
        classId: 'cls-mob-2026',
        classCode: 'MOBILE-2026',
        className: 'Pemrograman Mobile - TI 2026',
        authorName: 'I Putu Arya Dipta Yudistira',
        title: 'Cara konfigurasi env.json agar API key tidak masuk GitHub',
        content:
            'Teman-teman, pastikan file assets/config/env.json sudah masuk ke .gitignore sebelum commit agar kredensial Supabase aman.',
        timeLabel: '2 jam lalu',
        replies: [
          ForumReplyModel(
            id: 'rep-1',
            authorName: 'Dosen Pengampu',
            message:
                'Benar sekali. Gunakan env.example.json sebagai template untuk anggota kelompok lain.',
            timeLabel: '1 jam lalu',
          ),
        ],
      ),
      ForumPostModel(
        id: 'frm-2',
        classId: 'cls-basdat-2026',
        classCode: 'BASDAT-2026',
        className: 'Basis Data Lanjut',
        authorName: 'Mahasiswa TI-2026',
        title: 'Diskusi struktur tabel forum_posts & forum_replies',
        content:
            'Pastikan kolom class_code diindeks agar mahasiswa dengan token kelas yang sama dapat berdiskusi lintas perangkat.',
        timeLabel: 'Kemarin',
        replies: [],
      ),
    ];
  }

  List<GradeItemModel> getInitialGrades() {
    return const [
      // 1. Pemrograman Mobile - TI 2026
      GradeItemModel(
        id: 'grd-1',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        assessmentTitle: 'Tugas 1: Navigation Drawer & Supabase CRUD',
        category: 'Tugas',
        score: 92,
        feedback:
            'Implementasi navigasi responsif, validasi form, dan integrasi kamera berjalan baik.',
      ),
      GradeItemModel(
        id: 'grd-2',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        assessmentTitle: 'Kuis 1: State Management Provider & Repository',
        category: 'Kuis',
        score: 86,
        feedback:
            'Pemahaman pemisahan layer Screen, Provider, dan Repository sudah kuat.',
      ),
      GradeItemModel(
        id: 'grd-3',
        classId: 'cls-mob-2026',
        className: 'Pemrograman Mobile - TI 2026',
        assessmentTitle: 'Proyek Evaluasi Tengah Semester (UTS)',
        category: 'Proyek',
        score: 90,
        feedback:
            'Antarmuka Material 3 rapi, mendukung mode terang/gelap serta tablet.',
      ),

      // 2. Basis Data Lanjut
      GradeItemModel(
        id: 'grd-4',
        classId: 'cls-basdat-2026',
        className: 'Basis Data Lanjut',
        assessmentTitle: 'Tugas 1: Perancangan ERD & Normalisasi 1NF-BCNF',
        category: 'Tugas',
        score: 88,
        feedback:
            'Relasi antar tabel dan penghapusan dependensi transitif sudah tepat.',
      ),
      GradeItemModel(
        id: 'grd-5',
        classId: 'cls-basdat-2026',
        className: 'Basis Data Lanjut',
        assessmentTitle: 'Kuis 1: Indexing & Optimasi Query SQL',
        category: 'Kuis',
        score: 84,
        feedback:
            'Penggunaan composite index sudah sesuai; perhatikan analisis EXPLAIN ANALYZE.',
      ),
      GradeItemModel(
        id: 'grd-6',
        classId: 'cls-basdat-2026',
        className: 'Basis Data Lanjut',
        assessmentTitle: 'Proyek Skema PostgreSQL & RLS Supabase',
        category: 'Proyek',
        score: 89,
        feedback:
            'Kebijakan Row Level Security berbasis auth.uid() berjalan aman.',
      ),

      // 3. Jaringan Komputer & Cloud
      GradeItemModel(
        id: 'grd-7',
        classId: 'cls-jarkom-2026',
        className: 'Jaringan Komputer & Cloud',
        assessmentTitle: 'Tugas 1: Praktikum Subnetting & Routing TCP/IP',
        category: 'Tugas',
        score: 90,
        feedback:
            'Topologi jaringan dan perhitungan tabel routing terverifikasi benar.',
      ),
      GradeItemModel(
        id: 'grd-8',
        classId: 'cls-jarkom-2026',
        className: 'Jaringan Komputer & Cloud',
        assessmentTitle: 'Kuis 1: Protokol HTTPS, TLS & JWT Auth',
        category: 'Kuis',
        score: 82,
        feedback:
            'Konsep handshake TLS baik; perdalam alur refresh token OAuth.',
      ),
      GradeItemModel(
        id: 'grd-9',
        classId: 'cls-jarkom-2026',
        className: 'Jaringan Komputer & Cloud',
        assessmentTitle: 'Proyek Mini: Deployment REST API Cloud',
        category: 'Proyek',
        score: 86,
        feedback:
            'Endpoint API stabil dengan kode status HTTP dan timeout yang tepat.',
      ),

      // 4. Kecerdasan Buatan & ML
      GradeItemModel(
        id: 'grd-10',
        classId: 'cls-ai-2026',
        className: 'Kecerdasan Buatan & ML',
        assessmentTitle: 'Tugas 1: Preprocessing Data & Ekstraksi Fitur',
        category: 'Tugas',
        score: 87,
        feedback:
            'Pembersihan data hilang dan normalisasi fitur dilakukan dengan konsisten.',
      ),
      GradeItemModel(
        id: 'grd-11',
        classId: 'cls-ai-2026',
        className: 'Kecerdasan Buatan & ML',
        assessmentTitle: 'Kuis 1: Algoritma Pencarian & Klasifikasi',
        category: 'Kuis',
        score: 81,
        feedback:
            'Pemahaman confusion matrix baik; tingkatkan ketelitian pada F1-score.',
      ),
      GradeItemModel(
        id: 'grd-12',
        classId: 'cls-ai-2026',
        className: 'Kecerdasan Buatan & ML',
        assessmentTitle: 'Proyek Klasifikasi Prediktif Sederhana',
        category: 'Proyek',
        score: 89,
        feedback:
            'Akurasi model validasi silang mencapai target dan terdokumentasi rapi.',
      ),
    ];
  }
}
