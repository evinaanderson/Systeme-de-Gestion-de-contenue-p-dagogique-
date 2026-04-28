
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/entite/user_compte.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_compte_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_profile_repositories.dart';

class UsecaseUser {
  final UserProfileRepositories userProfileRepositories;
  final UserCompteRepositories userCompteRepositories;

  UsecaseUser({
    required this.userCompteRepositories,
    required this.userProfileRepositories,
  });

  Future<List<UserCompte>> getAllCompte() async {
    return await userCompteRepositories.getAllCompte();
  }

  Future<UserCompte> getInfosCompte() async {
    return await userCompteRepositories.getInfosCompte();
  }

  Future<UserProfile> getInfosProfile() async {
    return await userProfileRepositories.getInfosUserProfile();
  }
}
