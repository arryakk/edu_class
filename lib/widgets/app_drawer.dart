import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../providers/task_provider.dart';
import '../screens/about_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/class_list_screen.dart';
import '../screens/forum_screen.dart';
import '../screens/grade_recap_screen.dart';
import '../screens/material_viewer_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/schedule_screen.dart';
import '../screens/settings_screen.dart';
import 'join_class_dialog.dart';

class AppDrawer extends StatelessWidget {
  final int currentRouteIndex;
  final Function(int)? onNavigateTab;

  const AppDrawer({
    super.key,
    this.currentRouteIndex = 0,
    this.onNavigateTab,
  });

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'M';
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
            SizedBox(width: 10),
            Text('Konfirmasi Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari sesi EduClass saat ini?',
          style: TextStyle(color: Color(0xFF475569), fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Close drawer if open
              final authProv = Provider.of<AuthProvider>(context, listen: false);
              final classProv = Provider.of<ClassProvider>(context, listen: false);
              final taskProv = Provider.of<TaskProvider>(context, listen: false);
              classProv.clearClasses();
              taskProv.clearTasks();
              await authProv.logout();
            },
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProv = Provider.of<AuthProvider>(context);
    final classProv = Provider.of<ClassProvider>(context);
    final profile = authProv.profile;

    return Drawer(
      backgroundColor: Colors.white,
      elevation: 3,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // ==================================================================
          // HEADER DRAWER: GRADIENT INDIGO-PURPLE DENGAN FOTO, NAMA, NIM, EMAIL
          // ==================================================================
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 20,
              20,
              20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF312E81), Color(0xFF4F46E5), Color(0xFF7E22CE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 34,
                        backgroundColor: const Color(0xFF6366F1),
                        backgroundImage: profile.avatarBytes != null
                            ? MemoryImage(profile.avatarBytes!)
                            : null,
                        child: profile.avatarBytes == null
                            ? Text(
                                _getInitials(profile.fullName),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF34D399),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            authProv.isDemoUser ? 'Demo Mode' : 'Online',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  profile.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.badge_outlined, color: Colors.white70, size: 14),
                    const SizedBox(width: 5),
                    Text(
                      'NIM: ${profile.nim}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.mail_outline_rounded,
                        color: Colors.white70, size: 14),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        authProv.userEmail,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ==================================================================
          // MENU NAVIGASI UTAMA
          // ==================================================================
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                _buildDrawerItem(
                  context: context,
                  icon: Icons.school_rounded,
                  title: 'Beranda Kelas',
                  subtitle: 'Dashboard perkuliahan & tugas',
                  isSelected: currentRouteIndex == 0,
                  onTap: () {
                    Navigator.pop(context);
                    if (onNavigateTab != null) {
                      onNavigateTab!(0);
                    }
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.add_circle_outline_rounded,
                  title: 'Gabung Kelas Baru',
                  subtitle: 'Masukkan token / kode kelas',
                  iconColor: const Color(0xFF0D9488),
                  onTap: () {
                    Navigator.pop(context);
                    JoinClassDialog.show(context);
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.collections_bookmark_rounded,
                  title: 'Daftar Kelas Saya',
                  subtitle: '${classProv.joinedClasses.length} kelas aktif diikuti',
                  badgeText: '${classProv.joinedClasses.length}',
                  isSelected: currentRouteIndex == 1,
                  onTap: () {
                    Navigator.pop(context);
                    if (onNavigateTab != null) {
                      onNavigateTab!(1);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ClassListScreen(),
                        ),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.notifications_active_rounded,
                  title: 'Notifikasi Tugas',
                  subtitle: 'Pemberitahuan tenggat waktu',
                  isSelected: currentRouteIndex == 2,
                  onTap: () {
                    Navigator.pop(context);
                    if (onNavigateTab != null) {
                      onNavigateTab!(2);
                    }
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profil & Data Diri',
                  subtitle: 'Pengaturan identitas mahasiswa',
                  isSelected: currentRouteIndex == 3,
                  onTap: () {
                    Navigator.pop(context);
                    if (onNavigateTab != null) {
                      onNavigateTab!(3);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    }
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.calendar_month_rounded,
                  title: 'Jadwal Kuliah',
                  subtitle: 'Agenda & waktu perkuliahan',
                  iconColor: Colors.indigo,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScheduleScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.fact_check_rounded,
                  title: 'Presensi Kuliah',
                  subtitle: 'Catat & pantau kehadiran',
                  iconColor: const Color(0xFF0D9488),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AttendanceScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.menu_book_rounded,
                  title: 'Materi Kuliah',
                  subtitle: 'Modul & progres belajar',
                  iconColor: const Color(0xFF7E22CE),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MaterialViewerScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.forum_rounded,
                  title: 'Forum Diskusi',
                  subtitle: 'Tanya jawab antar kelas',
                  iconColor: const Color(0xFF0284C7),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ForumScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.workspace_premium_rounded,
                  title: 'Rekap Nilai',
                  subtitle: 'Evaluasi tugas & kuis',
                  iconColor: const Color(0xFFEA580C),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GradeRecapScreen()),
                    );
                  },
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.settings_rounded,
                  title: 'Pengaturan Aplikasi',
                  subtitle: 'Tema gelap, notifikasi & server',
                  iconColor: const Color(0xFF475569),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                  child: Divider(color: Color(0xFFF1F5F9)),
                ),
                _buildDrawerItem(
                  context: context,
                  icon: Icons.groups_rounded,
                  title: 'Tentang Aplikasi & Tim',
                  subtitle: 'NIM & nama anggota kelompok',
                  iconColor: const Color(0xFF7E22CE),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutScreen()),
                    );
                  },
                ),
              ],
            ),
          ),

          // ==================================================================
          // FOOTER DRAWER: TOMBOL LOGOUT
          // ==================================================================
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFF1F5F9), width: 1.2),
              ),
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              tileColor: const Color(0xFFFEF2F2),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFDC2626),
                  size: 20,
                ),
              ),
              title: const Text(
                'Keluar (Logout)',
                style: TextStyle(
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: const Text(
                'Akhiri sesi aplikasi',
                style: TextStyle(color: Color(0xFFEF4444), fontSize: 11),
              ),
              onTap: () => _showLogoutDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isSelected = false,
    Color? iconColor,
    String? badgeText,
  }) {
    final primaryColor = Colors.indigo;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? primaryColor.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        dense: true,
        leading: Icon(
          icon,
          color: isSelected ? primaryColor : (iconColor ?? const Color(0xFF475569)),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? primaryColor : const Color(0xFF1E293B),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isSelected
                ? primaryColor.withValues(alpha: 0.8)
                : const Color(0xFF64748B),
            fontSize: 11.5,
          ),
        ),
        trailing: badgeText != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            : (isSelected
                ? const Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: Colors.indigo)
                : null),
        onTap: onTap,
      ),
    );
  }
}
