
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';

class IntegrationGetAllFillier implements FilliereRepositories{
  @override
  Future<List<FilliereModelIntegration>> getAlFilliere(int id) async{
    return [ FilliereModelIntegration(nom:"Technologie de l'information et de la communication", id: 1, description: "physique appliquer"), FilliereModelIntegration(nom: "Geoscience", id: 2, description: "situer au nord"), FilliereModelIntegration(nom: "Rose", id: 6, description: "situer au centre du pays")];
  }
}
