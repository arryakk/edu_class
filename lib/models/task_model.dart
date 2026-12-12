import 'dart:typed_data';

class TaskModel {
  final String id;
  final String classId;
  final String className;
  final String title;
  final String description;
  final String deadline; // Text deadline (e.g. '18 Oktober 2026, 23:59 WIB')
  final DateTime deadlineDateTime; // DateTime untuk pengecekan overdue akurat
  final String instruction;
  bool isSubmitted;
  String? submittedAt;
  String? fileName;
  String? fileType; // 'image' atau 'document'
  String? fileUrl;
  Uint8List? localPreviewBytes;

  TaskModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.title,
    required this.description,
    required this.deadline,
    required this.deadlineDateTime,
    required this.instruction,
    this.isSubmitted = false,
    this.submittedAt,
    this.fileName,
    this.fileType,
    this.fileUrl,
    this.localPreviewBytes,
  });

  /// Pengecekan status Overdue:
  /// Jika waktu saat ini telah melewati batas deadline dan belum dikumpulkan
  bool get isOverdue {
    if (isSubmitted) return false;
    return DateTime.now().isAfter(deadlineDateTime);
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDeadline;
    if (json['deadline_date'] != null) {
      parsedDeadline = DateTime.tryParse(json['deadline_date'].toString()) ??
          DateTime.now().add(const Duration(days: 3));
    } else {
      parsedDeadline = DateTime.now().add(const Duration(days: 3));
    }

    return TaskModel(
      id: json['id']?.toString() ?? 'task-${DateTime.now().millisecondsSinceEpoch}',
      classId: json['class_id']?.toString() ?? 'cls-mob-2026',
      className: json['class_name']?.toString() ?? 'Pemrograman Mobile',
      title: json['title']?.toString() ?? 'Tugas Perkuliahan',
      description: json['description']?.toString() ?? '',
      deadline: json['deadline']?.toString() ?? '24 Oktober 2026, 23:59 WIB',
      deadlineDateTime: parsedDeadline,
      instruction: json['instruction']?.toString() ?? 'Kumpulkan berkas tugas sesuai arahan dosen.',
      isSubmitted: json['is_submitted'] == true,
      submittedAt: json['submitted_at']?.toString(),
      fileName: json['file_name']?.toString(),
      fileType: json['file_type']?.toString(),
      fileUrl: json['file_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'class_id': classId,
      'class_name': className,
      'title': title,
      'description': description,
      'deadline': deadline,
      'deadline_date': deadlineDateTime.toIso8601String(),
      'instruction': instruction,
      'is_submitted': isSubmitted,
      'submitted_at': submittedAt,
      'file_name': fileName,
      'file_type': fileType,
      'file_url': fileUrl,
    };
  }

  static List<TaskModel> defaultTasks = [
    TaskModel(
      id: 'tugas-1',
      classId: 'cls-mob-2026',
      className: 'Pemrograman Mobile - TI 2026',
      title: 'Tugas 1: Project UTS Pemrograman Mobile Flutter',
      description: 'Implementasi Navigation Drawer, CRUD Supabase, dan Native Camera.',
      deadline: '30 Oktober 2026, 23:59 WIB',
      deadlineDateTime: DateTime.now().add(const Duration(days: 4)),
      instruction:
          'Unggah tangkapan layar emulator/device saat aplikasi berjalan dengan Navigation Drawer dan integrasi Supabase. Lampirkan foto kamera atau dokumen file laporan.',
      isSubmitted: false,
    ),
    TaskModel(
      id: 'tugas-2',
      classId: 'cls-mob-2026',
      className: 'Pemrograman Mobile - TI 2026',
      title: 'Tugas 2: Laporan Praktikum Git Branching & Merge',
      description: 'Laporan praktikum Git branching, pull request & merge tim.',
      deadline: '12 Oktober 2026, 17:00 WIB',
      // Menggunakan waktu lampau untuk mendemonstrasikan status terselesaikan/riwayat
      deadlineDateTime: DateTime.now().subtract(const Duration(days: 10)),
      instruction:
          'Unggah file laporan PDF atau bukti commit repositori GitHub Anda ke Supabase.',
      isSubmitted: true,
      submittedAt: '11 Okt 2026, 14:30 WIB',
      fileName: 'Laporan_Praktikum_Git_Branching.pdf',
      fileType: 'document',
      fileUrl: 'https://supabase-storage-placeholder.co/assignments/Laporan_Git.pdf',
    ),
    TaskModel(
      id: 'tugas-3',
      classId: 'cls-mob-2026',
      className: 'Pemrograman Mobile - TI 2026',
      title: 'Tugas 3: Kuis Arsitektur State Management & Provider',
      description: 'Kuis mingguan konsep Provider, Repositories, & Clean Architecture.',
      deadline: '10 Oktober 2026, 23:59 WIB',
      // Tugas overdue lampau belum dikumpulkan untuk testing tombol disabled
      deadlineDateTime: DateTime.now().subtract(const Duration(days: 2)),
      instruction:
          'Kuis evaluasi pemahaman arsitektur aplikasi mobile. Deadline telah terlewati.',
      isSubmitted: false,
    ),
  ];
}
