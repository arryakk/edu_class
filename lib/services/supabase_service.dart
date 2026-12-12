import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/class_model.dart';
import '../models/profile_model.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient? get client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  User? get currentUser {
    try {
      return client?.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<AuthState> get onAuthStateChange {
    try {
      final c = client;
      if (c != null) {
        return c.auth.onAuthStateChange;
      }
      return const Stream.empty();
    } catch (_) {
      return const Stream.empty();
    }
  }

  // ==========================================================================
  // AUTHENTICATION
  // ==========================================================================
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final c = client;
    if (c == null) {
      throw Exception(
        'Konfigurasi Supabase belum dimuat. Isi assets/config/env.json atau jalankan --dart-define-from-file=.env.json.',
      );
    }
    return await c.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final c = client;
    if (c == null) {
      throw Exception(
        'Konfigurasi Supabase belum dimuat. Isi assets/config/env.json atau jalankan --dart-define-from-file=.env.json.',
      );
    }
    return await c.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  Future<void> signOut() async {
    try {
      await client?.auth.signOut();
    } catch (e) {
      debugPrint('signOut notice: $e');
    }
  }

  // ==========================================================================
  // PROFILE CRUD
  // ==========================================================================
  Future<ProfileModel?> getProfile(String userId) async {
    try {
      final c = client;
      if (c == null) return null;

      final activeId = c.auth.currentUser?.id ?? userId;
      if (activeId.startsWith('demo-user')) return null;

      final res = await c
          .from('profiles')
          .select()
          .eq('id', activeId)
          .maybeSingle();

      if (res != null) {
        return ProfileModel.fromJson(res);
      }
    } catch (e) {
      debugPrint('getProfile notice: $e');
    }
    return null;
  }

  Future<void> upsertProfile(ProfileModel profile) async {
    try {
      final c = client;
      if (c == null) return;

      // Utamakan ID authenticated user asli dari sesi auth Supabase
      final authUserId = c.auth.currentUser?.id;
      final targetId = authUserId ?? profile.id;
      if (targetId.startsWith('demo-user')) return;

      final profileData = profile.toJson();
      profileData['id'] = targetId;

      if (c.auth.currentUser?.email != null &&
          c.auth.currentUser!.email!.isNotEmpty) {
        profileData['email'] = c.auth.currentUser!.email!;
      }

      await c.from('profiles').upsert(profileData);
    } catch (e) {
      debugPrint('upsertProfile notice: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // CLASSES CRUD (PERSISTENSI KELAS TERPERBAIKI)
  // ==========================================================================
  Future<List<ClassModel>> fetchUserClasses(String userId) async {
    final List<ClassModel> list = [];
    try {
      final c = client;
      if (c == null) return list;

      // Utamakan UUID akun yang sedang login di session server
      final activeId = c.auth.currentUser?.id ?? userId;
      if (activeId.startsWith('demo-user')) return list;

      final res = await c
          .from('class_members')
          .select('class_id, classes(*)')
          .eq('user_id', activeId);

      for (final item in res) {
        if (item['classes'] != null) {
          list.add(ClassModel.fromJson(item['classes']));
        }
      }
    } catch (e) {
      debugPrint('fetchUserClasses notice: $e');
    }
    return list;
  }

  Future<ClassModel?> findClassByToken(String code) async {
    try {
      final c = client;
      if (c == null) return null;

      final res = await c
          .from('classes')
          .select()
          .eq('code', code.trim().toUpperCase())
          .maybeSingle();

      if (res != null) {
        return ClassModel.fromJson(res);
      }
    } catch (e) {
      debugPrint('findClassByToken notice: $e');
    }
    return null;
  }

  Future<void> joinClass(String userId, String classId) async {
    try {
      final c = client;
      if (c == null) return;

      // SELALU gunakan UUID dari user yang aktif login di session server
      final activeUserId = c.auth.currentUser?.id ?? userId;

      // Jika dalam Mode Demo, hentikan penyimpanan agar tidak error UUID di server DB
      if (activeUserId.startsWith('demo-user')) {
        debugPrint('Mode Demo: Tidak menyimpan ke server database');
        return;
      }

      await c.from('class_members').upsert(
        {
          'user_id': activeUserId,
          'class_id': classId,
          'joined_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'user_id, class_id',
      );
    } catch (e) {
      debugPrint('joinClass notice: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // SUBMISSIONS CRUD (CREATE, READ, UPDATE, DELETE TUGAS)
  // ==========================================================================
  Future<String> uploadAssignmentFile({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final cleanFileName = fileName.replaceAll(RegExp(r'\s+'), '_');
    final uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$cleanFileName';

    try {
      final c = client;
      if (c != null) {
        await c.storage.from('assignments').uploadBinary(
              uniqueName,
              bytes,
            );
        return c.storage.from('assignments').getPublicUrl(uniqueName);
      }
    } catch (e) {
      debugPrint('Storage notice: $e');
    }
    return 'https://storage-placeholder.co/assignments/$uniqueName';
  }

  Future<void> createSubmission({
    required String userId,
    required String taskTitle,
    required String fileName,
    required String fileType,
    required String fileUrl,
  }) async {
    try {
      final c = client;
      if (c == null) return;

      final activeId = c.auth.currentUser?.id ?? userId;
      if (activeId.startsWith('demo-user')) return;

      final existing = await getSubmission(
        userId: activeId,
        taskTitle: taskTitle,
      );
      if (existing != null) {
        await updateSubmission(
          userId: activeId,
          taskTitle: taskTitle,
          fileName: fileName,
          fileType: fileType,
          fileUrl: fileUrl,
        );
        return;
      }

      await c.from('submissions').insert({
        'user_id': activeId,
        'task_title': taskTitle,
        'file_name': fileName,
        'file_type': fileType,
        'file_url': fileUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('createSubmission notice: $e');
    }
  }

  Future<void> updateSubmission({
    required String userId,
    required String taskTitle,
    required String fileName,
    required String fileType,
    required String fileUrl,
  }) async {
    try {
      final c = client;
      if (c == null) return;

      final activeId = c.auth.currentUser?.id ?? userId;
      if (activeId.startsWith('demo-user')) return;

      await c.from('submissions').update({
        'file_name': fileName,
        'file_type': fileType,
        'file_url': fileUrl,
        'updated_at': DateTime.now().toIso8601String(),
      }).match({
        'user_id': activeId,
        'task_title': taskTitle,
      });
    } catch (e) {
      debugPrint('updateSubmission notice: $e');
    }
  }

  Future<Map<String, dynamic>?> getSubmission({
    required String userId,
    required String taskTitle,
  }) async {
    try {
      final c = client;
      if (c == null) return null;

      final activeId = c.auth.currentUser?.id ?? userId;
      if (activeId.startsWith('demo-user')) return null;

      final res = await c
          .from('submissions')
          .select()
          .eq('user_id', activeId)
          .eq('task_title', taskTitle)
          .limit(1);
      if (res.isEmpty) return null;
      return Map<String, dynamic>.from(res.first);
    } catch (e) {
      debugPrint('getSubmission notice: $e');
      return null;
    }
  }

  Future<void> deleteSubmission({
    required String userId,
    required String taskTitle,
  }) async {
    try {
      final c = client;
      if (c == null) return;

      final activeId = c.auth.currentUser?.id ?? userId;
      if (activeId.startsWith('demo-user')) return;

      await c.from('submissions').delete().match({
        'user_id': activeId,
        'task_title': taskTitle,
      });
    } catch (e) {
      debugPrint('deleteSubmission notice: $e');
    }
  }

  // ==========================================================================
  // CLASS MATERIALS (MATERI YANG DIUNGGAH DOSEN)
  // ==========================================================================
  Future<List<Map<String, dynamic>>> fetchMaterials(List<String> classIds) async {
    try {
      final c = client;
      if (c == null || classIds.isEmpty) return [];
      final res = await c
          .from('materials')
          .select()
          .inFilter('class_id', classIds)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      debugPrint('fetchMaterials notice: $e');
      return [];
    }
  }

  // ==========================================================================
  // FORUM DISKUSI KELAS (REAL-TIME / SINKRON ANTAR DEVICE)
  // ==========================================================================
  Future<List<Map<String, dynamic>>> fetchForumPosts(
    List<String> classCodes,
  ) async {
    final c = client;
    if (c == null || classCodes.isEmpty) return [];

    final normalized = classCodes.map((e) => e.trim().toUpperCase()).toList();
    final postsRes = await c
        .from('forum_posts')
        .select()
        .inFilter('class_code', normalized)
        .order('created_at', ascending: false);

    final posts = List<Map<String, dynamic>>.from(postsRes);
    if (posts.isEmpty) return [];

    final postIds = posts.map((p) => p['id'].toString()).toList();
    final repliesRes = await c
        .from('forum_replies')
        .select()
        .inFilter('post_id', postIds)
        .order('created_at', ascending: true);

    final repliesByPost = <String, List<Map<String, dynamic>>>{};
    for (final r in List<Map<String, dynamic>>.from(repliesRes)) {
      final pid = r['post_id']?.toString() ?? '';
      repliesByPost.putIfAbsent(pid, () => []).add(r);
    }

    for (final p in posts) {
      final pid = p['id']?.toString() ?? '';
      p['replies'] = repliesByPost[pid] ?? <Map<String, dynamic>>[];
    }
    return posts;
  }

  Future<Map<String, dynamic>> createForumPost({
    required String classId,
    required String classCode,
    required String className,
    required String authorName,
    required String title,
    required String content,
  }) async {
    final c = client;
    if (c == null) {
      throw Exception('Supabase belum aktif.');
    }
    final activeId = c.auth.currentUser?.id;
    final res = await c
        .from('forum_posts')
        .insert({
          'class_id': classId,
          'class_code': classCode.trim().toUpperCase(),
          'class_name': className,
          'author_id': activeId,
          'author_name': authorName,
          'title': title,
          'content': content,
        })
        .select()
        .single();
    return res;
  }

  Future<Map<String, dynamic>> createForumReply({
    required String postId,
    required String authorName,
    required String message,
  }) async {
    final c = client;
    if (c == null) {
      throw Exception('Supabase belum aktif.');
    }
    final activeId = c.auth.currentUser?.id;
    final res = await c
        .from('forum_replies')
        .insert({
          'post_id': postId,
          'author_id': activeId,
          'author_name': authorName,
          'message': message,
        })
        .select()
        .single();
    return res;
  }
}