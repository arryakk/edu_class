import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/academic_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/class_provider.dart';
import 'providers/task_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/main_navigation_screen.dart';

// ValueNotifier untuk kompatibilitas jika dipanggil dari modul lain
final ValueNotifier<bool> isDemoUserLoggedIn = ValueNotifier<bool>(false);

// ============================================================================
// 1. ENTRY POINT & SUPABASE INITIALIZATION
// ============================================================================
// Kredensial dibaca dari --dart-define / --dart-define-from-file=.env.json
// atau fallback otomatis dari aset lokal gitignored assets/config/env.json.
const String _envSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _envSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<({String url, String key})> _loadSupabaseConfig() async {
  if (_envSupabaseUrl.isNotEmpty && _envSupabaseAnonKey.isNotEmpty) {
    return (url: _envSupabaseUrl, key: _envSupabaseAnonKey);
  }
  try {
    final raw = await rootBundle.loadString('assets/config/env.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final url = (decoded['SUPABASE_URL'] ?? '').toString().trim();
    final key = (decoded['SUPABASE_ANON_KEY'] ?? '').toString().trim();
    return (url: url, key: key);
  } catch (_) {
    return (url: '', key: '');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = await _loadSupabaseConfig();
  if (config.url.isNotEmpty && config.key.isNotEmpty) {
    try {
      await Supabase.initialize(
        url: config.url,
        publishableKey: config.key,
      );
    } catch (e) {
      debugPrint('Supabase initialization notice: $e');
    }
  } else {
    debugPrint(
      'Supabase config belum diset. Isi assets/config/env.json atau jalankan --dart-define-from-file=.env.json.',
    );
  }

  runApp(const EduClassApp());
}

// Global Getter Supabase Client (null-safe jika belum diinisialisasi)
SupabaseClient? get supabase {
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
}

// ============================================================================
// 2. ROOT APPLICATION & THEMEDATA (Material 3: Indigo & Slate Grey)
// ============================================================================
class EduClassApp extends StatelessWidget {
  const EduClassApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryIndigo = Colors.indigo;
    const Color scaffoldBgLight = Color(0xFFF8F9FA); // Soft Light Grey
    const Color scaffoldBgDark = Color(0xFF0F172A);  // Slate Dark
    const Color slateDark = Color(0xFF1E293B);
    const Color slateGrey = Color(0xFF64748B);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ClassProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => AcademicProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProv, _) {
          final isDark = authProv.profile.isDarkMode;

          return MaterialApp(
            title: 'EduClass',
            debugShowCheckedModeBanner: false,
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

            // -----------------------------------------------------------------
            // TEMA TERANG (LIGHT THEME)
            // -----------------------------------------------------------------
            theme: ThemeData(
              useMaterial3: true,
              typography: Typography.material2021(), // Menyamakan aturan pewarisan font
              colorScheme: ColorScheme.fromSeed(
                seedColor: primaryIndigo,
                primary: primaryIndigo,
                surface: Colors.white,
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: scaffoldBgLight,
              appBarTheme: const AppBarTheme(
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.white,
                foregroundColor: slateDark,
                centerTitle: false,
              ),
              cardTheme: CardThemeData(
                elevation: 1.5,
                shadowColor: Colors.black.withValues(alpha: 0.06),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Colors.white,
                margin: EdgeInsets.zero,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryIndigo,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: primaryIndigo.withValues(alpha: 0.3),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    inherit: true, // Garansi inherit aman saat interpolasi
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryIndigo,
                  side: const BorderSide(color: primaryIndigo, width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    inherit: true, // Garansi inherit aman saat interpolasi
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              textTheme: const TextTheme(
                titleLarge: TextStyle(
                  inherit: true,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: slateDark,
                ),
                titleMedium: TextStyle(
                  inherit: true,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: slateDark,
                ),
                bodyMedium: TextStyle(
                  inherit: true,
                  fontSize: 14,
                  color: slateGrey,
                ),
              ),
            ),

            // -----------------------------------------------------------------
            // TEMA GELAP (DARK THEME)
            // -----------------------------------------------------------------
            darkTheme: ThemeData(
              useMaterial3: true,
              typography: Typography.material2021(), // Menyamakan aturan pewarisan font
              colorScheme: ColorScheme.fromSeed(
                seedColor: primaryIndigo,
                primary: const Color(0xFF818CF8),
                surface: const Color(0xFF1E293B),
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: scaffoldBgDark,
              appBarTheme: const AppBarTheme(
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Color(0xFF1E293B),
                foregroundColor: Colors.white,
                centerTitle: false,
              ),
              cardTheme: CardThemeData(
                elevation: 1.5,
                shadowColor: Colors.black.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: const Color(0xFF1E293B),
                margin: EdgeInsets.zero,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    inherit: true,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF818CF8),
                  side: const BorderSide(color: Color(0xFF818CF8), width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    inherit: true,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              textTheme: const TextTheme(
                titleLarge: TextStyle(
                  inherit: true,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                titleMedium: TextStyle(
                  inherit: true,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                bodyMedium: TextStyle(
                  inherit: true,
                  fontSize: 14,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),

            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

// ============================================================================
// 3. AUTH GATE & ANIMATED LOADING SPLASH
// ============================================================================
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _showSplash = true;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 1850), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProv, _) {
        final Widget target = _showSplash
            ? const _EduClassLoadingSplash(key: ValueKey('loading-splash'))
            : (authProv.isAuthenticated
                ? const MainNavigationScreen(key: ValueKey('main-nav'))
                : const AuthScreen(key: ValueKey('auth-screen')));

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 480),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1.0).animate(animation),
                child: child,
              ),
            );
          },
          child: target,
        );
      },
    );
  }
}

class _EduClassLoadingSplash extends StatefulWidget {
  const _EduClassLoadingSplash({super.key});

  @override
  State<_EduClassLoadingSplash> createState() => _EduClassLoadingSplashState();
}

class _EduClassLoadingSplashState extends State<_EduClassLoadingSplash>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _pulseController;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.72, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _textFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.32, 1.0, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.32, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E1B4B),
              Color(0xFF312E81),
              Color(0xFF4338CA),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 170,
                    height: 170,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Pulsing concentric glow rings
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) {
                            final t1 = _pulseController.value;
                            final t2 = (_pulseController.value + 0.5) % 1.0;
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                _buildPulseRing(t1),
                                _buildPulseRing(t2),
                              ],
                            );
                          },
                        ),
                        // Floating Logo Card
                        FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Container(
                              width: 104,
                              height: 104,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 28,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'assets/images/logo_mark.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FadeTransition(
                    opacity: _textFade,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Column(
                        children: [
                          const Text(
                            'EduClass',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ruang Kelas Digital',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 36),
                          SizedBox(
                            width: 180,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                minHeight: 5,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFFA5B4FC),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Menyiapkan ruang kelas digital...',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.75),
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

  Widget _buildPulseRing(double progress) {
    final size = 104.0 + (62.0 * progress);
    final opacity = (1.0 - progress) * 0.35;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 2.0,
        ),
      ),
    );
  }
}