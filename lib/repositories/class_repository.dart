import 'package:flutter/foundation.dart';
import '../models/class_model.dart';
import '../services/supabase_service.dart';

class ClassRepository {
  final SupabaseService _supabaseService;

  ClassRepository({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  /// Mengambil daftar master kelas default
  List<ClassModel> getMasterClasses() {
    return ClassModel.defaultMasterClasses;
  }

  /// Mengambil daftar kelas pengguna dari database Supabase
  Future<List<ClassModel>> getUserClasses(String userId) async {
    try {
      final remoteClasses = await _supabaseService.fetchUserClasses(userId);
      // Mengembalikan daftar kelas aktual milik user dari server
      return remoteClasses;
    } catch (e) {
      debugPrint('ClassRepository getUserClasses error: $e');
      return [];
    }
  }

  /// Gabung kelas baru via token/kode unik
  Future<ClassModel?> joinClassByToken(String userId, String token) async {
    final clean = token.trim().toUpperCase();
    if (clean.isEmpty) return null;

    // 1. Cek di Supabase database terlebih dahulu
    ClassModel? matched = await _supabaseService.findClassByToken(clean);

    // 2. Cek di default master catalog jika di database Supabase belum ada
    if (matched == null) {
      for (final c in ClassModel.defaultMasterClasses) {
        if (c.code.toUpperCase() == clean) {
          matched = c;
          break;
        }
      }

      // Jika kelas ditemukan dari master catalog lokal, pastikan data kelas
      // didaftarkan terlebih dahulu ke tabel 'classes' Supabase agar id-nya valid.
      if (matched != null) {
        try {
          await _supabaseService.client?.from('classes').upsert({
            'id': matched.id,
            'code': matched.code,
            'name': matched.name,
            'lecturer': matched.lecturer,
            'room': matched.room,
            'semester': matched.semester,
          });
        } catch (e) {
          debugPrint('ClassRepository upsert master class notice: $e');
        }
      }
    }

    // 3. Masukkan relasi user dan class ke tabel class_members Supabase
    if (matched != null) {
      try {
        await _supabaseService.joinClass(userId, matched.id);
        return matched;
      } catch (e) {
        debugPrint('ClassRepository joinClass error: $e');
        rethrow;
      }
    }

    return null;
  }
}