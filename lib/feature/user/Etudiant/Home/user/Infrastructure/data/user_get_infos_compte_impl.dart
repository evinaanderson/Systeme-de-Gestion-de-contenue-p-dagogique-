
// import 'package:sgcp/feature/user/Home/user/Domain/entite/user_compte.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_compte_repositories.dart';
// import 'package:sgcp/feature/user/Home/ues/ue/Domain/repositories/ue_repositories.dart';

class UserGetInfosCompteImpl implements UserCompteRepositories {
  @override
  Future<List<Map<String, String>>> getAllCompte() async {
    return [
      {
        'photo': 'https://randomuser.me/api/portraits/women/44.jpg',
        'nom': 'Marie Dupont',
        'email': 'marie.dupont@example.com',
      },
      {
        'photo': 'https://randomuser.me/api/portraits/men/55.jpg',
        'nom': 'Jean-Pierre Nkong',
        'email': 'jp.nkong@example.com',
      },
      {
        'photo': 'https://randomuser.me/api/portraits/women/66.jpg',
        'nom': 'Sophie Mbella',
        'email': 'sophie.mbella@example.com',
      },
    ];
  }
  
  @override
  Future<Map<String, String>> getInfosCompte() async {
    return {
      'universite': 'Université de Yaoundé I',
      'faculte': 'Faculté des Sciences',
      'filiere': 'Informatique',
      'niveau': 'Licence 3',
    };
  }
}

