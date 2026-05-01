

import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';

class IntegrationGetAllNiveau implements NiveauRepositories{

  @override
  Future<List<NiveauModelIntegraation>> getAllNiveau(int id) async {
    return [NiveauModelIntegraation(nom: "Licence 1", id: 1,), NiveauModelIntegraation(nom: "Licence 2", id: 2), NiveauModelIntegraation(nom: "Licence 3", id: 3),  NiveauModelIntegraation(nom: "Master 1", id: 4),  NiveauModelIntegraation(nom: "Master 2", id: 5)];
  }
}
