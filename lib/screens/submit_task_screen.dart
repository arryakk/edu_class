import 'dart:io';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';

class SubmitTaskScreen extends StatefulWidget {
  final dynamic task;
  final Map<String, dynamic>? existingSubmission;

  const SubmitTaskScreen({
    super.key,
    required this.task,
    this.existingSubmission,
  });

  @override
  State<SubmitTaskScreen> createState() => _SubmitTaskScreenState();
}

class _SubmitTaskScreenState extends State<SubmitTaskScreen> {
  final ImagePicker _picker = ImagePicker();

  File? _selectedFile;
  Uint8List? _selectedBytes;
  String? _selectedFileName;
  bool _isLoading = false;
  String? _existingUrl;

  // Helper getters yang aman dari error tipe data
  String get _taskTitle {
    if (widget.task is TaskModel) return (widget.task as TaskModel).title;
    if (widget.task is Map) return widget.task['title']?.toString() ?? 'Judul Tugas';
    return 'Judul Tugas';
  }

  String get _taskDescription {
    if (widget.task is TaskModel) return (widget.task as TaskModel).description;
    if (widget.task is Map) {
      return widget.task['description']?.toString() ?? 'Tidak ada instruksi.';
    }
    return 'Tidak ada instruksi.';
  }

  String get _taskDeadlineString {
    if (widget.task is TaskModel) return (widget.task as TaskModel).deadline;
    if (widget.task is Map) {
      return widget.task['deadline']?.toString() ?? '30 Oktober 2026, 23:59 WIB';
    }
    return '30 Oktober 2026, 23:59 WIB';
  }

  DateTime? get _taskDeadline {
    if (widget.task is TaskModel) {
      return (widget.task as TaskModel).deadlineDateTime;
    }
    dynamic rawDeadline;
    if (widget.task is Map) {
      rawDeadline = widget.task['deadline_date'] ?? widget.task['deadline'];
    }

    if (rawDeadline is DateTime) return rawDeadline;
    if (rawDeadline is String && rawDeadline.isNotEmpty) {
      return DateTime.tryParse(rawDeadline);
    }
    return null;
  }

  bool get _isOverdue {
    if (widget.task is TaskModel) {
      return (widget.task as TaskModel).isOverdue;
    }
    final deadline = _taskDeadline;
    if (deadline == null) return false;
    return DateTime.now().isAfter(deadline);
  }

  bool get _isEditMode {
    if (widget.existingSubmission != null) return true;
    if (widget.task is TaskModel && (widget.task as TaskModel).isSubmitted) {
      return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    if (widget.existingSubmission != null) {
      _existingUrl = widget.existingSubmission!['file_url'];
      _selectedFileName = widget.existingSubmission!['file_name'];
    } else if (widget.task is TaskModel && (widget.task as TaskModel).isSubmitted) {
      final task = widget.task as TaskModel;
      _existingUrl = task.fileUrl ?? 'https://supabase.co/storage/assignments/${task.id}.pdf';
      _selectedFileName = task.fileName ?? 'Berkas_Tersimpan.pdf';
    }
  }

  // 1. DUKUNGAN UPLOAD FILE DOKUMEN (PDF, DOC, DOCX, TXT, ZIP) VIA FILE_SELECTOR
  Future<void> _pickDocumentFile() async {
    if (_isOverdue) return;
    try {
      const XTypeGroup typeGroup = XTypeGroup(
        label: 'documents',
        extensions: <String>['pdf', 'doc', 'docx', 'txt', 'zip'],
      );
      final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);

      if (file != null) {
        final bytes = await file.readAsBytes();
        setState(() {
          _selectedFile = File(file.path);
          _selectedBytes = bytes;
          _selectedFileName = file.name;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Dokumen "${file.name}" terpilih.'),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih dokumen: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // 2. DUKUNGAN FOTO KAMERA NATIVE
  Future<void> _pickImageFromCamera() async {
    if (_isOverdue) return;
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo != null) {
        final bytes = await photo.readAsBytes();
        setState(() {
          _selectedFile = File(photo.path);
          _selectedBytes = bytes;
          _selectedFileName = photo.name;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Foto kamera berhasil diambil!'),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka kamera: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // 3. DUKUNGAN FOTO GALERI HP
  Future<void> _pickImageFromGallery() async {
    if (_isOverdue) return;
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedFile = File(image.path);
          _selectedBytes = bytes;
          _selectedFileName = image.name;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Foto berhasil dipilih dari galeri!'),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih foto galeri: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // SUBMIT / UPLOAD KE DATABASE & STORAGE
  Future<void> _submitTask() async {
    if (_selectedFile == null && _existingUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih berkas dokumen atau foto tugas terlebih dahulu!'),
          backgroundColor: Color(0xFFEA580C),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProv = Provider.of<AuthProvider>(context, listen: false);
      final taskProv = Provider.of<TaskProvider>(context, listen: false);

      Uint8List bytes = _selectedBytes ?? Uint8List(0);
      if (bytes.isEmpty && _selectedFile != null) {
        bytes = await _selectedFile!.readAsBytes();
      }
      if (bytes.isEmpty && widget.task is TaskModel) {
        bytes = (widget.task as TaskModel).localPreviewBytes ?? Uint8List(0);
      }

      final fileName = _selectedFileName ??
          (widget.task is TaskModel
              ? ((widget.task as TaskModel).fileName ?? 'Berkas_Tugas.pdf')
              : 'Berkas_Tugas.pdf');
      final fileType = _isImageFile ? 'image' : 'document';

      bool success = true;
      if (widget.task is TaskModel) {
        success = await taskProv.submitTask(
          userId: authProv.userId,
          task: widget.task as TaskModel,
          fileName: fileName,
          fileType: fileType,
          bytes: bytes,
          isUpdate: _isEditMode,
        );
      }

      if (!success) {
        throw Exception(
          taskProv.errorMessage ?? 'Gagal menyimpan pengumpulan tugas.',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(_isEditMode
                      ? 'Pengumpulan tugas berhasil diperbarui!'
                      : 'Tugas berhasil dikumpulkan!'),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kendala saat mengirim tugas: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool get _isImageFile {
    if (_selectedFileName == null) return false;
    final ext = _selectedFileName!.toLowerCase();
    return ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.png');
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = _isEditMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Pengumpulan Tugas' : 'Kumpulkan Tugas',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Peringatan Overdue
            if (_isOverdue)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Batas waktu pengumpulan tugas ini telah berakhir (Overdue). Anda tidak dapat lagi mengunggah berkas baru.',
                        style: TextStyle(
                          color: Color(0xFF991B1B),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Card Info Tugas
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _taskTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _taskDescription,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 14, color: Colors.indigo),
                      const SizedBox(width: 6),
                      Text(
                        'Deadline: $_taskDeadlineString',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // AREA PREVIEW BERKAS / GAMBAR
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedFile != null
                      ? Colors.indigo.shade300
                      : const Color(0xFFE2E8F0),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: _selectedFile != null
                  ? (_isImageFile
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.file(_selectedFile!, fit: BoxFit.cover),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: IconButton.filled(
                                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                                  onPressed: () {
                                    setState(() {
                                      _selectedFile = null;
                                      _selectedFileName = null;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.indigo.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.description_rounded, size: 36, color: Colors.indigo),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                _selectedFileName ?? 'Berkas Dokumen Terpilih',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _selectedFile = null;
                                  _selectedFileName = null;
                                });
                              },
                              icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.red),
                              label: const Text('Batal Pilih Berkas', style: TextStyle(color: Colors.red, fontSize: 12)),
                            ),
                          ],
                        ))
                  : (_existingUrl != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.cloud_done_rounded, size: 44, color: Color(0xFF059669)),
                                const SizedBox(height: 8),
                                const Text(
                                  'Tugas Sudah Tersimpan',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF065F46)),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedFileName ?? 'Berkas_Tugas.pdf',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        )
                      : const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.upload_file_rounded, size: 40, color: Color(0xFF94A3B8)),
                              SizedBox(height: 8),
                              Text(
                                'Belum ada dokumen / foto yang dipilih',
                                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                              ),
                            ],
                          ),
                        )),
            ),
            const SizedBox(height: 18),

            // NAVIGASI TOMBOL: DOKUMEN | KAMERA | GALERI
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isOverdue || _isLoading ? null : _pickDocumentFile,
                      icon: const Icon(Icons.attach_file_rounded, size: 18),
                      label: const Text('Dokumen', style: TextStyle(fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _isOverdue || _isLoading ? null : _pickImageFromCamera,
                      icon: const Icon(Icons.camera_alt_rounded, size: 18),
                      label: const Text('Kamera', style: TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _isOverdue || _isLoading ? null : _pickImageFromGallery,
                      icon: const Icon(Icons.photo_library_rounded, size: 18),
                      label: const Text('Galeri', style: TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // TOMBOL UTAMA: KUMPULKAN / PERBARUI
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: (_isOverdue || _isLoading) ? null : _submitTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEdit ? const Color(0xFF0D9488) : Colors.indigo,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isEdit ? Icons.update_rounded : Icons.cloud_upload_rounded),
                          const SizedBox(width: 8),
                          Text(
                            isEdit ? 'Perbarui Pengumpulan Tugas' : 'Kumpulkan Tugas',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}