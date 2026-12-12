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
// 3. AUTH GATE (SWITCHER AUTH PAGE VS MAIN NAVIGATION)
// ============================================================================
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProv, _) {
        if (authProv.isAuthenticated) {
          return const MainNavigationScreen();
        }
        return const AuthScreen();
      },
    );
  }
}