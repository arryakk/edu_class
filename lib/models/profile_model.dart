import 'dart:typed_data';

class ProfileModel {
  final String id;
  final String fullName;
  final String nim;
  final String email;
  final String prodi;
  final String fakultas;
  final String? avatarUrl;
  final Uint8List? avatarBytes;
  final bool isDarkMode;

  const ProfileModel({
    required this.id,
    required this.fullName,
    required this.nim,
    required this.email,
    this.prodi = 'Teknik Informatika',
    this.fakultas = 'Fakultas Ilmu Komputer',
    this.avatarUrl,
    this.avatarBytes,
    this.isDarkMode = false,
  });

  ProfileModel copyWith({
    String? id,
    String? fullName,
    String? nim,
    String? email,
    String? prodi,
    String? fakultas,
    String? avatarUrl,
    Uint8List? avatarBytes,
    bool? isDarkMode,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nim: nim ?? this.nim,
      email: email ?? this.email,
      prodi: prodi ?? this.prodi,
      fakultas: fakultas ?? this.fakultas,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarBytes: avatarBytes ?? this.avatarBytes,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString() ?? 'demo-user-id',
      fullName: json['full_name']?.toString() ?? 'Mahasiswa TI',
      nim: json['student_id']?.toString() ?? json['nim']?.toString() ?? '2455011002',
      email: json['email']?.toString() ?? 'mahasiswa@educlass.ac.id',
      prodi: json['prodi']?.toString() ?? 'Teknik Informatika',
      fakultas: json['fakultas']?.toString() ?? 'Fakultas Ilmu Komputer',
      avatarUrl: json['avatar_url']?.toString(),
      isDarkMode: json['is_dark_mode'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'student_id': nim,
      'email': email,
      'prodi': prodi,
      'fakultas': fakultas,
      'avatar_url': avatarUrl,
      'is_dark_mode': isDarkMode,
    };
  }

  static const ProfileModel defaultProfile = ProfileModel(
    id: 'demo-user-ti2026',
    fullName: 'I Putu Arya Dipta Yudistira',
    nim: '2455011002',
    email: 'arya.dipta@educlass.ac.id',
    prodi: 'Teknik Informatika',
    fakultas: 'Fakultas Ilmu Komputer',
  );
}
