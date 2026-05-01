
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';

class IntegrationGetAllFaculter implements FaculterRepositories{
  @override
  Future<List<FaculterModelIntegretion>> getAllFaculter(int id) async {
    return [ FaculterModelIntegretion(nom:"Faculter des sciences", id: 1, description: "situer dans la region du sud"), FaculterModelIntegretion(nom: "Faculter des sciences juridique et politique", id: 2, description: "situer au nord"), FaculterModelIntegretion(nom: "Isabee", id: 6, description: "situer au centre du pays")];
  }
}
