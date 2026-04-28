
// import 'package:sgcp/feature/user/Home/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/repositories/user_profile_repositories.dart';

class UserGetInfosProfileImpl implements UserProfileRepositories {
  
  @override
  Future<UserProfile> getInfosUserProfile() async {
      return UserProfile(
        photo: 'https://randomuser.me/api/portraits/men/32.jpg',
        nomUser: 'Evina Tegamneng',
        prenomUser: 'Anderson',
        email: 'anderson.evina@example.com',
      );
    }

}
