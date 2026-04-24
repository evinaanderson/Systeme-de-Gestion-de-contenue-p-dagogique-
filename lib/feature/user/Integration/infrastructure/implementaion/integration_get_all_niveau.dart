

import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';

class IntegrationGetAllNiveau implements NiveauRepositories{

  @override
  Future<List<NiveauModelIntegraation>> getAllNiveau(int id) async {
    return [NiveauModelIntegraation(nom: "Universiter Ebolowa", id: 1, description: "situer dans la region du sud"), NiveauModelIntegraation(nom: "Universiter Yaounde", id: 2, description: "situer au nord"), NiveauModelIntegraation(nom: "Universiter Maroua", id: 6, description: "situer au centre du pays")];
  }
}
