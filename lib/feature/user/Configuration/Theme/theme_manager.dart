import 'package:sgcp/feature/user/Configuration/Theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager extends ChangeNotifier {
  ThemeData _currentTheme = AppThemes.light;
  static const String _themeKey = 'app_theme';

  ThemeData get currentTheme => _currentTheme;

  ThemeManager() {
    _loadTheme();
  }

  // 🔄 Charger le thème sauvegardé
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_themeKey);

    if (savedTheme != null) {
      switch (savedTheme) {
        case 'blueWater':
          _currentTheme = AppThemes.blueWater;
          break;
        case 'redFire':
          _currentTheme = AppThemes.redFire;
          break;
        case 'greenForest':
          _currentTheme = AppThemes.greenForest;
          break;
        case 'yellowBleach':
          _currentTheme = AppThemes.yellowBleach;
          break;
        case 'purpleTop':
          _currentTheme = AppThemes.purpleTop;
          break;
        case 'dark':
          _currentTheme = AppThemes.dark;
          break;
        case 'light':
        default:
          _currentTheme = AppThemes.dark;
      }
      notifyListeners();
    }
  }

  // 💾 Sauvegarder le thème
  Future<void> _saveTheme(String themeName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeName);
  }

  // 🎨 Changer de thème
  void setTheme(String themeName) {
    switch (themeName) {
      case 'blueWater':
        _currentTheme = AppThemes.blueWater;
        break;
      case 'redFire':
        _currentTheme = AppThemes.redFire;
        break;
      case 'greenForest':
        _currentTheme = AppThemes.greenForest;
        break;
      case 'yellowBleach':
        _currentTheme = AppThemes.yellowBleach;
        break;
      case 'purpleTop':
        _currentTheme = AppThemes.purpleTop;
        break;
      case 'dark':
        _currentTheme = AppThemes.dark;
        break;
      case 'light':
      default:
        _currentTheme = AppThemes.light;
    }
    _saveTheme(themeName);
    notifyListeners();
  }

  // Toggle light/dark
  void toggleLightDark() {
    if (_currentTheme == AppThemes.light) {
      setTheme('dark');
    } else {
      setTheme('light');
    }
  }
}