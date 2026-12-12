import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/academic_provider.dart';
import '../providers/class_provider.dart';
import '../utils/device_time_helper.dart';

/// Weekly course schedule and personal study agenda synchronized with device local date & time.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const List<String> _days = [
    'Semua',
    'Hari Ini',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  String _selectedDay = 'Semua';
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now().toLocal();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now().toLocal());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _openAddAgendaDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final topicController = TextEditingController();
    final roomController = TextEditingController(text: 'Online / Ruang Diskusi');
    final classProv = Provider.of<ClassProvider>(context, listen: false);
    final classes = classProv.masterClasses;

    final currentLocal = DateTime.now().toLocal();
    DateTime pickedDate = currentLocal;
    TimeOfDay startTime = TimeOfDay.fromDateTime(currentLocal);
    final endDt = currentLocal.add(const Duration(minutes: 90));
    TimeOfDay endTime = TimeOfDay.fromDateTime(endDt);
    String selectedClassId =
        classes.isNotEmpty ? classes.first.id : 'cls-mob-2026';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text(
            'Tambah Agenda Belajar',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedClassId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Mata Kuliah',
                      border: OutlineInputBorder(),
                    ),
                    items: classes
                        .map((c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedClassId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: pickedDate,
                        firstDate: currentLocal.subtract(const Duration(days: 7)),
                        lastDate: currentLocal.add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() => pickedDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_rounded, size: 17),
                    label: Text(
                      'Tanggal: ${DeviceTimeHelper.formatFullDate(pickedDate)}',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: startTime,
                            );
                            if (t != null) setDialogState(() => startTime = t);
                          },
                          child: Text(
                            'Mulai: ${DeviceTimeHelper.formatTimeOfDay(startTime)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: endTime,
                            );
                            if (t != null) setDialogState(() => endTime = t);
                          },
                          child: Text(
                            'Selesai: ${DeviceTimeHelper.formatTimeOfDay(endTime)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: roomController,
                    decoration: const InputDecoration(
                      labelText: 'Ruangan / Media',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ruangan/media wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: topicController,
                    decoration: const InputDecoration(
                      labelText: 'Topik / Target Belajar',
                      hintText: 'Misal: Review PR GitHub kelompok',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().length < 4
                        ? 'Topik minimal 4 karakter'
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
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final startMin = startTime.hour * 60 + startTime.minute;
                final endMin = endTime.hour * 60 + endTime.minute;
                if (endMin <= startMin) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Jam selesai harus lebih akhir dari jam mulai.'),
                      backgroundColor: Color(0xFFEF4444),
                    ),
                  );
                  return;
                }

                final pickedClass = classes.firstWhere(
                  (c) => c.id == selectedClassId,
                  orElse: () => classes.first,
                );
                Provider.of<AcademicProvider>(context, listen: false)
                    .addPersonalSchedule(
                  classId: pickedClass.id,
                  className: pickedClass.name,
                  scheduledDate: pickedDate,
                  startTime: startTime,
                  endTime: endTime,
                  room: roomController.text.trim(),
                  topic: topicController.text.trim(),
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Agenda berhasil disimpan sesuai waktu perangkat!'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    switch (status) {
      case 'ongoing':
        return _statusPill('Sedang Berlangsung', const Color(0xFF10B981));
      case 'upcoming':
        return _statusPill('Hari Ini • Mendatang', Colors.indigo);
      case 'finished':
        return _statusPill('Hari Ini • Selesai', const Color(0xFF64748B));
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _statusPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final academicProv = Provider.of<AcademicProvider>(context);
    final items = academicProv.schedulesForDay(_selectedDay, _now);
    final todayName = DeviceTimeHelper.dayName(_now);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Jadwal Kuliah & Agenda',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        onPressed: () => _openAddAgendaDialog(context),
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text('Tambah Agenda'),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF312E81), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.schedule_rounded, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DeviceTimeHelper.formatFullDate(_now),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Jam Perangkat: ${DeviceTimeHelper.formatTime(_now, includeSeconds: true)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 54,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final day = _days[idx];
                final label = day == 'Hari Ini' ? 'Hari Ini ($todayName)' : day;
                final selected = day == _selectedDay;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  selectedColor: Colors.indigo.withValues(alpha: 0.16),
                  onSelected: (_) => setState(() => _selectedDay = day),
                );
              },
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada jadwal pada hari yang dipilih.',
                      style: TextStyle(color: Color(0xFF94A3B8)),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, idx) {
                      final s = items[idx];
                      final status = DeviceTimeHelper.evaluateScheduleStatus(
                        day: s.day,
                        startMinutes: s.startMinutes,
                        endMinutes: s.endMinutes,
                        now: _now,
                      );
                      final dateSubtitle = s.scheduledDate != null
                          ? '${DeviceTimeHelper.formatFullDate(s.scheduledDate)} • ${s.timeRange}'
                          : '${s.day} • ${s.timeRange}';

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: (s.isPersonalAgenda
                                              ? const Color(0xFF0D9488)
                                              : Colors.indigo)
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      dateSubtitle,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: s.isPersonalAgenda
                                            ? const Color(0xFF0D9488)
                                            : Colors.indigo,
                                      ),
                                    ),
                                  ),
                                  _buildStatusBadge(status),
                                  if (s.isPersonalAgenda)
                                    _statusPill(
                                      'Agenda Pribadi',
                                      const Color(0xFF0D9488),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                s.className,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Topik: ${s.topic}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 15, color: Color(0xFF64748B)),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${s.room} • ${s.lecturer}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
