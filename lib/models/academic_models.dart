/// Data models for academic modules (materials, schedule, attendance, forum, grades).
class ClassMaterialModel {
  final String id;
  final String classId;
  final String className;
  final String title;
  final String summary;
  final String weekLabel;
  final String fileType;
  final String durationOrPages;
  final String? fileUrl;
  final String? fileName;
  final String? contentBody;
  final String? localFilePath;
  final bool isCompleted;
  final bool isDownloaded;

  const ClassMaterialModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.title,
    required this.summary,
    required this.weekLabel,
    required this.fileType,
    required this.durationOrPages,
    this.fileUrl,
    this.fileName,
    this.contentBody,
    this.localFilePath,
    this.isCompleted = false,
    this.isDownloaded = false,
  });

  factory ClassMaterialModel.fromJson(Map<String, dynamic> json) {
    return ClassMaterialModel(
      id: json['id']?.toString() ??
          'mat-${DateTime.now().millisecondsSinceEpoch}',
      classId: json['class_id']?.toString() ?? 'cls-mob-2026',
      className: json['class_name']?.toString() ?? 'Mata Kuliah',
      title: json['title']?.toString() ?? 'Materi Perkuliahan',
      summary: json['summary']?.toString() ?? '',
      weekLabel: json['week_label']?.toString() ?? 'Materi',
      fileType: json['file_type']?.toString() ?? 'Dokumen',
      durationOrPages: json['duration_or_pages']?.toString() ?? '-',
      fileUrl: json['file_url']?.toString(),
      fileName: json['file_name']?.toString(),
      contentBody: json['content_body']?.toString(),
    );
  }

  ClassMaterialModel copyWith({
    bool? isCompleted,
    bool? isDownloaded,
    String? localFilePath,
  }) {
    return ClassMaterialModel(
      id: id,
      classId: classId,
      className: className,
      title: title,
      summary: summary,
      weekLabel: weekLabel,
      fileType: fileType,
      durationOrPages: durationOrPages,
      fileUrl: fileUrl,
      fileName: fileName,
      contentBody: contentBody,
      localFilePath: localFilePath ?? this.localFilePath,
      isCompleted: isCompleted ?? this.isCompleted,
      isDownloaded: isDownloaded ?? this.isDownloaded,
    );
  }
}

class ScheduleItemModel {
  final String id;
  final String classId;
  final String className;
  final String day;
  final String timeRange;
  final int startMinutes;
  final int endMinutes;
  final DateTime? scheduledDate;
  final String room;
  final String lecturer;
  final String topic;
  final bool isPersonalAgenda;

  const ScheduleItemModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.day,
    required this.timeRange,
    required this.startMinutes,
    required this.endMinutes,
    this.scheduledDate,
    required this.room,
    required this.lecturer,
    required this.topic,
    this.isPersonalAgenda = false,
  });
}

class AttendanceRecordModel {
  final String id;
  final String classId;
  final String className;
  final String status; // Hadir, Izin, Sakit
  final String note;
  final String locationLabel;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final DateTime timestamp;

  const AttendanceRecordModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.status,
    required this.note,
    required this.locationLabel,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    required this.timestamp,
  });
}

class ForumReplyModel {
  final String id;
  final String? authorId;
  final String authorName;
  final String message;
  final String timeLabel;
  final DateTime? createdAt;

  const ForumReplyModel({
    required this.id,
    this.authorId,
    required this.authorName,
    required this.message,
    required this.timeLabel,
    this.createdAt,
  });

  factory ForumReplyModel.fromJson(Map<String, dynamic> json) {
    final parsed = DateTime.tryParse(json['created_at']?.toString() ?? '');
    return ForumReplyModel(
      id: json['id']?.toString() ?? '',
      authorId: json['author_id']?.toString(),
      authorName: json['author_name']?.toString() ?? 'Mahasiswa',
      message: json['message']?.toString() ?? '',
      timeLabel: _formatRelativeLabel(parsed),
      createdAt: parsed,
    );
  }
}

class ForumPostModel {
  final String id;
  final String classId;
  final String classCode;
  final String className;
  final String? authorId;
  final String authorName;
  final String title;
  final String content;
  final String timeLabel;
  final DateTime? createdAt;
  final List<ForumReplyModel> replies;

  const ForumPostModel({
    required this.id,
    required this.classId,
    this.classCode = '',
    required this.className,
    this.authorId,
    required this.authorName,
    required this.title,
    required this.content,
    required this.timeLabel,
    this.createdAt,
    this.replies = const [],
  });

  factory ForumPostModel.fromJson(
    Map<String, dynamic> json,
    List<ForumReplyModel> replies,
  ) {
    final parsed = DateTime.tryParse(json['created_at']?.toString() ?? '');
    return ForumPostModel(
      id: json['id']?.toString() ?? '',
      classId: json['class_id']?.toString() ?? '',
      classCode: json['class_code']?.toString() ?? '',
      className: json['class_name']?.toString() ?? 'Kelas',
      authorId: json['author_id']?.toString(),
      authorName: json['author_name']?.toString() ?? 'Mahasiswa',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      timeLabel: _formatRelativeLabel(parsed),
      createdAt: parsed,
      replies: replies,
    );
  }

  ForumPostModel copyWith({List<ForumReplyModel>? replies}) {
    return ForumPostModel(
      id: id,
      classId: classId,
      classCode: classCode,
      className: className,
      authorId: authorId,
      authorName: authorName,
      title: title,
      content: content,
      timeLabel: timeLabel,
      createdAt: createdAt,
      replies: replies ?? this.replies,
    );
  }
}

String _formatRelativeLabel(DateTime? dt) {
  if (dt == null) return 'Baru saja';
  final local = dt.toLocal();
  final diff = DateTime.now().difference(local);
  if (diff.inSeconds < 60) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  final h = local.hour.toString().padLeft(2, '0');
  final m = local.minute.toString().padLeft(2, '0');
  return '${local.day}/${local.month} • $h:$m';
}

class GradeItemModel {
  final String id;
  final String classId;
  final String className;
  final String assessmentTitle;
  final String category; // Tugas, Kuis, Proyek
  final double score;
  final double maxScore;
  final String feedback;

  const GradeItemModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.assessmentTitle,
    required this.category,
    required this.score,
    this.maxScore = 100,
    required this.feedback,
  });
}
