import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../../Domain/entite/user_profile.dart';

class LocalStorageService {
  static Future<void> saveUser(UserProfile user) async {
    final dir = await getApplicationDocumentsDirectory();

    final file = File("${dir.path}/user_profile.json");

    await file.writeAsString(
      jsonEncode(user.toJson()),
    );
  }
  
  static Future<UserProfile?> getUser() async {
    final dir = await getApplicationDocumentsDirectory();

    final file = File("${dir.path}/user_profile.json");

    if (!await file.exists()) {
      return null;
    }

    final jsonString = await file.readAsString();

    final jsonMap = jsonDecode(jsonString);

    return UserProfile.fromJson(jsonMap);
  }
}