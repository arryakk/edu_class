import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _introController;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _cardFade;
  late Animation<Offset> _cardSlide;

  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController = TextEditingController();

  final TextEditingController _regNameController = TextEditingController();
  final TextEditingController _regEmailController = TextEditingController();
  final TextEditingController _regPasswordController = TextEditingController();

  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _regFormKey = GlobalKey<FormState>();

  bool _obscureLoginPassword = true;
  bool _obscureRegPassword = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );
    _cardFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
      ),
    );
    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNameController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  String _parseAuthErrorMessage(String rawError) {
    debugPrint('Auth error detail: $rawError');
    final lower = rawError.toLowerCase();

    if (lower.contains('invalid_credentials') ||
        lower.contains('invalid login credentials')) {
      return 'Email tidak ditemukan atau kata sandi salah. Silakan periksa kembali!';
    } else if (lower.contains('email_address_invalid') ||
        lower.contains('email address is invalid')) {
      return 'Format email tidak valid atau ditolak oleh server.';
    } else if (lower.contains('user_already_exists') ||
        lower.contains('already registered')) {
      return 'Email ini sudah terdaftar. Silakan pindah ke tab Masuk (Login).';
    } else if (lower.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk email Anda.';
    } else if (lower.contains('failed host lookup') ||
        lower.contains('no address associated with hostname')) {
      return kDebugMode
          ? 'DNS/Host Supabase tidak ditemukan. Pastikan internet emulator/HP aktif & project Supabase tidak di-pause.\n($rawError)'
          : 'Server Supabase tidak dapat dijangkau. Periksa koneksi internet Anda.';
    } else if (lower.contains('handshakeexception') ||
        lower.contains('certificate')) {
      return 'Gagal verifikasi SSL server. Periksa tanggal & jam perangkat/emulator Anda.';
    } else if (lower.contains('timed out') || lower.contains('timeout')) {
      return 'Koneksi ke server timeout. Periksa kestabilan internet Anda.';
    } else if (lower.contains('network') ||
        lower.contains('socketexception') ||
        lower.contains('clientexception')) {
      return kDebugMode
          ? 'Gagal terhubung ke server.\n($rawError)'
          : 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
    }

    return rawError;
  }

  Future<void> _handleLogin() async {
    if (!_loginFormKey.currentState!.validate()) return;

    try {
      final authProv = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProv.login(
        _loginEmailController.text.trim(),
        _loginPasswordController.text.trim(),
      );

      if (!success && mounted) {
        final errText = authProv.errorMessage ?? 'Gagal login.';
        _showErrorSnackBar(_parseAuthErrorMessage(errText));
      }
    } on AuthException catch (e) {
      _showErrorSnackBar(_parseAuthErrorMessage(e.message));
    } catch (e) {
      _showErrorSnackBar('Terjadi kesalahan yang tidak terduga saat masuk.');
    }
  }

  Future<void> _handleRegister() async {
    if (!_regFormKey.currentState!.validate()) return;

    try {
      final authProv = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProv.register(
        _regEmailController.text.trim(),
        _regPasswordController.text.trim(),
        _regNameController.text.trim(),
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pendaftaran berhasil! Akun Anda siap digunakan.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } else if (mounted) {
        final errText = authProv.errorMessage ?? 'Gagal mendaftar.';
        _showErrorSnackBar(_parseAuthErrorMessage(errText));
      }
    } on AuthException catch (e) {
      _showErrorSnackBar(_parseAuthErrorMessage(e.message));
    } catch (e) {
      _showErrorSnackBar('Terjadi kesalahan yang tidak terduga saat mendaftar.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProv = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Brand Logo & Title
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Column(
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.indigo.withValues(alpha: 0.18),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo_mark.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'EduClass',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF1E293B),
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Ruang Kelas Digital',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Animated Main Card & Demo Button
                  FadeTransition(
                    opacity: _cardFade,
                    child: SlideTransition(
                      position: _cardSlide,
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // TabBar (Masuk / Daftar)
                                Container(
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(color: Color(0xFFF1F5F9)),
                                    ),
                                  ),
                                  child: TabBar(
                                    controller: _tabController,
                                    labelColor: Colors.indigo,
                                    unselectedLabelColor: const Color(0xFF94A3B8),
                                    indicatorColor: Colors.indigo,
                                    indicatorWeight: 3,
                                    labelStyle: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                    tabs: const [
                                      Tab(text: 'Masuk (Login)'),
                                      Tab(text: 'Daftar Akun Baru'),
                                    ],
                                  ),
                                ),

                                // Form content
                                Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: SizedBox(
                                    height: 320,
                                    child: TabBarView(
                                      controller: _tabController,
                                      children: [
                                        _buildLoginForm(authProv),
                                        _buildRegisterForm(authProv),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Demo User Button
                          OutlinedButton.icon(
                            onPressed: () => authProv.loginAsDemoUser(),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.indigo, width: 1.5),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.flash_on_rounded, color: Colors.indigo),
                            label: const Text(
                              'Masuk Mode Tamu / Demo Aplikasi',
                              style: TextStyle(
                                color: Colors.indigo,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(AuthProvider authProv) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          TextFormField(
            controller: _loginEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email Mahasiswa',
              hintText: 'mahasiswa@educlass.ac.id',
              prefixIcon: const Icon(Icons.email_outlined, color: Colors.indigo),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
            ),
            validator: (v) =>
                v == null || !v.contains('@') ? 'Masukkan email yang valid' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _loginPasswordController,
            obscureText: _obscureLoginPassword,
            decoration: InputDecoration(
              labelText: 'Kata Sandi',
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.indigo),
              suffixIcon: IconButton(
                icon: Icon(_obscureLoginPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
                onPressed: () =>
                    setState(() => _obscureLoginPassword = !_obscureLoginPassword),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
            ),
            validator: (v) =>
                v == null || v.length < 6 ? 'Password minimal 6 karakter' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: authProv.isLoading ? null : _handleLogin,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: authProv.isLoading
                  ? const Row(
                      key: ValueKey('loading_login'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Memproses...',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Masuk ke EduClass',
                      key: ValueKey('text_login'),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(AuthProvider authProv) {
    return Form(
      key: _regFormKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _regNameController,
              decoration: InputDecoration(
                labelText: 'Nama Lengkap Mahasiswa',
                prefixIcon: const Icon(Icons.person_outline, color: Colors.indigo),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _regEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email_outlined, color: Colors.indigo),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) =>
                  v == null || !v.contains('@') ? 'Masukkan email valid' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _regPasswordController,
              obscureText: _obscureRegPassword,
              decoration: InputDecoration(
                labelText: 'Kata Sandi',
                prefixIcon: const Icon(Icons.lock_outline, color: Colors.indigo),
                suffixIcon: IconButton(
                  icon: Icon(_obscureRegPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                  onPressed: () =>
                      setState(() => _obscureRegPassword = !_obscureRegPassword),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) =>
                  v == null || v.length < 6 ? 'Password minimal 6 karakter' : null,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: authProv.isLoading ? null : _handleRegister,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: authProv.isLoading
                    ? const Row(
                        key: ValueKey('loading_reg'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Mendaftarkan...',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : const Text(
                        'Buat Akun Mahasiswa',
                        key: ValueKey('text_reg'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}