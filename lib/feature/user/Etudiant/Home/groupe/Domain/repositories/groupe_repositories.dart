import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/Entite/groupes_entiter.dart';

abstract class GroupeUpdateRepositories {
  Future<bool> updateGroupe(GroupesEntiter ge);
  bool controleChamts(GroupesEntiter ge);
}

abstract class GroupeGetAllRepositories {
  Future<List<GroupesEntiter>> getAllSousGroupe(GroupesEntiter ge);
  Future<List<GroupesEntiter>> getAllGroupe();
}

abstract class GroupeAddRepositories {
  Future<bool> addGroupe(List<String> chamts);
  bool controleChamts(List<String> chamts);
}

abstract class GroupeDeleteRepositories {
  Future<bool> deleteGroupe(int id);
}

// Future<bool> getGroupe(GroupesEntiter ge);
abstract class GroupeExportRepositories {
  Future<bool> exporterGroupe(GroupesEntiter ge);
}
