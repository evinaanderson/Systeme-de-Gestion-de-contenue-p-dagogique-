import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_faculter.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_fillier.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_niveau.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_universiter.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/firestore_service.dart';

class AppInjection {
  static late UniversityRepositories universityRepo;
  static late FaculterRepositories faculterRepo;
  static late FilliereRepositories filliereRepo;
  static late NiveauRepositories niveauRepo;
  static late FirestoreService firestoreService;

  static late NavigationIntegrationFlowControllers navigationFlow;

  static void init() {
    universityRepo = IntegrationGetAllUniversiter();
    faculterRepo = IntegrationGetAllFaculter();
    filliereRepo = IntegrationGetAllFillier();
    niveauRepo = IntegrationGetAllNiveau();
    firestoreService = FirestoreService(FirebaseFirestore.instance);

    navigationFlow = NavigationIntegrationFlowControllers(
      universityRepositories: universityRepo,
      faculterRepositories: faculterRepo,
      filliereRepositories: filliereRepo,
      niveauRepositories: niveauRepo,
      firestoreService: firestoreService,
    );
  }
}


// class AppInjection {
//   final UniversityRepositories universityRepo;
//   final FaculterRepositories faculterRepo;
//   final FilliereRepositories filliereRepo;
//   final NiveauRepositories niveauRepo;

//   late final NavigationIntegrationFlowControllers navigationFlow;

//   AppInjection({
//     required this.universityRepo,
//     required this.faculterRepo,
//     required this.filliereRepo,
//     required this.niveauRepo,
//   }) {
//     navigationFlow = NavigationIntegrationFlowControllers(
//       universityRepositories: universityRepo,
//       faculterRepositories: faculterRepo,
//       filliereRepositories: filliereRepo,
//       niveauRepositories: niveauRepo,
//     );
//   }
// }