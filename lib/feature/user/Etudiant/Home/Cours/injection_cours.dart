import 'package:sgcp/feature/user/Etudiant/Home/Cours/Application/usecase_cours.dart';
import 'package:sgcp/feature/user/Etudiant/Home/Cours/Infrastructure/Data/cours_data_implementation.dart';

class InjectionUsecaseCours {
  static late UsecaseCours usecaseCours;

  static void init() {
    final coursGetAllRepositories = CoursGetAllImpl();
    final coursAddRepositories = CoursAddImpl();
    final coursDeleteRepositories = CoursDeleteImpl();
    final coursUpdateRepositories = CoursUpdateImpl();
    final coursOpenRepositories = CoursOpenImpl();
    final coursExportRepositories = CoursExportImpl();

    usecaseCours = UsecaseCours(
      coursDeleteRepositories: coursDeleteRepositories,
      coursExportRepositories: coursExportRepositories,
      coursGetAllRepositories: coursGetAllRepositories,
      coursOpenRepositories: coursOpenRepositories,
      coursUpdateRepositories: coursUpdateRepositories,
      coursAddRepositories: coursAddRepositories,
    );
  }
}

