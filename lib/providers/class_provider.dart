import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../repositories/class_repository.dart';

class ClassProvider extends ChangeNotifier {
  final ClassRepository _repository;

  List<ClassModel> _joinedClasses = [];
  bool _isLoading = false;
  String? _errorMessage;

  ClassProvider({ClassRepository? repository})
      : _repository = repository ?? ClassRepository();

  List<ClassModel> get joinedClasses => _joinedClasses;
  List<ClassModel> get masterClasses => _repository.getMasterClasses();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Memuat daftar kelas milik user secara aktual dari server
  Future<void> loadUserClasses(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final classes = await _repository.getUserClasses(userId);
      _joinedClasses = classes;
    } catch (e) {
      debugPrint('ClassProvider loadUserClasses notice: $e');
      _errorMessage = 'Gagal memuat kelas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Gabung kelas baru via token dengan validasi
  Future<ClassModel?> joinClassWithToken({
    required String userId,
    required String token,
  }) async {
    final clean = token.trim().toUpperCase();
    if (clean.isEmpty) {
      _errorMessage = 'Silakan masukkan token kelas!';
      notifyListeners();
      return null;
    }

    final isAlreadyJoined =
        _joinedClasses.any((c) => c.code.toUpperCase() == clean);
    if (isAlreadyJoined) {
      _errorMessage = 'Anda sudah bergabung di kelas ini!';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newClass = await _repository.joinClassByToken(userId, clean);
      if (newClass != null) {
        // Ambil ulang seluruh daftar kelas dari server
        final updatedClasses = await _repository.getUserClasses(userId);
        
        // Jika server mengembalikan list lengkap, perbarui state; 
        // Jika server belum mengembalikan list baru, tambahkan secara manual ke list lokal
        if (updatedClasses.isNotEmpty && updatedClasses.length > _joinedClasses.length) {
          _joinedClasses = updatedClasses;
        } else {
          if (!_joinedClasses.any((c) => c.id == newClass.id)) {
            _joinedClasses.add(newClass);
          }
        }

        _isLoading = false;
        notifyListeners();
        return newClass;
      } else {
        _errorMessage = 'Token kelas "$clean" tidak ditemukan!';
        _isLoading = false;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Gagal bergabung kelas: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Reset state kelas saat pengguna logout
  void clearClasses() {
    _joinedClasses = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  ClassModel? getClassById(String id) {
    try {
      return _joinedClasses.firstWhere((c) => c.id == id);
    } catch (_) {
      try {
        return masterClasses.firstWhere((c) => c.id == id);
      } catch (_) {
        return null;
      }
    }
  }
}