
// import 'package:sgcp/feature/user/Home/user/Domain/entite/user_compte.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/entite/user_compte.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_compte_repositories.dart';
// import 'package:sgcp/feature/user/Home/ues/ue/Domain/repositories/ue_repositories.dart';

class UserGetInfosCompteImpl implements UserCompteRepositories {
  @override
  Future<List<UserCompte>> getAllCompte() async {
    return [
      UserCompte(universiter: "Universiter d'Ebolowa", faculter: "faculter des sciences", filliere: "technologie de l'information et de la communication", niveau: "License 1"),
      UserCompte(universiter: "universiter de Maroua", faculter: "faculter dessciences juridique et politique", filliere: "Droi publique", niveau: "master 2"),
      UserCompte(universiter: "universiter yaounde 1", faculter: "faculter des lettres et art", filliere: "science economique", niveau: "licence 2")
    ];
  }
  
  @override
  Future<UserCompte> getInfosCompte() async {
    return UserCompte(universiter: "Universiter d'Ebolowa", faculter: "faculter des sciences", filliere: "technologie de l'information et de la communication", niveau: "License 2");
  }
}

