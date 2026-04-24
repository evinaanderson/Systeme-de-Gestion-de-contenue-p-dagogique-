
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';

class IntegrationGetAllUniversiter implements UniversityRepositories{
  @override
  Future<List<UniversiteModelIntegration>> getAllUniversities() async {
    return [UniversiteModelIntegration(nom: "Universiter Ebolowa", id: 1, description: "situer dans la region du sud"), UniversiteModelIntegration(nom: "Universiter Yaounde", id: 2, description: "situer au nord"), UniversiteModelIntegration(nom: "Universiter Maroua", id: 6, description: "situer au centre du pays")];
  }
}
