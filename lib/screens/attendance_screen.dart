import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/academic_provider.dart';
import '../providers/class_provider.dart';
import '../utils/device_time_helper.dart';

/// Course attendance screen synced with each device's local clock and hardware GPS location.
class AttendanceScreen extends StatefulWidget {
  final String? initialClassId;

  const AttendanceScreen({super.key, this.initialClassId});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  final _roomDetailController = TextEditingController();

  late String _selectedClassId;
  String _selectedStatus = 'Hadir';
  late DateTime _now;
  Timer? _clockTimer;
  String? _suggestedClassId;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now().toLocal();
    final classes =
        Provider.of<ClassProvider>(context, listen: false).masterClasses;
    final academicProv = Provider.of<AcademicProvider>(context, listen: false);
    _suggestedClassId = academicProv.suggestedClassIdForNow(_now);
    _selectedClassId = widget.initialClassId ??
        _suggestedClassId ??
        (classes.isNotEmpty ? classes.first.id : 'cls-mob-2026');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<AcademicProvider>(context, listen: false)
            .detectCurrentLocation();
      }
    });

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now().toLocal());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _noteController.dispose();
    _roomDetailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final academicProv = Provider.of<AcademicProvider>(context, listen: false);
    final classProv = Provider.of<ClassProvider>(context, listen: false);
    final classes = classProv.masterClasses;
    final picked = classes.firstWhere(
      (c) => c.id == _selectedClassId,
      orElse: () => classes.first,
    );

    final bool isPresent = _selectedStatus == 'Hadir';
    var gps = academicProv.currentLocation;

    if (isPresent && gps == null) {
      gps = await academicProv.detectCurrentLocation();
      if (!mounted) return;
      if (gps == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              academicProv.locationError ??
                  'Lokasi GPS perangkat belum tersedia. Aktifkan GPS untuk presensi Hadir.',
            ),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
        return;
      }
    }

    final recordedAt = DateTime.now().toLocal();
    final roomNote = _roomDetailController.text.trim();
    final String finalLocationLabel;
    if (!isPresent) {
      finalLocationLabel = '-';
    } else if (roomNote.isNotEmpty) {
      finalLocationLabel = '$roomNote • ${gps!.primaryLocationText}';
    } else {
      finalLocationLabel = gps!.primaryLocationText;
    }

    academicProv.submitAttendance(
      classId: picked.id,
      className: picked.name,
      status: _selectedStatus,
      note: isPresent
          ? _noteController.text.trim()
          : 'Keterangan: $_selectedStatus',
      locationLabel: finalLocationLabel,
      latitude: isPresent ? gps?.latitude : null,
      longitude: isPresent ? gps?.longitude : null,
      accuracyMeters: isPresent ? gps?.accuracyMeters : null,
      recordedAt: recordedAt,
    );

    _noteController.clear();
    _roomDetailController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Presensi ($_selectedStatus) ${picked.code} tercatat pukul ${DeviceTimeHelper.formatTime(recordedAt)}',
        ),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  Widget _buildGpsCard(AcademicProvider academicProv) {
    final gps = academicProv.currentLocation;
    final error = academicProv.locationError;
    final loading = academicProv.isFetchingLocation;

    final Color bg = gps != null
        ? const Color(0xFFECFDF5)
        : (error != null ? const Color(0xFFFEF2F2) : const Color(0xFFEFF6FF));
    final Color border = gps != null
        ? const Color(0xFFA7F3D0)
        : (error != null ? const Color(0xFFFECACA) : const Color(0xFFBFDBFE));
    final Color accent = gps != null
        ? const Color(0xFF059669)
        : (error != null ? const Color(0xFFDC2626) : Colors.indigo);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              loading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accent,
                      ),
                    )
                  : Icon(
                      gps != null
                          ? Icons.gps_fixed_rounded
                          : Icons.gps_not_fixed_rounded,
                      color: accent,
                      size: 20,
                    ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  loading
                      ? 'Mengambil lokasi GPS perangkat...'
                      : (gps != null
                          ? 'Lokasi GPS Perangkat Terdeteksi'
                          : 'Lokasi GPS Belum Terbaca'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed:
                    loading ? null : () => academicProv.detectCurrentLocation(),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Perbarui'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            gps != null
                ? gps.primaryLocationText
                : (error ?? 'Menunggu pembacaan lokasi GPS dari HP Anda.'),
            style: TextStyle(
              fontSize: 12.5,
              color: error != null
                  ? const Color(0xFF991B1B)
                  : const Color(0xFF1E293B),
              fontWeight: FontWeight.w700,
            ),
          ),
          if (gps != null && gps.address != null) ...[
            const SizedBox(height: 2),
            Text(
              'Koordinat: ${gps.formattedCoordinates} (±${gps.accuracyMeters.round()}m)',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: () => academicProv.openDeviceLocationSettings(),
                  icon: const Icon(Icons.location_searching_rounded, size: 15),
                  label: const Text('Pengaturan GPS',
                      style: TextStyle(fontSize: 12)),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  onPressed: () => academicProv.openDeviceAppSettings(),
                  icon: const Icon(Icons.settings_outlined, size: 15),
                  label: const Text('Izin Aplikasi',
                      style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final classProv = Provider.of<ClassProvider>(context);
    final academicProv = Provider.of<AcademicProvider>(context);
    final classes = classProv.masterClasses;
    final records = academicProv.attendanceRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Presensi Perkuliahan',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time_filled_rounded,
                    color: Colors.white, size: 30),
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
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Waktu Perangkat: ${DeviceTimeHelper.formatTime(_now, includeSeconds: true)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Catat Kehadiran Baru',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        if (_suggestedClassId == _selectedClassId)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.indigo.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Jadwal Hari Ini',
                              style: TextStyle(
                                color: Colors.indigo,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedClassId,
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
                        if (v != null) setState(() => _selectedClassId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status Kehadiran',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Hadir', child: Text('Hadir')),
                        DropdownMenuItem(value: 'Izin', child: Text('Izin')),
                        DropdownMenuItem(value: 'Sakit', child: Text('Sakit')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedStatus = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    if (_selectedStatus == 'Hadir') ...[
                      _buildGpsCard(academicProv),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _roomDetailController,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan Ruang / Tempat (Opsional)',
                          hintText: 'Contoh: Lab Komputer 03',
                          prefixIcon: Icon(Icons.meeting_room_outlined),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Aktivitas Kuliah',
                          hintText: 'Contoh: Hadir sesi praktikum modul API',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => v == null || v.trim().length < 5
                            ? 'Catatan minimal 5 karakter'
                            : null,
                      ),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFFD97706),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Status $_selectedStatus dipilih. Lokasi GPS dan catatan aktivitas kuliah tidak perlu diisi.',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF92400E),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: academicProv.isFetchingLocation &&
                              _selectedStatus == 'Hadir'
                          ? null
                          : _submit,
                      icon: const Icon(Icons.fact_check_rounded),
                      label: Text(
                        'Simpan Presensi (${DeviceTimeHelper.formatTime(_now, includeZone: false)})',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Riwayat Presensi (${records.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Belum ada riwayat presensi.')),
            )
          else
            ...records.map((r) {
              final Color badgeColor = r.status == 'Hadir'
                  ? const Color(0xFF10B981)
                  : (r.status == 'Izin'
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFFEF4444));
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: badgeColor.withValues(alpha: 0.14),
                    child: Icon(Icons.verified_user_rounded, color: badgeColor),
                  ),
                  title: Text(
                    r.className,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(r.note, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text(
                        '${r.locationLabel}\n${DeviceTimeHelper.formatFullDate(r.timestamp)} • ${DeviceTimeHelper.formatTime(r.timestamp)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      r.status,
                      style: TextStyle(
                        color: badgeColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
