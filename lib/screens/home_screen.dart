import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quote_model.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../widgets/join_class_dialog.dart';
import '../widgets/task_card.dart';
import 'about_screen.dart';
import 'attendance_screen.dart';
import 'forum_screen.dart';
import 'grade_recap_screen.dart';
import 'material_viewer_screen.dart';
import 'schedule_screen.dart';
import 'task_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const HomeScreen({
    super.key,
    this.onOpenDrawer,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  QuoteModel? _quote;
  bool _isLoadingQuote = true;
  String _selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadQuote();

    // Otomatis sinkronkan daftar kelas & status pengumpulan tugas dari server saat HomeScreen dimuat
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProv = Provider.of<AuthProvider>(context, listen: false);
      if (authProv.isAuthenticated && authProv.userId.isNotEmpty) {
        final classProv = Provider.of<ClassProvider>(context, listen: false);
        final taskProv = Provider.of<TaskProvider>(context, listen: false);
        await classProv.loadUserClasses(authProv.userId);
        taskProv.syncTasksWithJoinedClasses(classProv.joinedClasses);
        await taskProv.syncSubmissions(authProv.userId);
      }
    });
  }

  Future<void> _loadQuote() async {
    setState(() => _isLoadingQuote = true);
    final quote = await _apiService.fetchRandomMotivationalQuote();
    if (mounted) {
      setState(() {
        _quote = quote;
        _isLoadingQuote = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProv = Provider.of<AuthProvider>(context);
    final classProv = Provider.of<ClassProvider>(context);
    final taskProv = Provider.of<TaskProvider>(context);

    final profile = authProv.profile;
    final totalClasses = classProv.joinedClasses.length;
    final pendingCount = taskProv.pendingTasks.length;
    final submittedCount = taskProv.submittedTasks.length;

    List<TaskModel> filteredTasks;
    if (_selectedFilter == 'Belum Selesai') {
      filteredTasks = taskProv.pendingTasks;
    } else if (_selectedFilter == 'Selesai') {
      filteredTasks = taskProv.submittedTasks;
    } else if (_selectedFilter == 'Terlambat') {
      filteredTasks = taskProv.overdueTasks;
    } else {
      filteredTasks = taskProv.tasks;
    }

    return RefreshIndicator(
      onRefresh: () async {
        await _loadQuote();
        if (authProv.userId.isNotEmpty) {
          await classProv.loadUserClasses(authProv.userId);
          taskProv.syncTasksWithJoinedClasses(classProv.joinedClasses);
          await taskProv.syncSubmissions(authProv.userId);
        }
      },
      color: Colors.indigo,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${profile.fullName.split(' ').first} 👋',
                        style: const TextStyle(
                          inherit: true,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Selamat datang kembali di EduClass Portal',
                        style: TextStyle(
                          inherit: true,
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => JoinClassDialog.show(context),
                  icon: const Icon(Icons.add_rounded, color: Colors.indigo),
                  tooltip: 'Gabung Kelas',
                ),
              ],
            ),
            const SizedBox(height: 18),

            // REST API MOTIVATIONAL QUOTE BANNER
            _buildMotivationalQuoteCard(theme),

            const SizedBox(height: 20),

            // SUMMARY CARDS
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Kelas Saya',
                    count: '$totalClasses',
                    subtitle: 'Mata Kuliah',
                    icon: Icons.school_rounded,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Menunggu',
                    count: '$pendingCount',
                    subtitle: 'Tugas Aktif',
                    icon: Icons.pending_actions_rounded,
                    color: const Color(0xFFEA580C),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Selesai',
                    count: '$submittedCount',
                    subtitle: 'Terkumpul',
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF059669),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // QUICK ACCESS: MENU AKADEMIK
            const Text(
              'Menu Akademik',
              style: TextStyle(
                inherit: true,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: [
                _buildQuickMenuCard(
                  context: context,
                  icon: Icons.calendar_month_rounded,
                  label: 'Jadwal',
                  color: Colors.indigo,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScheduleScreen()),
                  ),
                ),
                _buildQuickMenuCard(
                  context: context,
                  icon: Icons.fact_check_rounded,
                  label: 'Presensi',
                  color: const Color(0xFF0D9488),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AttendanceScreen()),
                  ),
                ),
                _buildQuickMenuCard(
                  context: context,
                  icon: Icons.menu_book_rounded,
                  label: 'Materi',
                  color: const Color(0xFF7E22CE),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MaterialViewerScreen(),
                    ),
                  ),
                ),
                _buildQuickMenuCard(
                  context: context,
                  icon: Icons.forum_rounded,
                  label: 'Forum',
                  color: const Color(0xFF0284C7),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ForumScreen()),
                  ),
                ),
                _buildQuickMenuCard(
                  context: context,
                  icon: Icons.workspace_premium_rounded,
                  label: 'Rekap Nilai',
                  color: const Color(0xFFEA580C),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GradeRecapScreen()),
                  ),
                ),
                _buildQuickMenuCard(
                  context: context,
                  icon: Icons.groups_rounded,
                  label: 'Tim & Info',
                  color: const Color(0xFF475569),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // SECTION: KELAS AKTIF
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kelas Aktif',
                  style: TextStyle(
                    inherit: true,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
                TextButton(
                  onPressed: () => JoinClassDialog.show(context),
                  child: const Text('Gabung Kelas Baru +'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (classProv.isLoading)
              const SizedBox(
                height: 125,
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (classProv.joinedClasses.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.class_outlined, size: 36, color: Color(0xFF94A3B8)),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada kelas yang digabung',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 125,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: classProv.joinedClasses.length,
                  itemBuilder: (context, index) {
                    final c = classProv.joinedClasses[index];
                    return Container(
                      width: 240,
                      margin: const EdgeInsets.only(right: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: c.gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: c.gradientColors.first.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  c.code,
                                  style: const TextStyle(
                                    inherit: true,
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const Icon(Icons.class_outlined, color: Colors.white70, size: 18),
                            ],
                          ),
                          Text(
                            c.name,
                            style: const TextStyle(
                              inherit: true,
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            c.lecturer,
                            style: const TextStyle(
                              inherit: true,
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 26),

            // SECTION: TUGAS PERKULIAHAN DENGAN FILTER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tugas & Tugas Akhir',
                  style: TextStyle(
                    inherit: true,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  '${filteredTasks.length} Tugas',
                  style: const TextStyle(
                    inherit: true,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Belum Selesai'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Selesai'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Terlambat'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Task list
            if (filteredTasks.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.assignment_turned_in_outlined,
                        size: 40, color: Color(0xFF94A3B8)),
                    const SizedBox(height: 12),
                    Text(
                      totalClasses == 0
                          ? 'Belum ada tugas.\nGabung ke kelas terlebih dahulu dengan token kelas.'
                          : 'Tidak ada tugas pada kategori ini',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        inherit: true,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];
                  return TaskCard(
                    task: task,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TaskDetailScreen(task: task),
                        ),
                      );
                      if (mounted) {
                        setState(() {});
                      }
                    },
                  );
                },
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // WIDGET CARD BANNER MOTIVASI
  Widget _buildQuickMenuCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotivationalQuoteCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.format_quote_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Quote Motivasi Hari Ini',
                  style: TextStyle(
                    inherit: true,
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
                onPressed: _loadQuote,
                tooltip: 'Acak Quote Baru',
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_isLoadingQuote)
            const SizedBox(
              height: 45,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else ...[
            Text(
              '"${_quote?.content ?? "Teruslah belajar dan berproses setiap hari."}"',
              softWrap: true,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                inherit: true,
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '— ${_quote?.author ?? "EduClass"}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  inherit: true,
                  color: Color(0xFFA5B4FC),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            count,
            style: const TextStyle(
              inherit: true,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              inherit: true,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final bool isSelected = _selectedFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _selectedFilter = label);
      },
      selectedColor: Colors.indigo,
      labelStyle: TextStyle(
        inherit: true,
        color: isSelected ? Colors.white : const Color(0xFF475569),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? Colors.indigo : const Color(0xFFCBD5E1),
        ),
      ),
    );
  }
}