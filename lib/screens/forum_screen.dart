import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/academic_models.dart';
import '../models/class_model.dart';
import '../providers/academic_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../widgets/join_class_dialog.dart';

/// Shared class discussion forum synced via Supabase for students who joined the same class token.
class ForumScreen extends StatefulWidget {
  final String? initialClassId;

  const ForumScreen({super.key, this.initialClassId});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  String _filterClassCode = 'ALL';
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final joined = Provider.of<ClassProvider>(context, listen: false)
          .joinedClasses;
      if (widget.initialClassId != null) {
        final match = joined.where((c) => c.id == widget.initialClassId);
        if (match.isNotEmpty) {
          setState(() => _filterClassCode = match.first.code.toUpperCase());
        }
      }
      _syncForum(silent: false);
    });

    // Periodic live sync so multiple Android devices see new topics and replies automatically
    _syncTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) _syncForum(silent: true);
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncForum({required bool silent}) async {
    final classProv = Provider.of<ClassProvider>(context, listen: false);
    final codes = classProv.joinedClasses.map((c) => c.code.toUpperCase()).toList();
    await Provider.of<AcademicProvider>(context, listen: false).syncForumPosts(
      classCodes: codes,
      silent: silent,
    );
  }

  void _openCreatePostDialog(
    BuildContext context,
    List<ClassModel> joinedClasses,
  ) {
    if (joinedClasses.isEmpty) {
      JoinClassDialog.show(context);
      return;
    }

    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    String pickedClassCode = _filterClassCode != 'ALL' &&
            joinedClasses.any((c) => c.code.toUpperCase() == _filterClassCode)
        ? _filterClassCode
        : joinedClasses.first.code.toUpperCase();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text(
            'Buat Topik Diskusi',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: pickedClassCode,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Kelas yang Diikuti',
                      border: OutlineInputBorder(),
                    ),
                    items: joinedClasses
                        .map((c) => DropdownMenuItem(
                              value: c.code.toUpperCase(),
                              child: Text(
                                '${c.code} - ${c.name}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => pickedClassCode = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Judul Diskusi',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().length < 5
                        ? 'Judul minimal 5 karakter'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: contentCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Isi Pertanyaan / Pembahasan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().length < 5
                        ? 'Isi minimal 5 karakter'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final picked = joinedClasses.firstWhere(
                  (c) => c.code.toUpperCase() == pickedClassCode,
                  orElse: () => joinedClasses.first,
                );
                final author = Provider.of<AuthProvider>(context, listen: false)
                    .profile
                    .fullName;
                final academicProv =
                    Provider.of<AcademicProvider>(context, listen: false);
                Navigator.pop(ctx);

                final ok = await academicProv.addForumPost(
                  classId: picked.id,
                  classCode: picked.code,
                  className: picked.name,
                  authorName: author,
                  title: titleCtrl.text.trim(),
                  content: contentCtrl.text.trim(),
                );
                if (context.mounted && !ok && academicProv.forumSyncError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(academicProv.forumSyncError!),
                      backgroundColor: const Color(0xFFEF4444),
                    ),
                  );
                }
              },
              child: const Text('Terbitkan'),
            ),
          ],
        ),
      ),
    );
  }

  void _openReplyDialog(BuildContext context, ForumPostModel post) {
    final formKey = GlobalKey<FormState>();
    final replyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Balas Diskusi',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: replyCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Tulis Balasan',
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || v.trim().length < 2
                ? 'Balasan minimal 2 karakter'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final author = Provider.of<AuthProvider>(context, listen: false)
                  .profile
                  .fullName;
              final academicProv =
                  Provider.of<AcademicProvider>(context, listen: false);
              Navigator.pop(ctx);

              final ok = await academicProv.addForumReply(
                postId: post.id,
                authorName: author,
                message: replyCtrl.text.trim(),
              );
              if (context.mounted && !ok && academicProv.forumSyncError != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(academicProv.forumSyncError!),
                    backgroundColor: const Color(0xFFEF4444),
                  ),
                );
              }
            },
            child: const Text('Kirim Balasan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final academicProv = Provider.of<AcademicProvider>(context);
    final classProv = Provider.of<ClassProvider>(context);
    final joinedClasses = classProv.joinedClasses;
    final joinedCodes =
        joinedClasses.map((c) => c.code.toUpperCase()).toSet();
    final joinedIds = joinedClasses.map((c) => c.id).toSet();

    final visiblePosts = academicProv.forumPosts.where((p) {
      final code = p.classCode.toUpperCase();
      final belongsToJoined =
          joinedCodes.contains(code) || joinedIds.contains(p.classId);
      if (!belongsToJoined) return false;
      if (_filterClassCode == 'ALL') return true;
      return code == _filterClassCode;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Forum Diskusi Kelas',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Segarkan Diskusi',
            onPressed: academicProv.isSyncingForum
                ? null
                : () => _syncForum(silent: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        onPressed: () => _openCreatePostDialog(context, joinedClasses),
        icon: Icon(
          joinedClasses.isEmpty
              ? Icons.vpn_key_rounded
              : Icons.add_comment_rounded,
        ),
        label: Text(joinedClasses.isEmpty ? 'Gabung Kelas' : 'Topik Baru'),
      ),
      body: joinedClasses.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.forum_outlined,
                      size: 62,
                      color: Color(0xFF94A3B8),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Belum Ada Kelas yang Diikuti',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masukkan token kelas yang sama dengan teman Anda (misal: MOBILE-2026) untuk berdiskusi bersama di forum.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () => JoinClassDialog.show(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Gabung Kelas via Token'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Sync Status Banner
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: academicProv.forumSyncError != null
                        ? const Color(0xFFFEF2F2)
                        : (academicProv.isForumCloudConnected
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFEFF6FF)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: academicProv.forumSyncError != null
                          ? const Color(0xFFFECACA)
                          : (academicProv.isForumCloudConnected
                              ? const Color(0xFFA7F3D0)
                              : const Color(0xFFBFDBFE)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        academicProv.forumSyncError != null
                            ? Icons.cloud_off_rounded
                            : (academicProv.isForumCloudConnected
                                ? Icons.cloud_done_rounded
                                : Icons.devices_rounded),
                        size: 18,
                        color: academicProv.forumSyncError != null
                            ? const Color(0xFFDC2626)
                            : (academicProv.isForumCloudConnected
                                ? const Color(0xFF059669)
                                : Colors.indigo),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          academicProv.forumSyncError ??
                              (academicProv.isForumCloudConnected
                                  ? 'Sinkronisasi Cloud Aktif • Diskusi otomatis terhubung antar perangkat dengan token kelas yang sama.'
                                  : 'Mode Lokal • Login dengan akun Supabase agar diskusi tersinkronisasi antar perangkat.'),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: academicProv.forumSyncError != null
                                ? const Color(0xFF991B1B)
                                : (academicProv.isForumCloudConnected
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF1E3A8A)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Token Filter Chips (only joined classes)
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      ChoiceChip(
                        label: Text('Semua (${joinedClasses.length})'),
                        selected: _filterClassCode == 'ALL',
                        onSelected: (_) =>
                            setState(() => _filterClassCode = 'ALL'),
                      ),
                      const SizedBox(width: 8),
                      ...joinedClasses.map((c) {
                        final code = c.code.toUpperCase();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(code),
                            selected: _filterClassCode == code,
                            onSelected: (_) =>
                                setState(() => _filterClassCode = code),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _syncForum(silent: false),
                    child: visiblePosts.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 80),
                              Center(
                                child: Text(
                                  'Belum ada diskusi pada kelas ini.\nTekan "Topik Baru" untuk memulai obrolan!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Color(0xFF94A3B8)),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                            itemCount: visiblePosts.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, idx) {
                              final post = visiblePosts[idx];
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${post.classCode.isNotEmpty ? "[${post.classCode}] " : ""}${post.className} • ${post.timeLabel}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.indigo,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        post.title,
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        post.content,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          height: 1.45,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Oleh: ${post.authorName}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF64748B),
                                                fontWeight: FontWeight.w600,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: () =>
                                                _openReplyDialog(context, post),
                                            icon: const Icon(
                                                Icons.reply_rounded,
                                                size: 16),
                                            label: Text(
                                              'Balas (${post.replies.length})',
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (post.replies.isNotEmpty) ...[
                                        const Divider(),
                                        ...post.replies.map((r) => Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 6),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .subdirectory_arrow_right,
                                                    size: 16,
                                                    color: Colors.indigo,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      '${r.authorName}: ${r.message}',
                                                      style: const TextStyle(
                                                        fontSize: 12.5,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
