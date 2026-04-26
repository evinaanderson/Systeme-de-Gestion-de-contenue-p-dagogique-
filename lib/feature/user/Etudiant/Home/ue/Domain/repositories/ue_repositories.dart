import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/entite/ue_entite.dart';

abstract class UeUpdateRepositories {
  Future<bool> update(UeEntite ue);
}

abstract class UeDeleteRepositories {
  Future<bool> delete(int id);
}

abstract class UeReadRepositories {
  Future<List<UeEntite>> readAllSemestre2();

  Future<List<UeEntite>> readAllSemestre1();

  Future<UeEntite> readForId(int id);

  Future<List<UeEntite>> readForArgument(String nameForArgument, String value);
}

abstract class UeAddRepositories {
  Future<bool> add(List<String> chamts);
  bool controleChamts(List<String> chamts);
}

abstract class UserRepositories {
  Future<Map<String, dynamic>> getInfosProfile();
  Future<Map<String, dynamic>> getInfosCompte();
  Future<List<Map<String, String>>> getAllCompte();
}






                    // if (confirme) {
                    //   await widget.deleteUe.execute(widget.ue.getId());
                    //   if (widget.onDelete != null) {
                    //     widget.onDelete!(widget.ue.getId());
                    //   }
                    //   CoreSnackbar.showMessage(
                    //     context,
                    //     "${nom} supprimer",
                    //     isSuccess: true,
                    //   );
                    // } else {
                    //   CoreSnackbar.showMessage(
                    //     context,
                    //     "suppression annulee",
                    //     isSuccess: false,
                    //   );
                    // }