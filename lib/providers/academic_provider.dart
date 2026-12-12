import 'package:flutter/material.dart';
import '../models/academic_models.dart';
import '../repositories/academic_repository.dart';
import '../services/location_service.dart';
import '../utils/device_time_helper.dart';

/// State provider coordinating schedules, attendance, learning materials, forum, and grades.
class AcademicProvider extends ChangeNotifier {
  final AcademicRepository _repository;

  late List<ClassMaterialModel> _materials;
  late List<ScheduleItemModel> _schedules;
  late List<AttendanceRecordModel> _attendanceRecords;
  late List<ForumPostModel> _forumPosts;
  late List<GradeItemModel> _grades;

  bool _isSyncingMaterials = false;
  bool _isSyncingForum = false;
  bool _isForumCloudConnected = false;
  bool _isFetchingLocation = false;
  String? _forumSyncError;
  String? _locationError;
  DeviceLocationResult? _currentLocation;
  final Set<String> _downloadingMaterialIds = {};

  AcademicProvider({AcademicRepository? repository})
      : _repository = repository ?? AcademicRepository() {
    _materials = List.of(_repository.getInitialMaterials());
    _schedules = List.of(_repository.getInitialSchedules());
    _attendanceRecords = List.of(_repository.getInitialAttendance());
    _forumPosts = List.of(_repository.getInitialForumPosts());
    _grades = List.of(_repository.getInitialGrades());
  }

  List<ClassMaterialModel> get materials => List.unmodifiable(_materials);
  List<ScheduleItemModel> get schedules => List.unmodifiable(_schedules);
  List<AttendanceRecordModel> get attendanceRecords =>
      List.unmodifiable(_attendanceRecords);
  List<ForumPostModel> get forumPosts => List.unmodifiable(_forumPosts);
  List<GradeItemModel> get grades => List.unmodifiable(_grades);

  bool get isSyncingMaterials => _isSyncingMaterials;
  bool get isSyncingForum => _isSyncingForum;
  bool get isForumCloudConnected => _isForumCloudConnected;
  bool get isFetchingLocation => _isFetchingLocation;
  String? get forumSyncError => _forumSyncError;
  String? get locationError => _locationError;
  DeviceLocationResult? get currentLocation => _currentLocation;
  bool isDownloadingMaterial(String id) => _downloadingMaterialIds.contains(id);

  List<ClassMaterialModel> materialsForClass(String classId) =>
      _materials.where((m) => m.classId == classId).toList();

  List<ScheduleItemModel> schedulesForDay(String day, [DateTime? now]) {
    if (day == 'Semua') return _schedules;
    if (day == 'Hari Ini') {
      final today = DeviceTimeHelper.dayName(now);
      return _schedules.where((s) => s.day == today).toList();
    }
    return _schedules.where((s) => s.day == day).toList();
  }

  /// Finds the class ID currently ongoing or next up today according to device time.
  String? suggestedClassIdForNow([DateTime? now]) {
    final local = (now ?? DateTime.now()).toLocal();
    final today = DeviceTimeHelper.dayName(local);
    final todayItems = _schedules.where((s) => s.day == today).toList();
    if (todayItems.isEmpty) return null;

    for (final s in todayItems) {
      final status = DeviceTimeHelper.evaluateScheduleStatus(
        day: s.day,
        startMinutes: s.startMinutes,
        endMinutes: s.endMinutes,
        now: local,
      );
      if (status == 'ongoing' || status == 'upcoming') {
        return s.classId;
      }
    }
    return todayItems.first.classId;
  }

  double get averageScore {
    if (_grades.isEmpty) return 0;
    final total = _grades.fold<double>(0, (sum, g) => sum + g.score);
    return total / _grades.length;
  }

  List<GradeItemModel> gradesForClass(String classId) {
    return _grades.where((g) => g.classId == classId).toList();
  }

  double averageScoreForClass(String classId) {
    final items = gradesForClass(classId);
    if (items.isEmpty) return 0;
    final total = items.fold<double>(0, (sum, g) => sum + g.score);
    return total / items.length;
  }

  static String gradeLetterForScore(double score) {
    if (score >= 85) return 'A';
    if (score >= 80) return 'A-';
    if (score >= 75) return 'B+';
    if (score >= 70) return 'B';
    if (score >= 65) return 'B-';
    if (score >= 60) return 'C+';
    if (score >= 55) return 'C';
    return 'D';
  }

  static String gradePredicateDescription(double score) {
    if (score >= 85) return 'Sangat Baik — Memenuhi seluruh capaian pembelajaran';
    if (score >= 80) return 'Baik Sekali — Capaian pembelajaran tercapai optimal';
    if (score >= 75) return 'Baik — Pemahaman materi dan praktik konsisten';
    if (score >= 70) return 'Cukup Baik — Perlu peningkatan pada evaluasi akhir';
    return 'Perlu Perbaikan — Disarankan konsultasi dengan dosen';
  }

  double get materialCompletionRate {
    if (_materials.isEmpty) return 0;
    final done = _materials.where((m) => m.isCompleted).length;
    return done / _materials.length;
  }

  Future<void> syncMaterials(List<String> classIds) async {
    _isSyncingMaterials = true;
    notifyListeners();
    try {
      final fetched = await _repository.fetchSyncedMaterials(classIds);
      final localStates = {
        for (final m in _materials)
          m.id: (
            completed: m.isCompleted,
            downloaded: m.isDownloaded,
            path: m.localFilePath,
          ),
      };
      _materials = fetched.map((m) {
        final prev = localStates[m.id];
        if (prev == null) return m;
        return m.copyWith(
          isCompleted: prev.completed,
          isDownloaded: prev.downloaded,
          localFilePath: prev.path,
        );
      }).toList();
    } finally {
      _isSyncingMaterials = false;
      notifyListeners();
    }
  }

  Future<String> downloadMaterial(ClassMaterialModel material) async {
    _downloadingMaterialIds.add(material.id);
    notifyListeners();
    try {
      final savedPath = await _repository.downloadMaterialToDevice(material);
      final idx = _materials.indexWhere((m) => m.id == material.id);
      if (idx != -1) {
        _materials[idx] = _materials[idx].copyWith(
          isDownloaded: true,
          localFilePath: savedPath,
        );
      }
      return savedPath;
    } finally {
      _downloadingMaterialIds.remove(material.id);
      notifyListeners();
    }
  }

  void toggleMaterialCompletion(String materialId) {
    final idx = _materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return;
    _materials[idx] = _materials[idx].copyWith(
      isCompleted: !_materials[idx].isCompleted,
    );
    notifyListeners();
  }

  void addPersonalSchedule({
    required String classId,
    required String className,
    required DateTime scheduledDate,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required String room,
    required String topic,
  }) {
    final localDate = scheduledDate.toLocal();
    final day = DeviceTimeHelper.dayName(localDate);
    final startMin = startTime.hour * 60 + startTime.minute;
    final endMin = endTime.hour * 60 + endTime.minute;

    _schedules.insert(
      0,
      ScheduleItemModel(
        id: 'sch-${DateTime.now().millisecondsSinceEpoch}',
        classId: classId,
        className: className,
        day: day,
        timeRange: DeviceTimeHelper.formatTimeRange(startTime, endTime),
        startMinutes: startMin,
        endMinutes: endMin,
        scheduledDate: localDate,
        room: room,
        lecturer: 'Agenda Mahasiswa',
        topic: topic,
        isPersonalAgenda: true,
      ),
    );
    notifyListeners();
  }

  Future<DeviceLocationResult?> detectCurrentLocation() async {
    _isFetchingLocation = true;
    _locationError = null;
    notifyListeners();

    try {
      final result = await _repository.getCurrentDeviceLocation();
      _currentLocation = result;
      return result;
    } catch (e) {
      _currentLocation = null;
      _locationError = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      _isFetchingLocation = false;
      notifyListeners();
    }
  }

  Future<bool> openDeviceLocationSettings() =>
      _repository.openDeviceLocationSettings();

  Future<bool> openDeviceAppSettings() => _repository.openDeviceAppSettings();

  void submitAttendance({
    required String classId,
    required String className,
    required String status,
    required String note,
    required String locationLabel,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    DateTime? recordedAt,
  }) {
    _attendanceRecords.insert(
      0,
      AttendanceRecordModel(
        id: 'att-${DateTime.now().millisecondsSinceEpoch}',
        classId: classId,
        className: className,
        status: status,
        note: note,
        locationLabel: locationLabel,
        latitude: latitude,
        longitude: longitude,
        accuracyMeters: accuracyMeters,
        timestamp: (recordedAt ?? DateTime.now()).toLocal(),
      ),
    );
    notifyListeners();
  }

  /// Syncs forum discussions from Supabase for classes whose token the user joined.
  Future<void> syncForumPosts({
    required List<String> classCodes,
    bool silent = false,
  }) async {
    if (classCodes.isEmpty) {
      _forumSyncError = null;
      _isForumCloudConnected = _repository.hasActiveSupabaseSession;
      notifyListeners();
      return;
    }

    if (!_repository.hasActiveSupabaseSession) {
      _isForumCloudConnected = false;
      _forumSyncError = null;
      notifyListeners();
      return;
    }

    if (!silent) {
      _isSyncingForum = true;
      notifyListeners();
    }

    try {
      final cloudPosts = await _repository.fetchSyncedForumPosts(classCodes);
      _forumPosts = cloudPosts;
      _isForumCloudConnected = true;
      _forumSyncError = null;
    } catch (e) {
      _isForumCloudConnected = false;
      _forumSyncError = _friendlyForumError(e.toString());
      debugPrint('syncForumPosts error: $e');
    } finally {
      _isSyncingForum = false;
      notifyListeners();
    }
  }

  Future<bool> addForumPost({
    required String classId,
    required String classCode,
    required String className,
    required String authorName,
    required String title,
    required String content,
  }) async {
    if (_repository.hasActiveSupabaseSession) {
      try {
        final created = await _repository.createSyncedForumPost(
          classId: classId,
          classCode: classCode,
          className: className,
          authorName: authorName,
          title: title,
          content: content,
        );
        _forumPosts.insert(0, created);
        _isForumCloudConnected = true;
        _forumSyncError = null;
        notifyListeners();
        return true;
      } catch (e) {
        _forumSyncError = _friendlyForumError(e.toString());
        notifyListeners();
        return false;
      }
    }

    _forumPosts.insert(
      0,
      ForumPostModel(
        id: 'frm-${DateTime.now().millisecondsSinceEpoch}',
        classId: classId,
        classCode: classCode.trim().toUpperCase(),
        className: className,
        authorName: authorName,
        title: title,
        content: content,
        timeLabel: 'Baru saja',
        createdAt: DateTime.now(),
        replies: const [],
      ),
    );
    notifyListeners();
    return true;
  }

  Future<bool> addForumReply({
    required String postId,
    required String authorName,
    required String message,
  }) async {
    final idx = _forumPosts.indexWhere((p) => p.id == postId);
    if (idx == -1) return false;
    final current = _forumPosts[idx];

    if (_repository.hasActiveSupabaseSession) {
      try {
        final createdReply = await _repository.createSyncedForumReply(
          postId: postId,
          authorName: authorName,
          message: message,
        );
        _forumPosts[idx] = current.copyWith(
          replies: [...current.replies, createdReply],
        );
        _isForumCloudConnected = true;
        _forumSyncError = null;
        notifyListeners();
        return true;
      } catch (e) {
        _forumSyncError = _friendlyForumError(e.toString());
        notifyListeners();
        return false;
      }
    }

    final updatedReplies = [
      ...current.replies,
      ForumReplyModel(
        id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
        authorName: authorName,
        message: message,
        timeLabel: 'Baru saja',
        createdAt: DateTime.now(),
      ),
    ];
    _forumPosts[idx] = current.copyWith(replies: updatedReplies);
    notifyListeners();
    return true;
  }

  String _friendlyForumError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('42p01') ||
        lower.contains('does not exist') ||
        lower.contains('could not find the table')) {
      return 'Tabel forum_posts / forum_replies belum dibuat di Supabase.';
    }
    return 'Gagal sinkronisasi forum ke Supabase: $raw';
  }
}
