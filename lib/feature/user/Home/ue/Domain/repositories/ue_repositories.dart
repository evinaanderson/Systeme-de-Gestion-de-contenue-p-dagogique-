// ============================================================
// ue_repositories.dart — SGCP v3
// Ajout : UeRefreshRepositories (mise à niveau d'une UE)
// ============================================================

import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

abstract class UeUpdateRepositories {
  Future<bool> update(UeEntite ue);
}

abstract class UeDeleteRepositories {
  Future<bool> delete(int id);
}

abstract class UeReadRepositories {
  Future<List<UeEntite>> readAllSemestre1();
  Future<List<UeEntite>> readAllSemestre2();
  Future<UeEntite> readForCodeUe(String codeUe);
  Future<List<UeEntite>> readForArgument(String nameForArgument, String value);
}

abstract class UeAddRepositories {
  Future<bool> add(List<String> champs);
  bool controleChamts(List<String> champs);
}

/// Mise à niveau d'une UE :
/// Vérifie sur Firestore/Storage si de nouveaux documents existent
/// (image, cours, examens) et les télécharge/met à jour localement.
abstract class UeRefreshRepositories {
  /// Lance la mise à niveau et retourne true si des mises à jour ont été trouvées.
  Future<bool> refresh(UeEntite ue);
}
