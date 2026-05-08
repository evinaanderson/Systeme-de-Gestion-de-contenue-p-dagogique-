import 'dart:convert';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalService {
  static const String key = "first_run";

  // Vérifier si c'est le premier lancement
  static Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? true;
  }

  // Marquer comme déjà lancé
  static Future<void> setNotFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, false);
  }

  static Future<void> saveUser(UserProfile user,) async {
  
    final prefs =
        await SharedPreferences.getInstance();

    final jsonString =
        jsonEncode(user.toJson());

    await prefs.setString(
      'user_profile',
      jsonString,
    );
  }

  static Future<UserProfile?> getUser() async {

    final prefs =
        await SharedPreferences.getInstance();

    final jsonString =
        prefs.getString('user_profile');

    if (jsonString == null) {
      return null;
    }

    return UserProfile.fromJson(
      jsonDecode(jsonString),
    );
  }
}