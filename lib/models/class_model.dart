import 'package:flutter/material.dart';

class ClassModel {
  final String id;
  final String name;
  final String code; // Token Kelas (misal: MOBILE-2026, BASDAT-2026)
  final String lecturer;
  final String room;
  final String semester;
  final String description;
  final List<Color> gradientColors;

  const ClassModel({
    required this.id,
    required this.name,
    required this.code,
    required this.lecturer,
    required this.room,
    required this.semester,
    this.description = 'Kelas perkuliahan aktif semester ini.',
    this.gradientColors = const [Color(0xFF3949AB), Color(0xFF5E35B1)],
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json['id']?.toString() ?? 'cls-${json['code']}',
      name: json['name']?.toString() ?? 'Nama Kelas',
      code: json['code']?.toString() ?? '',
      lecturer: json['lecturer']?.toString() ?? 'Dosen Pengampu',
      room: json['room']?.toString() ?? 'Ruang Kelas',
      semester: json['semester']?.toString() ?? 'Semester 2026',
      description: json['description']?.toString() ?? 'Mata kuliah e-learning',
      gradientColors: const [Color(0xFF3949AB), Color(0xFF5E35B1)],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'lecturer': lecturer,
      'room': room,
      'semester': semester,
      'description': description,
    };
  }

  static const List<ClassModel> defaultMasterClasses = [
    ClassModel(
      id: 'cls-mob-2026',
      name: 'Pemrograman Mobile - TI 2026',
      code: 'MOBILE-2026',
      lecturer: 'Dr. Ir. Hendra Wijaya, M.T.',
      room: 'Lab Komputer 03',
      semester: 'Semester Ganjil 2026',
      description: 'Pengembangan aplikasi mobile modern cross-platform dengan Flutter dan Supabase.',
      gradientColors: [Color(0xFF3949AB), Color(0xFF5E35B1)],
    ),
    ClassModel(
      id: 'cls-basdat-2026',
      name: 'Basis Data Lanjut',
      code: 'BASDAT-2026',
      lecturer: 'Siti Rahmawati, S.Kom., M.Cs.',
      room: 'Lab Database 02',
      semester: 'Semester Ganjil 2026',
      description: 'Perancangan skema relasional, optimasi query SQL, normalisasi, dan transaksi ACID.',
      gradientColors: [Color(0xFF0D9488), Color(0xFF0284C7)],
    ),
    ClassModel(
      id: 'cls-jarkom-2026',
      name: 'Jaringan Komputer & Cloud',
      code: 'JARKOM-2026',
      lecturer: 'Ahmad Fauzi, M.Kom.',
      room: 'Lab Jaringan 01',
      semester: 'Semester Ganjil 2026',
      description: 'Topologi jaringan, routing TCP/IP, keamanan jaringan, dan pengenalan arsitektur cloud.',
      gradientColors: [Color(0xFFEA580C), Color(0xFFC026D3)],
    ),
    ClassModel(
      id: 'cls-ai-2026',
      name: 'Kecerdasan Buatan & ML',
      code: 'AI-2026',
      lecturer: 'Prof. Budi Santoso, Ph.D.',
      room: 'Lab Riset AI 04',
      semester: 'Semester Ganjil 2026',
      description: 'Dasar machine learning, deep learning, NLP, dan implementasi algoritma prediktif.',
      gradientColors: [Color(0xFF6366F1), Color(0xFFEC4899)],
    ),
  ];
}
