
import 'package:sgcp/feature/user/Etudiant/Home/ue/Application/usecase/usecase_ue.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Infrastructure/DataBase/request/data_user_impl.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Infrastructure/DataBase/request/ue_add_impl.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Infrastructure/DataBase/request/ue_delete_impl.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Infrastructure/DataBase/request/ue_export_impl.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Infrastructure/DataBase/request/ue_get_impl.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Infrastructure/DataBase/request/ue_update_impl.dart';

class InjectionUsecaseUe {
  static late UsecaseUe usecaseUe;

  static void init() {
    // Implémentations des repositories
    final readRepo = UeGetImpl();
    final addRepo = UeAddImpl();
    final updateRepo = UeUpdateImpl();
    final deleteRepo = UeDeleteImpl();
    final exportRepo = UeExportImpl();
    final userRepo = DataUserImpl();

    // Injection dans le usecase
    usecaseUe = UsecaseUe(
      readRepositories: readRepo,
      addRepositories: addRepo,
      updateRepositories: updateRepo,
      deleteRepositories: deleteRepo,
      exportRepositories: exportRepo,
      userRepositories: userRepo,
    );
  }
}


