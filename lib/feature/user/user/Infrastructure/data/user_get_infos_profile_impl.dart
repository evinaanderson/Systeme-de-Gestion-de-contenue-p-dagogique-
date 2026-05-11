import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/user/Domain/repositories/user_profile_repositories.dart';

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class UserGetInfosProfileImpl implements UserProfileRepositories {

  @override
  Future<UserProfile> getInfosUserProfile() async {

    final directory = await getApplicationDocumentsDirectory();

    final file = File('${directory.path}/user_profile.json');

    if (!await file.exists()) {
      throw Exception("Profil introuvable");
    }

    final jsonString = await file.readAsString();

    final jsonMap = jsonDecode(jsonString);

    return UserProfile.fromJson(jsonMap);
  }
}
