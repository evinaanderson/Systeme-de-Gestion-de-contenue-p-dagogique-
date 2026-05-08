import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../../Domain/entite/user_profile.dart';

class LocalStorageService {
  static Future<void> saveUser(UserProfile user) async {
    final dir = await getApplicationDocumentsDirectory();

    final file = File("${dir.path}/userprofile.json");

    await file.writeAsString(
      jsonEncode(user.toJson()),
    );
  }
}