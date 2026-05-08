import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';

abstract class UserProfileRepositories {
  Future<UserProfile> getInfosUserProfile();
  
}
