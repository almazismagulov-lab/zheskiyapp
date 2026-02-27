// =============================================================
// main.dart — Точка входа. Supabase инициализация + роутинг
//
// !! ВАЖНО: замените SUPABASE_URL и SUPABASE_ANON_KEY
//    на свои значения из Supabase Dashboard → Settings → API
// =============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/auth_provider.dart';
import 'providers/ticket_provider.dart';
import 'providers/user_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';

// ──────────────────────────────────────────────────────────────
// 🔑 КОНФИГУРАЦИЯ SUPABASE
// Получить на: supabase.com → ваш проект → Settings → API
// ──────────────────────────────────────────────────────────────
const _supabaseUrl  = '';
const _supabaseKey  = '';
// ──────────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Инициализация Supabase
  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseKey,
  );

  runApp(const MiniHelpDeskApp());
}

class MiniHelpDeskApp extends StatelessWidget {
  const MiniHelpDeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'HelpDesk',
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        // Роутинг в зависимости от статуса авторизации
        home: Consumer<AuthProvider>(
          builder: (_, auth, __) {
            switch (auth.status) {
              case AuthStatus.loading:
                return const _SplashScreen();
              case AuthStatus.authenticated:
                return const HomeScreen();
              case AuthStatus.unauthenticated:
                return const LoginScreen();
            }
          },
        ),
      ),
    );
  }

  ThemeData _theme() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF7C6FF7),
          secondary: const Color(0xFF4ECDC4),
          surface: const Color(0xFF1A1D2E),
          onSurface: Colors.white,
          error: const Color(0xFFFF6B6B),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F1120),
        cardTheme: CardThemeData(
          elevation: 0,
          color: const Color(0xFF1A1D2E),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF2E3250))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF2E3250))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: Color(0xFF7C6FF7), width: 2)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: Color(0xFFFF6B6B))),
          filled: true,
          fillColor: const Color(0xFF1A1D2E),
          labelStyle: const TextStyle(color: Color(0xFF8890B5)),
          hintStyle: const TextStyle(color: Color(0xFF4A5070)),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF7C6FF7),
          foregroundColor: Colors.white,
          elevation: 8,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF252840),
          contentTextStyle: const TextStyle(color: Colors.white),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),
      );
}

// Сплэш-экран пока проверяем сессию
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0F1120),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF7C6FF7)),
            SizedBox(height: 20),
            Text('Загрузка...',
                style: TextStyle(color: Color(0xFF4A5070), fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
