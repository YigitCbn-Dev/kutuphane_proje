import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'providers/collection_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/achievement_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase ve Tarih formatlarını başlatıyoruz
  await Firebase.initializeApp();
  await initializeDateFormatting('tr_TR', null);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
        // CollectionProvider'ı temiz bir şekilde başlatıyoruz.
        // Veri çekme işlemini (fetchItems) HomeScreen içinde mühürledik.
        ChangeNotifierProvider(create: (_) => CollectionProvider()),
      ],
      child: const RavenLibraryApp(),
    ),
  );
}

class RavenLibraryApp extends StatelessWidget {
  const RavenLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Raven's Vault",
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F041A),
        primaryColor: Colors.deepPurpleAccent,

        // Genel Metin Teması
        textTheme: const TextTheme(
          displayLarge: TextStyle(letterSpacing: -0.5, fontWeight: FontWeight.bold, color: Colors.white),
          titleLarge: TextStyle(letterSpacing: 1.2, fontWeight: FontWeight.w600, color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),

        // AppBar Teması (Mistik ve Saydam)
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
          ),
        ),

        // Renk Şeması ve Material 3 Uyumu
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
          secondary: Colors.deepPurpleAccent,
          surface: const Color(0xFF1E0B36),
          onSurface: Colors.white,
        ),

        // Buton Temaları
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurpleAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 5,
          ),
        ),

        useMaterial3: true,
      ),

      // Giriş Rotası
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}