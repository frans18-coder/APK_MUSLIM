import 'package:flutter/material.dart';
import 'package:muslim_app/services/gemini_service.dart';
import 'package:muslim_app/services/kiblat_service.dart';
import 'package:muslim_app/view/kiblat_page.dart';
import 'package:muslim_app/viewmodel/asmaul_husna_view_model.dart';
import 'package:provider/provider.dart';

import 'home_navigation.dart';
import 'repository/doa_repository.dart';
import 'repository/surat_repository.dart';
import 'repository/shalat_repository.dart';
import 'repository/kiblat_repository.dart';
import 'repository/chat_repository.dart';
import 'viewmodel/doa_view_model.dart';
import 'viewmodel/surat_view_model.dart';
import 'viewmodel/shalat_view_model.dart';
import 'viewmodel/kiblat_view_model.dart';
import 'viewmodel/catatan_ramadhan_view_model.dart';
import 'viewmodel/chat_view_model.dart';
import 'services/gemini_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase Auth bypassed for Offline App

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Auth session bypassed

    return MultiProvider(
      providers: [
        // ===== GEMINI & CHAT =====
        Provider<GeminiService>(
          create: (_) =>
              GeminiService(apiKey: 'AIzaSyBAE00Nh8wGlBWnv5Fe-jnwXPuYtgEOTYQ'),
        ),
        Provider<ChatRepository>(
          create: (context) => ChatRepository(context.read<GeminiService>()),
        ),
        ChangeNotifierProvider<ChatViewModel>(
          create: (context) => ChatViewModel(context.read<ChatRepository>()),
        ),

        // ===== DOA =====
        Provider<DoaRepository>(create: (_) => DoaRepository()),
        ChangeNotifierProvider<DoaViewModel>(
          create: (context) => DoaViewModel(context.read<DoaRepository>()),
        ),

        // ===== SURAT =====
        Provider<SuratRepository>(create: (_) => SuratRepository()),
        ChangeNotifierProvider<SuratViewModel>(
          create: (context) => SuratViewModel(context.read<SuratRepository>()),
        ),

        // ===== SHALAT =====
        Provider<ShalatRepository>(create: (_) => ShalatRepository()),
        ChangeNotifierProvider<ShalatViewModel>(
          create: (context) =>
              ShalatViewModel(context.read<ShalatRepository>()),
        ),

        // ===== KIBLAT =====
        // Repository
        Provider<QiblaRepository>(create: (_) => QiblaRepository()),
        // Service (dengan dispose)
        Provider<CompassService>(
          create: (_) => CompassService(),
          dispose: (_, service) => service.dispose(),
        ),

        // ViewModel
        ChangeNotifierProvider<QiblaViewModel>(
          create: (context) => QiblaViewModel(),
        ),

        ChangeNotifierProvider(create: (_) => AsmaulHusnaViewModel()),

        // ===== AUTH BYPASSED =====
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Muslim App',
        theme: _buildTheme(),
        home: const HomeNavigation(),
        routes: _buildRoutes(),
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      primaryColor: const Color(0xFF2B6584), // Deep Slate Blue
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF2B6584),
        secondary: Color(0xFF2ECC71), // Green Accent
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF1F6F9), // Light background
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF2B6584),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF2B6584), // Slate Blue Cards
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2B6584),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 45),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2B6584), width: 2),
        ),
      ),
      iconTheme: const IconThemeData(
        color: Colors.white,
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Color(0xFF333333)),
        bodyLarge: TextStyle(color: Color(0xFF1A1A1D)),
        titleLarge: TextStyle(color: Color(0xFF2B6584)),
      ),
    );
  }

  Map<String, WidgetBuilder> _buildRoutes() {
    return {
      '/kiblat': (context) => const QiblaView(),
      // Tambahkan route lain jika diperlukan
    };
  }
}