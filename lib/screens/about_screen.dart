import 'package:flutter/material.dart';

/// Team member entry displayed in the About screen.
class TeamMemberInfo {
  final String role;
  final String name;
  final String nim;
  final String moduleOwned;

  const TeamMemberInfo({
    required this.role,
    required this.name,
    required this.nim,
    required this.moduleOwned,
  });
}

/// Dedicated About screen displaying EduClass branding and all group member NIMs & Names.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<TeamMemberInfo> teamMembers = [
    TeamMemberInfo(
      role: 'Ketua Kelompok',
      name: 'I Putu Arya Dipta Yudistira',
      nim: '2455011002',
      moduleOwned:
          'Autentikasi, Navigasi Responsif, Integrasi Supabase & Pengumpulan Tugas',
    ),
    TeamMemberInfo(
      role: 'Anggota 2',
      name: 'Putu Rangga Raditya Putra',
      nim: '2455011007',
      moduleOwned:
          'Beranda, Daftar Kelas, Detail Mata Kuliah, Materi & Rekap Nilai',
    ),
    TeamMemberInfo(
      role: 'Anggota 3',
      name: 'Didat Akmal Fatron',
      nim: '2455011012',
      moduleOwned: 'Jadwal Kuliah, Presensi GPS, Forum Diskusi & Pengaturan',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tentang Aplikasi & Tim',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'EduClass v1.0.0',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Proyek UAS Pengembangan Aplikasi Mobile (Flutter)\nUniversitas Pendidikan Ganesha',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Anggota Kelompok Pengembang',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...teamMembers.map((m) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.withValues(alpha: 0.12),
                    child: const Icon(Icons.person_rounded, color: Colors.indigo),
                  ),
                  title: Text(
                    m.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(
                        '${m.role} • NIM: ${m.nim}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.indigo,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Modul: ${m.moduleOwned}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Arsitektur & Keamanan',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '• Pola Arsitektur: Screen - Provider - Repository\n'
                    '• Backend & Auth: Supabase + REST API Quotes\n'
                    '• Konfigurasi Aman: Kredensial via --dart-define-from-file=.env.json (tidak di-hardcode di repositori)',
                    style: TextStyle(fontSize: 12.5, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
