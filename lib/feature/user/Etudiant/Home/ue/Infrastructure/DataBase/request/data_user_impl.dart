
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/repositories/ue_repositories.dart';

class DataUserImpl implements UserRepositories {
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

  Future<Map<String, dynamic>> getInfosCompte() async {
    return {
      'universite': 'Université de Yaoundé I',
      'faculte': 'Faculté des Sciences',
      'filiere': 'Informatique',
      'niveau': 'Licence 3',
    };
  }
  Future<Map<String, dynamic>> getInfosProfile() async {
      return {
        'photo': 'https://randomuser.me/api/portraits/men/32.jpg',
        'nom': 'Anderson Evina',
        'email': 'anderson.evina@example.com',
      };
    }
}
