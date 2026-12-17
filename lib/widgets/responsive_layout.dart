import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../providers/task_provider.dart';
import '../screens/about_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/forum_screen.dart';
import '../screens/grade_recap_screen.dart';
import '../screens/material_viewer_screen.dart';
import '../screens/schedule_screen.dart';
import '../screens/settings_screen.dart';
import 'app_drawer.dart';
import 'join_class_dialog.dart';

class ResponsiveScaffold extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;

  const ResponsiveScaffold({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.appBar,
    required this.body,
    this.floatingActionButton,
  });

  static bool isWide(BuildContext context) {
    return MediaQuery.of(context).size.width >= 768;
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
          'Apakah Anda yakin ingin keluar dari akun EduClass saat ini?',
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
            ),
            onPressed: () async {
              Navigator.pop(ctx);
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
    final bool wide = isWide(context);
    final authProv = Provider.of<AuthProvider>(context);
    final profile = authProv.profile;

    if (!wide) {
      // ======================================================================
      // LAYAR COMPACT (MOBILE / HP): APPBAR DENGAN HAMBURGER MENU & DRAWER
      // ======================================================================
      return Scaffold(
        appBar: appBar,
        drawer: AppDrawer(
          currentRouteIndex: currentIndex,
          onNavigateTab: onTabSelected,
        ),
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: Colors.grey.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: currentIndex > 3 ? 0 : currentIndex,
            onDestinationSelected: onTabSelected,
            backgroundColor: Colors.white,
            indicatorColor: Colors.indigo.withValues(alpha: 0.15),
            elevation: 0,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.school_outlined),
                selectedIcon: Icon(Icons.school_rounded, color: Colors.indigo),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.collections_bookmark_outlined),
                selectedIcon: Icon(Icons.collections_bookmark_rounded, color: Colors.indigo),
                label: 'Kelas Saya',
              ),
              NavigationDestination(
                icon: Icon(Icons.notifications_none_rounded),
                selectedIcon: Icon(Icons.notifications_rounded, color: Colors.indigo),
                label: 'Notifikasi',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded, color: Colors.indigo),
                label: 'Profil',
              ),
            ],
          ),
        ),
      );
    } else {
      // ======================================================================
      // LAYAR WIDE / EXPANDED (TABLET / DESKTOP): NAVIGATION RAIL / PERMANENT SIDEBAR
      // ======================================================================
      return Scaffold(
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            // Permanent Navigation Rail
            Container(
              width: 250,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  right: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                ),
              ),
              child: Column(
                children: [
                  // Header Rail
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF312E81), Color(0xFF4F46E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.white,
                              child: profile.avatarBytes != null
                                  ? ClipOval(
                                      child: Image.memory(
                                        profile.avatarBytes!,
                                        width: 44,
                                        height: 44,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Text(
                                      profile.fullName.isNotEmpty
                                          ? profile.fullName[0].toUpperCase()
                                          : 'M',
                                      style: const TextStyle(
                                        color: Colors.indigo,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.fullName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'NIM: ${profile.nim}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '📱 Layar Lebar (Responsive Wide)',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Destination buttons
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      children: [
                        _buildRailItem(
                          icon: Icons.school_rounded,
                          title: 'Beranda Kelas',
                          isSelected: currentIndex == 0,
                          onTap: () => onTabSelected(0),
                        ),
                        _buildRailItem(
                          icon: Icons.collections_bookmark_rounded,
                          title: 'Daftar Kelas Saya',
                          isSelected: currentIndex == 1,
                          onTap: () => onTabSelected(1),
                        ),
                        _buildRailItem(
                          icon: Icons.notifications_rounded,
                          title: 'Notifikasi Tugas',
                          isSelected: currentIndex == 2,
                          onTap: () => onTabSelected(2),
                        ),
                        _buildRailItem(
                          icon: Icons.person_rounded,
                          title: 'Profil & Identitas',
                          isSelected: currentIndex == 3,
                          onTap: () => onTabSelected(3),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Divider(color: Color(0xFFF1F5F9)),
                        ),
                        _buildRailItem(
                          icon: Icons.add_circle_outline_rounded,
                          title: 'Gabung Kelas',
                          color: const Color(0xFF0D9488),
                          onTap: () => JoinClassDialog.show(context),
                        ),
                        _buildRailItem(
                          icon: Icons.calendar_month_rounded,
                          title: 'Jadwal Kuliah',
                          color: Colors.indigo,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ScheduleScreen(),
                            ),
                          ),
                        ),
                        _buildRailItem(
                          icon: Icons.fact_check_rounded,
                          title: 'Presensi Kuliah',
                          color: const Color(0xFF0D9488),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AttendanceScreen(),
                            ),
                          ),
                        ),
                        _buildRailItem(
                          icon: Icons.menu_book_rounded,
                          title: 'Materi Kuliah',
                          color: const Color(0xFF7E22CE),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MaterialViewerScreen(),
                            ),
                          ),
                        ),
                        _buildRailItem(
                          icon: Icons.forum_rounded,
                          title: 'Forum Diskusi',
                          color: const Color(0xFF0284C7),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForumScreen(),
                            ),
                          ),
                        ),
                        _buildRailItem(
                          icon: Icons.workspace_premium_rounded,
                          title: 'Rekap Nilai',
                          color: const Color(0xFFEA580C),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GradeRecapScreen(),
                            ),
                          ),
                        ),
                        _buildRailItem(
                          icon: Icons.settings_rounded,
                          title: 'Pengaturan',
                          color: const Color(0xFF475569),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildRailItem(
                          icon: Icons.groups_rounded,
                          title: 'Tentang Aplikasi & Tim',
                          color: const Color(0xFF7E22CE),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AboutScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom Logout
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      tileColor: const Color(0xFFFEF2F2),
                      leading: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626)),
                      title: const Text(
                        'Keluar',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      onTap: () => _showLogoutDialog(context),
                    ),
                  ),
                ],
              ),
            ),

            // Content Area on the right
            Expanded(
              child: Scaffold(
                appBar: appBar,
                body: body,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildRailItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
    Color? color,
  }) {
    final activeColor = Colors.indigo;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? activeColor.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        dense: true,
        leading: Icon(
          icon,
          color: isSelected ? activeColor : (color ?? const Color(0xFF475569)),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? activeColor : const Color(0xFF1E293B),
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
