
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';

class IntegrationGetAllFaculter implements FaculterRepositories{
  @override
  Future<List<FaculterModelIntegretion>> getAllFaculter(int id) async {
    return [ FaculterModelIntegretion(nom:"Universiter Ebolowa", id: 1, description: "situer dans la region du sud"), FaculterModelIntegretion(nom: "Universiter Yaounde", id: 2, description: "situer au nord"), FaculterModelIntegretion(nom: "Universiter Maroua", id: 6, description: "situer au centre du pays")];
  }
}
