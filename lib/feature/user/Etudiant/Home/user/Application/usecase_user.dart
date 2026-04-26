
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_compte_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_profile_repositories.dart';

class UsecaseUser {
  final UserProfileRepositories userProfileRepositories;
  final UserCompteRepositories userCompteRepositories;

  UsecaseUser({
    required this.userCompteRepositories,
    required this.userProfileRepositories,
  });

  Future<List<Map<String, String>>> getAllCompte() async {
    return await userCompteRepositories.getAllCompte();
  }

  Future<Map<String, dynamic>> getInfosCompte() async {
    return await userCompteRepositories.getInfosCompte();
  }

  Future<Map<String, dynamic>> getInfosProfile() async {
    return await userProfileRepositories.getInfosUserProfile();
  }
}
