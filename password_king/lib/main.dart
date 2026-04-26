import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/account_provider.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AccountProvider()..loadAccounts(),
      child: MaterialApp(
        title: 'Password King',
        debugShowCheckedModeBanner: false,
theme: ThemeData(
  primarySwatch: Colors.orange,
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFF1E1E1E),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF141414),
    foregroundColor: Colors.white,
    elevation: 0,
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFFFFFFFF)),           // Bianco puro
    bodyMedium: TextStyle(color: Color(0xFFEEEEEE)),         // Quasi bianco
    titleMedium: TextStyle(color: Color(0xFFFFB74D)),         // Arancione chiaro per titoli
    labelLarge: TextStyle(color: Colors.white),
  ),
  listTileTheme: const ListTileThemeData(
    textColor: Color(0xFFEEEEEE),
    subtitleTextStyle: TextStyle(color: Color(0xFFBBBBBB)),
    iconColor: Color(0xFFFFB74D),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF2A2A2A),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.orangeAccent, width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.orange, width: 2.5),
    ),
    labelStyle: const TextStyle(color: Colors.orangeAccent),
    hintStyle: const TextStyle(color: Colors.grey),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.orange,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Colors.orange,
    foregroundColor: Colors.white,
  ),
),
        home: const LoginScreen(),
      ),
    );
  }
}