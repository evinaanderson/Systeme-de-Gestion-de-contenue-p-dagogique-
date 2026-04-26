
import 'package:sgcp/feature/user/Etudiant/Home/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Infrastructure/data/user_get_infos_compte_impl.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Infrastructure/data/user_get_infos_profile_impl.dart';

class InjectionUsecaseUser {
  static late UsecaseUser usecaseUser;

  static void init() {
    // Implémentations des repositories

    final userCompteRepositories = UserGetInfosCompteImpl();
    final userInfosRepositories = UserGetInfosProfileImpl();
    // Injection dans le usecase
    usecaseUser = UsecaseUser(
      userProfileRepositories: userInfosRepositories,
      userCompteRepositories: userCompteRepositories,
    );
  }
}