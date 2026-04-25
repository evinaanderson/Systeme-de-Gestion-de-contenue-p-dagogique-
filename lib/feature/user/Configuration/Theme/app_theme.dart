import 'package:flutter/material.dart';

class AppThemes {
  // Fonction de base pour éviter la répétition de code
  static ThemeData _createTheme({
    required Brightness brightness,
    required Color primary,
    required Color secondary,
    required Color surface,
    required String fontFamily,
  }) 
  
  {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily, //
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        primary: primary,
        secondary: secondary,
        surface: surface,
      ),
      
      // --- 20+ Paramètres de configuration ---
      
      scaffoldBackgroundColor: surface,
      
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),


      cardTheme: CardThemeData(
        color: surface,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),


      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),


      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(fontSize: 16),
        labelMedium: TextStyle(letterSpacing: 1.2),
      ),

      iconTheme: IconThemeData(color: primary, size: 24),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: primary)),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: secondary,
        foregroundColor: Colors.white,
      ),


      dividerColor: primary.withOpacity(0.2),
      // dialogTheme: DialogTheme(backgroundColor: surface, elevation: 10),
      
      snackBarTheme: SnackBarThemeData(backgroundColor: primary, actionTextColor: Colors.white),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: primary,
        unselectedItemColor: Colors.grey,
      ),

      // tabBarTheme: TabBarTheme(labelColor: primary, unselectedLabelColor: Colors.grey),
      listTileTheme: ListTileThemeData(iconColor: primary, textColor: Colors.black87),
      checkboxTheme: CheckboxThemeData(fillColor: WidgetStateProperty.all(primary)),
      radioTheme: RadioThemeData(fillColor: WidgetStateProperty.all(primary)),
      switchTheme: SwitchThemeData(thumbColor: WidgetStateProperty.all(secondary)),
      sliderTheme: SliderThemeData(activeTrackColor: primary, thumbColor: secondary),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),
    );
  }

  // --- Les 7 thèmes demandés ---
  static ThemeData get blueWater => _createTheme(
    brightness: Brightness.light,
    primary: Colors.blue.shade700,
    secondary: Colors.cyan,
    surface: Colors.blue.shade50,
    fontFamily: 'Roboto',
  );

  static ThemeData get redFire => _createTheme(
    brightness: Brightness.light,
    primary: Colors.red.shade900,
    secondary: Colors.orange,
    surface: Colors.red.shade50,
    fontFamily: 'Oswald',
  );

  static ThemeData get greenForest => _createTheme(
    brightness: Brightness.light,
    primary: Colors.green.shade800,
    secondary: Colors.lime,
    surface: Colors.green.shade50,
    fontFamily: 'Montserrat',
  );

  static ThemeData get yellowBleach => _createTheme(
    brightness: Brightness.light,
    primary: Colors.yellow.shade800,
    secondary: Colors.amber,
    surface: Colors.yellow.shade50,
    fontFamily: 'Lato',
  );

  static ThemeData get purpleTop => _createTheme(
    brightness: Brightness.light,
    primary: Colors.purple.shade700,
    secondary: Colors.deepPurpleAccent,
    surface: Colors.purple.shade50,
    fontFamily: 'Poppins',
  );

  static ThemeData get light => ThemeData.light(useMaterial3: true);
  
  static ThemeData get dark => ThemeData.dark(useMaterial3: true).copyWith(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
  );
  
}