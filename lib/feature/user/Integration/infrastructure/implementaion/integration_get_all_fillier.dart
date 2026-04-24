
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';

class IntegrationGetAllFillier implements FilliereRepositories{
  @override
  Future<List<FilliereModelIntegration>> getAlFilliere(int id) async{
    return [ FilliereModelIntegration(nom:"Universiter Ebolowa", id: 1, description: "situer dans la region du sud"), FilliereModelIntegration(nom: "Universiter Yaounde", id: 2, description: "situer au nord"), FilliereModelIntegration(nom: "Universiter Maroua", id: 6, description: "situer au centre du pays")];
  }
}
