import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import 'task_detail_screen.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProv = Provider.of<TaskProvider>(context);
    final tasks = taskProv.tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifikasi & Peringatan Tugas',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildNotificationItem(
            title: 'Pengumuman Proyek UAS Mobile',
            desc: 'Arsitektur Provider-Repository, kolaborasi tim, dan integrasi backend wajib berjalan optimal.',
            time: '15 menit yang lalu',
            icon: Icons.assignment_rounded,
            color: Colors.indigo,
          ),
          ...tasks.map((task) {
            if (task.isOverdue) {
              return _buildNotificationItem(
                title: 'Tenggat Waktu Lewat: ${task.title}',
                desc: 'Batas akhir pengumpulan ${task.deadline} telah terlewati.',
                time: 'Perlu Perhatian',
                icon: Icons.alarm_off_rounded,
                color: const Color(0xFFDC2626),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskDetailScreen(task: task),
                    ),
                  );
                },
              );
            } else if (task.isSubmitted) {
              return _buildNotificationItem(
                title: 'Tugas Tersimpan: ${task.title}',
                desc: 'Berkas tugas telah berhasil diunggah ke server Supabase.',
                time: task.submittedAt ?? 'Tersimpan',
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF059669),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskDetailScreen(task: task),
                    ),
                  );
                },
              );
            } else {
              return _buildNotificationItem(
                title: 'Pengingat Tugas: ${task.title}',
                desc: 'Batas pengumpulan: ${task.deadline}. Segera kerjakan!',
                time: 'Mendatang',
                icon: Icons.alarm_rounded,
                color: const Color(0xFFEA580C),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskDetailScreen(task: task),
                    ),
                  );
                },
              );
            }
          }),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required String title,
    required String desc,
    required String time,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              desc,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 6),
            Text(
              time,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
