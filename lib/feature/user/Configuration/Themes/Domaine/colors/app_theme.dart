import 'package:flutter/material.dart';

class AppThemes {
  // =====================================================
  // 🔵 BLUE WATER
  // =====================================================
  static ThemeData blueWater = _baseTheme(
    primary: Colors.blue.shade700,
    secondary: Colors.cyan,
    surface: Colors.blue.shade50,
    fontFamily: 'Roboto',
    brightness: Brightness.light,
  );

  // =====================================================
  // 🔥 RED FIRE
  // =====================================================
  static ThemeData redFire = _baseTheme(
    primary: Colors.red.shade900,
    secondary: const Color.fromARGB(255, 255, 149, 0),
    surface: Colors.red.shade50,
    fontFamily: 'Oswald',
    brightness: Brightness.light,
  );

  // =====================================================
  // 🌿 GREEN FOREST
  // =====================================================
  static ThemeData greenForest = _baseTheme(
    primary: Color.fromARGB(255, 5, 194, 27),//Colors.green.shade800,
    secondary:  Color.fromARGB(255, 163, 221, 62),//Colors.lime,
    surface: Colors.green.shade50,
    fontFamily: 'Montserrat',
    brightness: Brightness.light,
  );


  // =====================================================
  // 🌕 YELLOW BLEACH
  // =====================================================
  static ThemeData yellowBleach = _baseTheme(
    primary: Colors.yellow.shade800,
    secondary: Colors.amber,
    surface: Colors.yellow.shade50,
    fontFamily: 'Lato',
    brightness: Brightness.light,
  );

  // =====================================================
  // 🟣 PURPLE TOP
  // =====================================================
  static ThemeData purpleTop = _baseTheme(
    primary: const Color.fromARGB(255, 158, 42, 208),
    secondary: const Color.fromARGB(255, 181, 77, 255),
    surface: Colors.purple.shade50,
    fontFamily: 'Poppins',
    brightness: Brightness.light,
  );

  // =====================================================
  // 🌞 LIGHT
  // =====================================================
  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
  );

  // =====================================================
  // 🌙 DARK
  // =====================================================
  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.black,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
    ),
  );

  // =====================================================
  // 🧠 BASE (FACTORY INTERNE)
  // =====================================================
  static ThemeData _baseTheme({
    required Color primary,
    required Color secondary,
    required Color surface,
    required String fontFamily,
    required Brightness brightness,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,

      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        primary: primary,
        secondary: secondary,
        surface: surface,
      ),

      scaffoldBackgroundColor: surface,

      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),

      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 16),
        titleLarge: TextStyle(fontWeight: FontWeight.bold),
      ),

      iconTheme: IconThemeData(color: primary),

      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: primary),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: secondary,
        foregroundColor: Colors.white,
      ),

      dividerColor: primary.withOpacity(0.2),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: primary,
        contentTextStyle: const TextStyle(color: Colors.white),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: primary,
        unselectedItemColor: Colors.grey,
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.all(primary),
      ),

      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.all(primary),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.all(secondary),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
      ),
    );
  }
}





