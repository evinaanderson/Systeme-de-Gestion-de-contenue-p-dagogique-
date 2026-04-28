
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/entite/user_profile.dart';

abstract class UserProfileRepositories {
  Future<UserProfile> getInfosUserProfile();
}
