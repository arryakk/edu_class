import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/profile_model.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _nimController;
  late TextEditingController _prodiController;
  late TextEditingController _fakultasController;

  bool _isSaving = false;
  ProfileModel? _lastSyncedProfile;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<AuthProvider>(context, listen: false).profile;
    _lastSyncedProfile = profile;
    _nameController = TextEditingController(text: profile.fullName);
    _nimController = TextEditingController(text: profile.nim);
    _prodiController = TextEditingController(text: profile.prodi);
    _fakultasController = TextEditingController(text: profile.fakultas);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Memastikan nilai Form Controller selalu sinkron dengan data profil AuthProvider/Supabase terbaru
    final profile = Provider.of<AuthProvider>(context).profile;
    if (_lastSyncedProfile != profile && !_isSaving) {
      _lastSyncedProfile = profile;
      _nameController.text = profile.fullName;
      _nimController.text = profile.nim;
      _prodiController.text = profile.prodi;
      _fakultasController.text = profile.fakultas;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _prodiController.dispose();
    _fakultasController.dispose();
    super.dispose();
  }

  /// Modal Bottom Sheet: Pilihan Kamera HP vs Galeri
  void _showPhotoSourceBottomSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Text(
              'Ganti Foto Profil',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                inherit: true,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pilih sumber foto dari kamera perangkat atau galeri Anda:',
              style: theme.textTheme.bodySmall?.copyWith(
                color: const Color(0xFF64748B),
                inherit: true,
              ),
            ),
            const SizedBox(height: 18),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              tileColor: theme.brightness == Brightness.dark
                  ? Colors.white10
                  : const Color(0xFFF8FAFC),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.indigo.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Colors.indigo),
              ),
              title: Text(
                'Ambil Foto via Kamera',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  inherit: true,
                ),
              ),
              subtitle: Text(
                'Buka kamera native HP dan potret foto baru',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF64748B),
                  inherit: true,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(ImageSource.camera);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              tileColor: theme.brightness == Brightness.dark
                  ? Colors.white10
                  : const Color(0xFFF8FAFC),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D9488).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.photo_library_rounded, color: Color(0xFF0D9488)),
              ),
              title: Text(
                'Pilih Foto dari Galeri',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  inherit: true,
                ),
              ),
              subtitle: Text(
                'Pilih gambar dari album / penyimpanan perangkat',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF64748B),
                  inherit: true,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 600,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();
        if (mounted) {
          final authProv = Provider.of<AuthProvider>(context, listen: false);
          authProv.setAvatarBytes(bytes);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(source == ImageSource.camera
                      ? 'Foto berhasil diambil dari kamera!'
                      : 'Foto berhasil dipilih dari galeri!'),
                ],
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final authProv = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProv.updateProfile(
      fullName: _nameController.text.trim(),
      nim: _nimController.text.trim(),
      prodi: _prodiController.text.trim(),
      fakultas: _fakultasController.text.trim(),
    );

    if (mounted) {
      setState(() => _isSaving = false);
      if (success) {
        _lastSyncedProfile = authProv.profile;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data profil berhasil disimpan!'),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProv.errorMessage ?? 'Gagal menyimpan profil.'),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProv = Provider.of<AuthProvider>(context);
    final classProv = Provider.of<ClassProvider>(context);
    final profile = authProv.profile;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Profil Mahasiswa',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            inherit: true,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.indigo),
            tooltip: 'Pengaturan Aplikasi',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Card Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF312E81), Color(0xFF4F46E5), Color(0xFF7E22CE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: _showPhotoSourceBottomSheet,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 46,
                            backgroundColor: const Color(0xFF6366F1),
                            backgroundImage: profile.avatarBytes != null
                                ? MemoryImage(profile.avatarBytes!)
                                : null,
                            child: profile.avatarBytes == null
                                ? Text(
                                    profile.fullName.isNotEmpty
                                        ? profile.fullName[0].toUpperCase()
                                        : 'M',
                                    style: const TextStyle(
                                      inherit: true,
                                      color: Colors.white,
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 4,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _showPhotoSourceBottomSheet,
                            child: const Padding(
                              padding: EdgeInsets.all(9.0),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                color: Colors.indigo,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile.fullName,
                    style: const TextStyle(
                      inherit: true,
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    authProv.userEmail,
                    style: const TextStyle(
                      inherit: true,
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${classProv.joinedClasses.length} Kelas Aktif Diikuti',
                      style: const TextStyle(
                        inherit: true,
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form Fields
            Form(
              key: _formKey,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: theme.brightness == Brightness.dark
                        ? Colors.white12
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Data Identitas Mahasiswa',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        inherit: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      style: theme.textTheme.bodyMedium?.copyWith(inherit: true),
                      decoration: InputDecoration(
                        labelText: 'Nama Lengkap Mahasiswa',
                        prefixIcon: const Icon(Icons.person_rounded, color: Colors.indigo),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nimController,
                      style: theme.textTheme.bodyMedium?.copyWith(inherit: true),
                      decoration: InputDecoration(
                        labelText: 'Nomor Induk Mahasiswa (NIM)',
                        prefixIcon: const Icon(Icons.badge_rounded, color: Colors.indigo),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'NIM tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _prodiController,
                      style: theme.textTheme.bodyMedium?.copyWith(inherit: true),
                      decoration: InputDecoration(
                        labelText: 'Program Studi',
                        prefixIcon: const Icon(Icons.school_rounded, color: Colors.indigo),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _fakultasController,
                      style: theme.textTheme.bodyMedium?.copyWith(inherit: true),
                      decoration: InputDecoration(
                        labelText: 'Fakultas',
                        prefixIcon: const Icon(Icons.account_balance_rounded, color: Colors.indigo),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveProfile,
                        icon: const Icon(Icons.save_rounded),
                        label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Perubahan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Settings Tile
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.brightness == Brightness.dark
                      ? Colors.white12
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.settings_suggest_rounded, color: Colors.indigo),
                ),
                title: Text(
                  'Pengaturan Aplikasi',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    inherit: true,
                  ),
                ),
                subtitle: Text(
                  'Mode tema gelap, notifikasi, & sinkronisasi',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    inherit: true,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsScreen()),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}