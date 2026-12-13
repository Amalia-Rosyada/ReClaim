import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'theme_controller.dart';
import 'theme/app_theme.dart';

import 'screen/splash_screen.dart';
import 'screen/login_screen.dart';
import 'screen/register_screen.dart';
import 'screen/home_screen.dart';
import 'screen/search_screen.dart';
import 'screen/add_report_screen.dart';
import 'screen/notification_screen.dart';
import 'screen/profile_screen.dart';
import 'screen/location_screen.dart';
import 'screen/report_history_screen.dart';
import 'screen/settings_screen.dart';
import 'screen/help_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase dengan penanganan error.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('Firebase berhasil diinisialisasi.');
  } catch (e, stackTrace) {
    debugPrint('GAGAL INISIALISASI FIREBASE: $e');
    debugPrint('$stackTrace');
  }

  // Tetap menjalankan aplikasi agar Splash Screen bisa muncul.
  runApp(const ReClaimApp());
}

class ReClaimApp extends StatefulWidget {
  const ReClaimApp({super.key});

  @override
  State<ReClaimApp> createState() => _ReClaimAppState();
}

class _ReClaimAppState extends State<ReClaimApp> {
  // Pengelola tema aplikasi.
  final ThemeController _themeController = ThemeController();

  @override
  void initState() {
    super.initState();

    // Memuat pilihan tema yang sebelumnya disimpan.
    _themeController.loadTheme();
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ReClaim',

          // Tema Terang.
          theme: AppTheme.lightTheme,

          // Tema Gelap.
          darkTheme: AppTheme.darkTheme,

          // Mengikuti pilihan tema pengguna.
          themeMode: _themeController.themeMode,

          initialRoute: '/',

          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/location': (context) => const LocationScreen(),
            '/home': (context) => const HomeScreen(),
            '/search': (context) => const SearchScreen(),
            '/add-report': (context) => const AddReportScreen(),
            '/notification': (context) => const NotificationScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/report-history': (context) => const ReportHistoryScreen(),
            '/settings': (context) => SettingsScreen(
              themeController: _themeController,
            ),
            '/help': (context) => const HelpScreen(),
          },
        );
      },
    );
  }
}
