import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';
import 'screens/plants_screen.dart';
import 'services/auth_service.dart';

class App extends StatelessWidget {
  App({super.key});

  final authService = AuthService();

  @override
  Widget build(BuildContext context) {
    const pinkSalt = Color(0xFFF8CDC7);
    const chive = Color(0xFF4A5335);
    const softCard = Color(0xFFFBE3DE);

    return MaterialApp(
      title: 'PlantCare',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pinkSalt,
        colorScheme: ColorScheme.fromSeed(
          seedColor: chive,
          brightness: Brightness.light,
          primary: chive,
          secondary: pinkSalt,
          surface: softCard,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8CDC7),
          foregroundColor: Color(0xFF4A5335),
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: softCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.45),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: chive),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: chive.withOpacity(0.4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: chive, width: 1.5),
          ),
          prefixIconColor: chive,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: chive,
            foregroundColor: pinkSalt,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: chive,
          foregroundColor: pinkSalt,
        ),
        iconTheme: const IconThemeData(
          color: chive,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(color: chive),
          headlineMedium: TextStyle(color: chive),
          titleLarge: TextStyle(color: chive, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: chive, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: chive),
          bodyMedium: TextStyle(color: chive),
        ),
      ),
      home: StreamBuilder(
        stream: authService.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;
          if (user == null) {
            return AuthScreen(authService: authService);
          }

          return const PlantsScreen();
        },
      ),
    );
  }
}