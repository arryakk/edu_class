import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/join_class_dialog.dart';
import '../widgets/responsive_layout.dart';
import 'class_list_screen.dart';
import 'home_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProv = Provider.of<AuthProvider>(context, listen: false);
      final classProv = Provider.of<ClassProvider>(context, listen: false);
      final taskProv = Provider.of<TaskProvider>(context, listen: false);

      await classProv.loadUserClasses(authProv.userId);
      taskProv.syncTasksWithJoinedClasses(classProv.joinedClasses);
      await taskProv.syncSubmissions(authProv.userId);
    });
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = ResponsiveScaffold.isWide(context);

    final List<Widget> pages = [
      HomeScreen(
        onOpenDrawer: () {
          // Open drawer handled by Scaffold
        },
      ),
      const ClassListScreen(),
      const NotificationScreen(),
      const ProfileScreen(),
    ];

    PreferredSizeWidget? currentAppBar;
    if (_currentIndex == 0) {
      currentAppBar = AppBar(
        leading: isWide
            ? null
            : Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu_rounded, size: 26),
                  tooltip: 'Buka Menu Navigasi (Sidebar)',
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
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
            const SizedBox(width: 10),
            const Text(
              'EduClass',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 19,
                letterSpacing: -0.3,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_to_photos_rounded, color: Colors.indigo),
            tooltip: 'Gabung Kelas',
            onPressed: () => JoinClassDialog.show(context),
          ),
          const SizedBox(width: 6),
        ],
      );
    } else {
      currentAppBar = null; // Nested screens provide their own AppBar
    }

    return ResponsiveScaffold(
      currentIndex: _currentIndex,
      onTabSelected: _onTabSelected,
      appBar: currentAppBar,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
    );
  }
}
