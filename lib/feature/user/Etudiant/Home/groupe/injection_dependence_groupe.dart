
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Infrastructure/data/groupe_impl.dart';

class InjectionUsecaseGroupe {
  static late UsecaseGroupe usecaseGroupe;

  static void init() {
    final updateRepo = GroupeImpl();
    final addRepo = GroupeAddImpl();
    final deleteRepo = GroupeDeleteImpl();
    final getAllRepo = GroupeGetAllImpl();
    final exportRepo = GroupeExportImpl();

    usecaseGroupe = UsecaseGroupe(
      updateRepositories: updateRepo,
      addRepositories: addRepo,
      deleteRepositories: deleteRepo,
      getAllRepositories: getAllRepo,
      exportRepositories: exportRepo,
    );
  }
}
