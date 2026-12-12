import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile_model.dart';
import '../services/supabase_service.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseService _supabaseService;

  bool _isDemoUser = false;
  bool _isLoading = false;
  String? _errorMessage;
  ProfileModel _profile = ProfileModel.defaultProfile;
  StreamSubscription<AuthState>? _authSubscription;

  AuthProvider({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService() {
    _initAuthListener();
    _checkInitialAuth();
  }

  bool get isDemoUser => _isDemoUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ProfileModel get profile => _profile;

  bool get isAuthenticated {
    if (_isDemoUser) return true;
    return _supabaseService.currentUser != null;
  }

  String get userId {
    if (_isDemoUser) return 'demo-user-ti2026';
    return _supabaseService.currentUser?.id ?? 'demo-user-ti2026';
  }

  String get userEmail {
    if (_isDemoUser) return _profile.email;
    return _supabaseService.currentUser?.email ?? _profile.email;
  }

  void _checkInitialAuth() {
    try {
      final user = _supabaseService.currentUser;
      if (user != null && !_isDemoUser) {
        _loadUserProfile(user.id, user.email ?? '');
      }
    } catch (e) {
      debugPrint('Check initial auth notice: $e');
    }
  }

  void _initAuthListener() {
    try {
      _authSubscription = _supabaseService.onAuthStateChange.listen((data) {
        final session = data.session;
        if (session != null && !_isDemoUser) {
          _isDemoUser = false;
          _loadUserProfile(session.user.id, session.user.email ?? '');
        } else if (session == null && !_isDemoUser) {
          _profile = ProfileModel.defaultProfile;
          notifyListeners();
        }
      });
    } catch (e) {
      debugPrint('Auth listener init notice: $e');
    }
  }

  Future<void> _loadUserProfile(String uid, String email) async {
    try {
      final remoteProfile = await _supabaseService.getProfile(uid);
      if (remoteProfile != null) {
        _profile = remoteProfile;
      } else {
        final name = email.split('@').first;
        _profile = _profile.copyWith(
          id: uid,
          email: email,
          fullName: name.isNotEmpty ? name : 'I Putu Arya Dipta Yudistira',
          nim: _profile.nim.isNotEmpty ? _profile.nim : '2455011002',
        );
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Load user profile notice: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabaseService.signIn(
        email: email,
        password: password,
      );

      _isDemoUser = false;
      if (response.user != null) {
        await _loadUserProfile(
          response.user!.id,
          response.user!.email ?? email,
        );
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

  Future<bool> register(String email, String password, String fullName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );

      _isDemoUser = false;
      if (response.user != null) {
        _profile = _profile.copyWith(
          id: response.user!.id,
          email: email,
          fullName: fullName,
        );
        await _supabaseService.upsertProfile(_profile);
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

  void loginAsDemoUser() {
    _isDemoUser = true;
    _profile = ProfileModel.defaultProfile;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    _isDemoUser = false;
    _profile = ProfileModel.defaultProfile;
    await _supabaseService.signOut();
    notifyListeners();
  }

  /// PEMBARUAN PROFIL DENGAN SINKRONISASI SUPABASE SECARA REAL-TIME
  Future<bool> updateProfile({
    required String fullName,
    required String nim,
    String? prodi,
    String? fakultas,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final activeId = userId;
      final activeEmail = userEmail;

      // 1. Perbarui object state lokal dengan ID & Email aktif
      final updatedProfile = _profile.copyWith(
        id: activeId,
        email: activeEmail,
        fullName: fullName,
        nim: nim,
        prodi: prodi,
        fakultas: fakultas,
      );

      // Simpan ke database Supabase jika bukan demo user
      if (!_isDemoUser) {
        await _supabaseService.upsertProfile(updatedProfile);
      }

      // Perbarui state lokal _profile
      _profile = updatedProfile;
      _isLoading = false;
      notifyListeners(); // Memicu UI (Beranda, Drawer, & Profil) untuk dirender ulang
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal memperbarui profil: $e';
      notifyListeners();
      return false;
    }
  }

  void setAvatarBytes(Uint8List bytes) {
    _profile = _profile.copyWith(avatarBytes: bytes);
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _profile = _profile.copyWith(isDarkMode: value);
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}