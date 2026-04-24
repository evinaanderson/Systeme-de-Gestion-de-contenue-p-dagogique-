import 'package:sgcp/feature/user/Home/ues/DossierUe/Cours/Domain/Entite/cours_entiter.dart';

abstract class CoursGetAllRepositories {
  Future<List<Cours>> getAllCours();
}

abstract class CoursAddRepositories {
  Future<bool> coursAddCours(List<String> chamts);
  bool controleChamts(List<String> champs);
}

abstract class CoursDeleteRepositories {
  Future<bool> coursDeleteCours(Cours cours);
}

abstract class CoursUpdateRepositories {
  Future<bool> coursUpdateCours(Cours cours);
}

abstract class CoursOpenRepositories {
  Future<bool> coursOpenCours(Cours cours);
}

abstract class CoursExportRepositories {
  Future<bool> coursExportCours(Cours cours);
}
