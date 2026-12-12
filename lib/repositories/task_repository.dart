import 'dart:typed_data';
import '../models/task_model.dart';
import '../services/supabase_service.dart';

class TaskRepository {
  final SupabaseService _supabaseService;

  TaskRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  List<TaskModel> getInitialTasks() {
    return TaskModel.defaultTasks
        .map((t) => TaskModel(
              id: t.id,
              classId: t.classId,
              className: t.className,
              title: t.title,
              description: t.description,
              deadline: t.deadline,
              deadlineDateTime: t.deadlineDateTime,
              instruction: t.instruction,
              isSubmitted: t.isSubmitted,
              submittedAt: t.submittedAt,
              fileName: t.fileName,
              fileType: t.fileType,
              fileUrl: t.fileUrl,
              localPreviewBytes: t.localPreviewBytes,
            ))
        .toList();
  }

  List<TaskModel> generateTasksForClass(String classId, String className, String classCode) {
    if (classCode == 'BASDAT-2026') {
      return [
        TaskModel(
          id: 'tugas-basdat-1',
          classId: classId,
          className: className,
          title: 'Tugas 1: Desain ERD & Relasi Skema SQL',
          description: 'Buat diagram ERD untuk sistem perpustakaan kampus.',
          deadline: '31 Oktober 2026, 23:59 WIB',
          deadlineDateTime: DateTime.now().add(const Duration(days: 5)),
          instruction: 'Unggah dokumen PDF hasil rancangan ERD beserta skrip DDL SQL.',
          isSubmitted: false,
        ),
      ];
    } else if (classCode == 'JARKOM-2026') {
      return [
        TaskModel(
          id: 'tugas-jarkom-1',
          classId: classId,
          className: className,
          title: 'Tugas 1: Simulasi Subnetting & Routing IPv4',
          description: 'Konfigurasi topologi jaringan menggunakan Cisco Packet Tracer.',
          deadline: '29 Oktober 2026, 23:59 WIB',
          deadlineDateTime: DateTime.now().add(const Duration(days: 3)),
          instruction: 'Ambil screenshot running ping dan lampirkan file laporan praktikum.',
          isSubmitted: false,
        ),
      ];
    } else {
      return [
        TaskModel(
          id: 'tugas-${classCode.toLowerCase()}-1',
          classId: classId,
          className: className,
          title: 'Tugas Pendahuluan: $className',
          description: 'Pengenalan materi dan studi kasus perkuliahan.',
          deadline: '02 November 2026, 23:59 WIB',
          deadlineDateTime: DateTime.now().add(const Duration(days: 7)),
          instruction: 'Unggah resume materi dan pemahaman dasar modul perkuliahan.',
          isSubmitted: false,
        ),
      ];
    }
  }

  Future<void> syncSubmissionsFromSupabase(
    String userId,
    List<TaskModel> tasks,
  ) async {
    for (final task in tasks) {
      final sub = await _supabaseService.getSubmission(
        userId: userId,
        taskTitle: task.title,
      );
      if (sub != null) {
        task.isSubmitted = true;
        task.fileName = sub['file_name']?.toString() ?? task.fileName;
        task.fileType = sub['file_type']?.toString() ?? task.fileType;
        task.fileUrl = sub['file_url']?.toString() ?? task.fileUrl;
        task.submittedAt = sub['created_at']?.toString() ?? task.submittedAt;
      }
    }
  }

  Future<String> uploadSubmissionFile(String fileName, Uint8List bytes) async {
    return await _supabaseService.uploadAssignmentFile(
      fileName: fileName,
      bytes: bytes,
    );
  }

  Future<void> submitOrUpdateTask({
    required String userId,
    required TaskModel task,
    required String fileName,
    required String fileType,
    required String fileUrl,
    required Uint8List bytes,
    required bool isUpdate,
  }) async {
    if (isUpdate) {
      await _supabaseService.updateSubmission(
        userId: userId,
        taskTitle: task.title,
        fileName: fileName,
        fileType: fileType,
        fileUrl: fileUrl,
      );
    } else {
      await _supabaseService.createSubmission(
        userId: userId,
        taskTitle: task.title,
        fileName: fileName,
        fileType: fileType,
        fileUrl: fileUrl,
      );
    }

    task.isSubmitted = true;
    task.fileName = fileName;
    task.fileType = fileType;
    task.fileUrl = fileUrl;
    task.localPreviewBytes = bytes;
    task.submittedAt = isUpdate ? 'Baru saja diperbarui' : 'Baru saja diunggah';
  }

  Future<void> deleteSubmission({
    required String userId,
    required TaskModel task,
  }) async {
    await _supabaseService.deleteSubmission(
      userId: userId,
      taskTitle: task.title,
    );

    task.isSubmitted = false;
    task.fileName = null;
    task.fileType = null;
    task.fileUrl = null;
    task.localPreviewBytes = null;
    task.submittedAt = null;
  }
}
