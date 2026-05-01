
import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/etudiant.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/repositories/etudiant_repositories.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/user/Domain/repositories/user_profile_repositories.dart';

class UsecaseUser {
  final UserProfileRepositories userProfileRepositories;
  final EtudiantRepositories userCompteRepositories;

  UsecaseUser({
    required this.userCompteRepositories,
    required this.userProfileRepositories,
  });

  Future<List<Etudiant>> getAllCompte() async {
    return await userCompteRepositories.getAllCompte();
  }

  Future<Etudiant> getInfosCompte() async {
    return await userCompteRepositories.getInfosCompte();
  }

  Future<UserProfile> getInfosProfile() async {
    return await userProfileRepositories.getInfosUserProfile();
  }
}
