
import 'package:sgcp/feature/user/Etudiant/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';

abstract class SousGroupeRepositories {

}

abstract class SousGroupeGetAllRepositories {
  Future<List<SousGroupeEntiter>> getAllSousGroupe();
}

abstract class SousGroupeAddRepositories {
  Future<bool> sousGroupeAddSousGroupe(List<String> chamts);
}

abstract class SousGroupeDeleteRepositories {
  Future<bool> sousGroupeDeleteSousGroupe(SousGroupeEntiter SousGroupe);
}

abstract class SousGroupeUpdateRepositories {
  Future<bool> sousGroupeUpdateSousGroupe(SousGroupeEntiter SousGroupe);
}

abstract class SousGroupeOpenRepositories {
  Future<bool> sousGroupeOpenSousGroupe(SousGroupeEntiter SousGroupe);
}

abstract class SousGroupeExportRepositories {
  Future<bool> sousGroupeExportSousGroupe(SousGroupeEntiter SousGroupe);
}


