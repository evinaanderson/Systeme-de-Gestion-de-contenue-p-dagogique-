import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

abstract class CoursGetAllRepositories {
  Future<List<Cours>> getAllCours(UeEntite ue);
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
