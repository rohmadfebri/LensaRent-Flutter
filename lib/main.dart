// main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/app_data.dart';
import 'screens/welcome_screen.dart';

const Color primaryBlue = Color(0xFF4169F5);
const Color backgroundColor = Color(0xFFF4F5F8);
const Color textColor = Color(0xFF202431);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  AppData.userName =
      prefs.getString('profile_name') ?? 'Administrator';

  AppData.profileImage =
      prefs.getString('profile_image');

  runApp(const RentalKameraApp());
}

class RentalKameraApp extends StatelessWidget {
  const RentalKameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LensaRent',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,

        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: primaryBlue,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: backgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
        ),
      ),

      home: const WelcomeScreen(),
    );
  }
}