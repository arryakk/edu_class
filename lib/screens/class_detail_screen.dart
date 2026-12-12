import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/class_model.dart';
import '../providers/academic_provider.dart';
import '../providers/task_provider.dart';
import 'attendance_screen.dart';
import 'forum_screen.dart';
import 'material_viewer_screen.dart';
import 'task_detail_screen.dart';

/// Full detail screen for a specific course showing syllabus, materials, tasks, and quick actions.
class ClassDetailScreen extends StatelessWidget {
  final ClassModel classInfo;

  const ClassDetailScreen({super.key, required this.classInfo});

  @override
  Widget build(BuildContext context) {
    final taskProv = Provider.of<TaskProvider>(context);
    final academicProv = Provider.of<AcademicProvider>(context);
    final classTasks = taskProv.getTasksForClass(classInfo.id);
    final classMaterials = academicProv.materialsForClass(classInfo.id);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            classInfo.code,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          bottom: const TabBar(
            labelColor: Colors.indigo,
            unselectedLabelColor: Color(0xFF94A3B8),
            indicatorColor: Colors.indigo,
            tabs: [
              Tab(text: 'Tugas Kelas'),
              Tab(text: 'Materi Kuliah'),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: classInfo.gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classInfo.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${classInfo.lecturer} • ${classInfo.room}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    classInfo.description,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AttendanceScreen(
                                  initialClassId: classInfo.id,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.fact_check_outlined, size: 18),
                          label: const Text('Presensi'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ForumScreen(
                                  initialClassId: classInfo.id,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.forum_outlined, size: 18),
                          label: const Text('Forum Diskusi'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Class Tasks
                  classTasks.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada tugas pada kelas ini.',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: classTasks.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (ctx, i) {
                            final task = classTasks[i];
                            return Card(
                              child: ListTile(
                                leading: Icon(
                                  task.isSubmitted
                                      ? Icons.check_circle_rounded
                                      : (task.isOverdue
                                          ? Icons.warning_amber_rounded
                                          : Icons.assignment_outlined),
                                  color: task.isSubmitted
                                      ? const Color(0xFF10B981)
                                      : (task.isOverdue
                                          ? const Color(0xFFEF4444)
                                          : Colors.indigo),
                                ),
                                title: Text(
                                  task.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  'Deadline: ${task.deadline}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                ),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        TaskDetailScreen(task: task),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                  // Tab 2: Class Materials
                  classMaterials.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada materi yang diunggah dosen.',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: classMaterials.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (ctx, i) {
                            final mat = classMaterials[i];
                            return Card(
                              child: ListTile(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const MaterialViewerScreen(),
                                  ),
                                ),
                                leading: Icon(
                                  mat.isCompleted
                                      ? Icons.menu_book_rounded
                                      : Icons.description_outlined,
                                  color: mat.isCompleted
                                      ? const Color(0xFF10B981)
                                      : Colors.indigo,
                                ),
                                title: Text(
                                  mat.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  '${mat.weekLabel} • ${mat.fileType} (${mat.durationOrPages})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: IconButton(
                                  tooltip: 'Download Materi',
                                  icon: Icon(
                                    mat.isDownloaded
                                        ? Icons.download_done_rounded
                                        : Icons.download_rounded,
                                    color: mat.isDownloaded
                                        ? const Color(0xFF10B981)
                                        : Colors.indigo,
                                  ),
                                  onPressed: () async {
                                    try {
                                      final path = await academicProv
                                          .downloadMaterial(mat);
                                      if (context.mounted) {
                                        final fname = path
                                            .split(RegExp(r'[/\\]'))
                                            .last;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Materi "$fname" tersimpan di perangkat.',
                                            ),
                                            backgroundColor:
                                                const Color(0xFF10B981),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content:
                                                Text('Gagal mengunduh: $e'),
                                            backgroundColor:
                                                const Color(0xFFEF4444),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
