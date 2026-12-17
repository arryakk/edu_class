import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository;

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  TaskProvider({TaskRepository? repository})
      : _repository = repository ?? TaskRepository() {
    _initTasks();
  }

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<TaskModel> get pendingTasks =>
      _tasks.where((t) => !t.isSubmitted && !t.isOverdue).toList();

  List<TaskModel> get submittedTasks =>
      _tasks.where((t) => t.isSubmitted).toList();

  List<TaskModel> get overdueTasks =>
      _tasks.where((t) => t.isOverdue).toList();

  void _initTasks() {
    _tasks = _repository.getInitialTasks();
  }

  /// Sinkronkan daftar tugas agar hanya menampilkan tugas dari kelas yang diikuti user.
  void syncTasksWithJoinedClasses(List<ClassModel> joinedClasses) {
    if (joinedClasses.isEmpty) {
      _tasks = [];
      notifyListeners();
      return;
    }

    final joinedIds = joinedClasses.map((c) => c.id).toSet();
    final existingById = {for (final t in _tasks) t.id: t};
    final synced = <TaskModel>[];

    for (final cls in joinedClasses) {
      final generated =
          _repository.generateTasksForClass(cls.id, cls.name, cls.code);
      for (final task in generated) {
        final existing = existingById[task.id];
        synced.add(existing ?? task);
      }
    }

    // Pertahankan tugas kustom lain yang classId-nya masih diikuti
    for (final t in _tasks) {
      if (joinedIds.contains(t.classId) && !synced.any((s) => s.id == t.id)) {
        synced.add(t);
      }
    }

    _tasks = synced;
    notifyListeners();
  }

  void clearTasks() {
    _tasks = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> syncSubmissions(String userId) async {
    if (_tasks.isEmpty) {
      notifyListeners();
      return;
    }
    try {
      await _repository.syncSubmissionsFromSupabase(userId, _tasks);
      notifyListeners();
    } catch (e) {
      debugPrint('TaskProvider syncSubmissions notice: $e');
    }
  }

  void addTasksForNewClass(String classId, String className, String classCode) {
    final newTasks =
        _repository.generateTasksForClass(classId, className, classCode);
    for (final task in newTasks) {
      if (!_tasks.any((t) => t.id == task.id)) {
        _tasks.add(task);
      }
    }
    notifyListeners();
  }

  /// Submit or Re-submit task with binary upload to Supabase Storage and DB record
  Future<bool> submitTask({
    required String userId,
    required TaskModel task,
    required String fileName,
    required String fileType,
    required Uint8List bytes,
    required bool isUpdate,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final idx = _tasks.indexWhere((t) => t.id == task.id);
    final targetTask = idx != -1 ? _tasks[idx] : task;

    try {
      final fileUrl = bytes.isNotEmpty
          ? await _repository.uploadSubmissionFile(fileName, bytes)
          : (targetTask.fileUrl ??
              'https://storage-placeholder.co/assignments/$fileName');
      await _repository.submitOrUpdateTask(
        userId: userId,
        task: targetTask,
        fileName: fileName,
        fileType: fileType,
        fileUrl: fileUrl,
        bytes: bytes,
        isUpdate: isUpdate,
      );
      if (!identical(targetTask, task)) {
        task.isSubmitted = targetTask.isSubmitted;
        task.fileName = targetTask.fileName;
        task.fileType = targetTask.fileType;
        task.fileUrl = targetTask.fileUrl;
        task.localPreviewBytes = targetTask.localPreviewBytes;
        task.submittedAt = targetTask.submittedAt;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete submission (Supabase CRUD: Delete)
  Future<bool> deleteSubmission({
    required String userId,
    required TaskModel task,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final idx = _tasks.indexWhere((t) => t.id == task.id);
    final targetTask = idx != -1 ? _tasks[idx] : task;

    try {
      await _repository.deleteSubmission(
        userId: userId,
        task: targetTask,
      );
      if (!identical(targetTask, task)) {
        task.isSubmitted = false;
        task.fileName = null;
        task.fileType = null;
        task.fileUrl = null;
        task.localPreviewBytes = null;
        task.submittedAt = null;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  List<TaskModel> getTasksForClass(String classId) {
    return _tasks.where((t) => t.classId == classId).toList();
  }
}
