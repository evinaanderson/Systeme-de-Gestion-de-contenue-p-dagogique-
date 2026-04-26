import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Domaine/colors/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppearanceController {

  static final AppearanceController _instance = AppearanceController._internal();

  factory AppearanceController() => _instance;
  AppearanceController._internal();

  final ValueNotifier<String> theme = ValueNotifier('light');
  final ValueNotifier<String> font = ValueNotifier('Poppins');
  final ValueNotifier<String> language = ValueNotifier('fr');

  // ================= LOAD =================
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    theme.value = prefs.getString('theme') ?? 'light';
    font.value = prefs.getString('font') ?? 'Poppins';
    language.value = prefs.getString('lang') ?? 'fr';
  }

  // ================= SET =================
  Future<void> setTheme(String value) async {
    theme.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', value);
  }

  Future<void> setFont(String value) async {
    font.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('font', value);
  }

  Future<void> setLanguage(String value) async {
    language.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', value);
  }

// Toggle light/dark 
  void toggleTheme() { 
    if (theme.value == 'nuit') { 
      setTheme('light'); 
    } else {
      setTheme('nuit'); 
    }
  }
}






































// import 'package:flutter/material.dart'; import 'package:shared_preferences/shared_preferences.dart';

// class ThemeManager extends ChangeNotifier { 
//   static const String _themeKey = 'app_theme';

//   ThemeMode _themeMode = ThemeMode.system;

//   ThemeMode get themeMode => _themeMode;

//   ThemeManager() { _loadTheme(); }

//   // 🔄 Charger le thème sauvegardé 
  
//   Future<void> _loadTheme() async { 
//     final prefs = await SharedPreferences.getInstance();
//     final savedTheme = prefs.getString(_themeKey);

//   if (savedTheme != null) {
//     _themeMode = ThemeMode.values.firstWhere(
//       (e) => e.toString() == savedTheme,
//       orElse: () => ThemeMode.system,
//     );
//     notifyListeners();
//   }

// }

// // 💾 Sauvegarder le thème 
//   Future<void> _saveTheme(ThemeMode mode) async { 
//     final prefs = await SharedPreferences.getInstance(); 
//     await prefs.setString(_themeKey, mode.toString());
//     }

// // 🌗 Changer de thème 
//   void setTheme(ThemeMode mode) { 
//     _themeMode = mode; _saveTheme(mode); 
//     notifyListeners(); 
//   }

// }
