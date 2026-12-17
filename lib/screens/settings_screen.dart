import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../providers/task_provider.dart';
import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _autoSyncEnabled = true;
  bool _isSyncing = false;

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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              Navigator.pop(context); // Close SettingsScreen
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

  Future<void> _manualSync() async {
    setState(() => _isSyncing = true);
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final taskProv = Provider.of<TaskProvider>(context, listen: false);
    final classProv = Provider.of<ClassProvider>(context, listen: false);

    await classProv.loadUserClasses(authProv.userId);
    taskProv.syncTasksWithJoinedClasses(classProv.joinedClasses);
    await taskProv.syncSubmissions(authProv.userId);

    if (mounted) {
      setState(() => _isSyncing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.cloud_done_rounded, color: Colors.white),
              SizedBox(width: 10),
              Text('Data Supabase berhasil disinkronkan!'),
            ],
          ),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Membaca status mode saat ini untuk render UI awal
    final authProv = Provider.of<AuthProvider>(context);
    final isDarkMode = authProv.profile.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan Aplikasi',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // SEKSI 1: TAMPILAN
          _buildSectionHeader('Tampilan & Tema'),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.dark_mode_rounded, color: Colors.indigo),
              ),
              title: const Text(
                'Mode Tampilan Gelap (Dark Theme)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                isDarkMode ? 'Tema Gelap Aktif' : 'Tema Terang Aktif',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              value: isDarkMode,
              onChanged: (val) {
                // Gunakan listen: false saat memanggil aksi untuk mencegah crash assertion
                Provider.of<AuthProvider>(context, listen: false).toggleDarkMode(val);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(val
                        ? 'Mode Gelap diaktifkan.'
                        : 'Mode Terang diaktifkan.'),
                    duration: const Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // SEKSI 2: NOTIFIKASI
          _buildSectionHeader('Notifikasi & Peringatan'),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEA580C).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.notifications_active_rounded,
                    color: Color(0xFFEA580C)),
              ),
              title: const Text(
                'Notifikasi & Pengingat Tenggat Waktu',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Pemberitahuan batas akhir pengumpulan tugas',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              value: _notificationsEnabled,
              onChanged: (val) {
                setState(() => _notificationsEnabled = val);
              },
            ),
          ),
          const SizedBox(height: 20),

          // SEKSI 3: SINKRONISASI SUPABASE
          _buildSectionHeader('Sinkronisasi Data Supabase'),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D9488).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.sync_rounded, color: Color(0xFF0D9488)),
                  ),
                  title: const Text(
                    'Sinkronisasi Otomatis Data',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Update data kelas & tugas dari cloud server',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  value: _autoSyncEnabled,
                  onChanged: (val) {
                    setState(() => _autoSyncEnabled = val);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: _isSyncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_sync_rounded, color: Colors.indigo),
                  ),
                  title: const Text(
                    'Sinkronkan Data Manual Sekarang',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                  onTap: _isSyncing ? null : _manualSync,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // SEKSI 4: INFORMASI APLIKASI
          _buildSectionHeader('Informasi Aplikasi'),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ListTile(
              leading: Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Image.asset(
                  'assets/images/logo_mark.png',
                  fit: BoxFit.contain,
                ),
              ),
              title: const Text(
                'Tentang Aplikasi & Tim',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              subtitle: const Text(
                'EduClass v1.0.0 (Lihat NIM & Anggota)',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // SEKSI 5: LOGOUT
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFEF4444),
                side: const BorderSide(color: Color(0xFFEF4444), width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text(
                'Keluar dari Sesi Aplikasi (Logout)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: () => _showLogoutDialog(context),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Color(0xFF475569),
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}