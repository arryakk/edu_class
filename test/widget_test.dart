import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:edu_class/main.dart';
import 'package:edu_class/providers/academic_provider.dart';
import 'package:edu_class/providers/auth_provider.dart';
import 'package:edu_class/providers/class_provider.dart';
import 'package:edu_class/providers/task_provider.dart';
import 'package:edu_class/repositories/academic_repository.dart';
import 'package:edu_class/screens/about_screen.dart';
import 'package:edu_class/screens/attendance_screen.dart';
import 'package:edu_class/screens/forum_screen.dart';
import 'package:edu_class/screens/grade_recap_screen.dart';
import 'package:edu_class/screens/home_screen.dart';
import 'package:edu_class/screens/material_viewer_screen.dart';
import 'package:edu_class/screens/schedule_screen.dart';
import 'package:edu_class/services/location_service.dart';
import 'package:edu_class/utils/device_time_helper.dart';

class _FakeLocationService extends LocationService {
  @override
  Future<DeviceLocationResult> getCurrentDeviceLocation() async {
    return const DeviceLocationResult(
      latitude: -8.11652,
      longitude: 115.08843,
      accuracyMeters: 10,
      address: 'Jl. Udayana, Singaraja, Buleleng, Bali, Indonesia',
    );
  }
}

Widget _wrapWithProviders(
  Widget child, {
  ClassProvider? classProvider,
  AcademicProvider? academicProvider,
  TaskProvider? taskProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => classProvider ?? ClassProvider()),
      ChangeNotifierProvider(create: (_) => taskProvider ?? TaskProvider()),
      ChangeNotifierProvider(
        create: (_) => academicProvider ?? AcademicProvider(),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('EduClass smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EduClassApp());
    expect(find.text('Menyiapkan ruang kelas digital...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('EduClass'), findsOneWidget);
    expect(find.text('Ruang Kelas Digital'), findsOneWidget);
    expect(find.text('Masuk (Login)'), findsOneWidget);
  });

  testWidgets('AboutScreen displays team members and logo', (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const AboutScreen()));

    expect(find.text('Tentang Aplikasi & Tim'), findsOneWidget);
    expect(find.text('I Putu Arya Dipta Yudistira'), findsOneWidget);
    expect(find.textContaining('2455011002'), findsOneWidget);
    expect(find.text('Putu Rangga Raditya Putra'), findsOneWidget);
    expect(find.textContaining('2455011007'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Didat Akmal Fatron'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Didat Akmal Fatron'), findsOneWidget);
    expect(find.textContaining('2455011012'), findsOneWidget);
    expect(find.textContaining('Anggota 4'), findsNothing);
    expect(find.textContaining('Anggota 5'), findsNothing);
  });

  testWidgets('Academic screens render cleanly', (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const ScheduleScreen()));
    expect(find.text('Jadwal Kuliah & Agenda'), findsOneWidget);

    await tester.pumpWidget(_wrapWithProviders(const AttendanceScreen()));
    await tester.pump();
    expect(find.text('Presensi Perkuliahan'), findsOneWidget);
    expect(find.text('Keterangan Ruang / Tempat (Opsional)'), findsOneWidget);

    await tester.pumpWidget(_wrapWithProviders(const MaterialViewerScreen()));
    expect(find.text('Materi & Modul Kuliah'), findsOneWidget);
    expect(find.text('Lihat Materi'), findsWidgets);
    expect(find.text('Download'), findsWidgets);

    await tester.pumpWidget(_wrapWithProviders(const ForumScreen()));
    expect(find.text('Forum Diskusi Kelas'), findsOneWidget);
    expect(find.text('Belum Ada Kelas yang Diikuti'), findsOneWidget);

    await tester.pumpWidget(_wrapWithProviders(const GradeRecapScreen()));
    expect(find.text('Rekap Nilai Akademik'), findsOneWidget);
    expect(
      find.text('Rata-Rata Seluruh Mata Kuliah (Semester Ini)'),
      findsOneWidget,
    );
    expect(find.text('Nilai Rata-Rata Setiap Mata Kuliah'), findsOneWidget);
    expect(find.text('Pemrograman Mobile - TI 2026'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Kecerdasan Buatan & ML'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Kecerdasan Buatan & ML'), findsOneWidget);
    await tester.tap(find.text('Kecerdasan Buatan & ML'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Rincian Nilai: Kecerdasan Buatan & ML'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Rincian Nilai: Kecerdasan Buatan & ML'), findsOneWidget);
  });

  testWidgets('AttendanceScreen detects device GPS and hides fields on Izin',
      (tester) async {
    final academicProv = AcademicProvider(
      repository: AcademicRepository(locationService: _FakeLocationService()),
    );
    await tester.pumpWidget(
      _wrapWithProviders(
        const AttendanceScreen(),
        academicProvider: academicProv,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lokasi GPS Perangkat Terdeteksi'), findsOneWidget);
    expect(
      find.text('Jl. Udayana, Singaraja, Buleleng, Bali, Indonesia'),
      findsOneWidget,
    );
    expect(find.text('Koordinat: -8.11652, 115.08843 (±10m)'), findsOneWidget);
    expect(find.text('Keterangan Ruang / Tempat (Opsional)'), findsOneWidget);
    expect(find.text('Catatan Aktivitas Kuliah'), findsOneWidget);

    await tester.tap(find.text('Hadir').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Izin').last);
    await tester.pumpAndSettle();

    expect(find.text('Lokasi GPS Perangkat Terdeteksi'), findsNothing);
    expect(find.text('Keterangan Ruang / Tempat (Opsional)'), findsNothing);
    expect(find.text('Catatan Aktivitas Kuliah'), findsNothing);
  });

  testWidgets('ForumScreen shows joined class token filter and shared posts',
      (tester) async {
    final classProv = ClassProvider();
    await classProv.joinClassWithToken(
      userId: 'demo-user-ti2026',
      token: 'MOBILE-2026',
    );

    await tester.pumpWidget(
      _wrapWithProviders(const ForumScreen(), classProvider: classProv),
    );
    await tester.pump();

    expect(find.text('MOBILE-2026'), findsOneWidget);
    expect(
      find.text('Cara konfigurasi env.json agar API key tidak masuk GitHub'),
      findsOneWidget,
    );
  });

  testWidgets('HomeScreen shows empty tasks before joining class and updates status after submission',
      (tester) async {
    final taskProv = TaskProvider();
    expect(taskProv.tasks, isEmpty);

    await tester.pumpWidget(
      _wrapWithProviders(
        const Scaffold(body: HomeScreen()),
        taskProvider: taskProv,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Belum ada tugas.\nGabung ke kelas terlebih dahulu dengan token kelas.',
      ),
      findsOneWidget,
    );

    taskProv.addTasksForNewClass(
      'cls-mob-2026',
      'Pemrograman Mobile - TI 2026',
      'MOBILE-2026',
    );
    await tester.pumpAndSettle();

    final pendingTask = taskProv.pendingTasks.first;
    expect(taskProv.submittedTasks.length, 1);

    await tester.scrollUntilVisible(
      find.text(pendingTask.title),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Belum Dikumpulkan'), findsOneWidget);

    final ok = await taskProv.submitTask(
      userId: 'demo-user-ti2026',
      task: pendingTask,
      fileName: 'Laporan_Tugas.pdf',
      fileType: 'document',
      bytes: Uint8List.fromList([1, 2, 3]),
      isUpdate: false,
    );
    expect(ok, isTrue);
    await tester.pump();

    expect(taskProv.submittedTasks.length, 2);
    expect(taskProv.pendingTasks.length, 0);
    expect(find.text('Belum Dikumpulkan'), findsNothing);
    expect(find.text('Sudah Dikumpulkan'), findsWidgets);
  });

  test('DeviceTimeHelper formats and evaluates device time accurately', () {
    final fridayMorning = DateTime(2026, 12, 11, 9, 15);
    expect(DeviceTimeHelper.dayName(fridayMorning), 'Jumat');
    expect(DeviceTimeHelper.formatFullDate(fridayMorning), 'Jumat, 11 Des 2026');
    expect(
      DeviceTimeHelper.formatTime(fridayMorning, includeZone: false),
      '09:15',
    );
    expect(
      DeviceTimeHelper.evaluateScheduleStatus(
        day: 'Jumat',
        startMinutes: 8 * 60,
        endMinutes: 10 * 60,
        now: fridayMorning,
      ),
      'ongoing',
    );
    expect(
      DeviceTimeHelper.evaluateScheduleStatus(
        day: 'Jumat',
        startMinutes: 10 * 60,
        endMinutes: 12 * 60,
        now: fridayMorning,
      ),
      'upcoming',
    );
    expect(
      DeviceTimeHelper.evaluateScheduleStatus(
        day: 'Jumat',
        startMinutes: 7 * 60,
        endMinutes: 8 * 60,
        now: fridayMorning,
      ),
      'finished',
    );
    expect(
      DeviceTimeHelper.evaluateScheduleStatus(
        day: 'Senin',
        startMinutes: 8 * 60,
        endMinutes: 10 * 60,
        now: fridayMorning,
      ),
      'other_day',
    );
  });
}
