
// import 'package:sgcp/feature/user/Home/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_profile_repositories.dart';

class UserGetInfosProfileImpl implements UserProfileRepositories {
  @override
  Future<Map<String, dynamic>> getInfosUserProfile() async {
      return {
        'photo': 'https://randomuser.me/api/portraits/men/32.jpg',
        'nom': 'Anderson Evina',
        'email': 'anderson.evina@example.com',
      };
    }

}
