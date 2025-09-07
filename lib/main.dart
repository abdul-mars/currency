import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'converter_screen.dart';

void main() {
  runApp(const CurrencyConverterApp());
}

class CurrencyConverterApp extends StatelessWidget {
  const CurrencyConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Currency Converter',
      debugShowCheckedModeBanner: false, // Remove debug banner
      theme: ThemeData(
        // Our custom color scheme - Dark Blue and Orange
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B365D), // Dark Blue
          primary: const Color(0xFF1B365D), // Dark Blue
          secondary: const Color(0xFFFF8C00), // Orange
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        // Custom app bar theme
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B365D),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        // Custom elevated button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF8C00), // Orange
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const SplashScreen(), // Start with splash screen
    );
  }
}
