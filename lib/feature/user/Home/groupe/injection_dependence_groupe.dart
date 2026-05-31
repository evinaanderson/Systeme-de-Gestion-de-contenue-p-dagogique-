// ============================================================
// injection_usecase_groupe.dart — SGCP v2
// Enregistre tous les impl y compris les nouveaux :
//   - SousGroupeUpdateSqfliteImpl (SousGroupeRepositories)
//   - SousGroupeExportSqfliteImpl
//   - FichierExportSqfliteImpl
// ============================================================

import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/groupe/Infrastructure/data/groupe_impl.dart';

class InjectionUsecaseGroupe {
  static late UsecaseGroupe usecaseGroupe;

  static void init() {
    usecaseGroupe = UsecaseGroupe(
      updateRepositories:               GroupeUpdateSqfliteImpl(),
      addRepositories:                  GroupeAddSqfliteImpl(),
      deleteRepositories:               GroupeDeleteSqfliteImpl(),
      getAllRepositories:                GroupeGetAllSqfliteImpl(),
      exportRepositories:               GroupeExportSqfliteImpl(),
      sousGroupeRepositories:           SousGroupeUpdateSqfliteImpl(),
      sousGroupeAddSqfliteImpl:         SousGroupeAddSqfliteImpl(),
      fichierSousGroupeAddSqfliteImpll: FichierSousGroupeAddSqfliteImpl(),
      sousGroupeExportImpl:             SousGroupeExportSqfliteImpl(),
      fichierExportImpl:                FichierExportSqfliteImpl(),
    );
  }
}
