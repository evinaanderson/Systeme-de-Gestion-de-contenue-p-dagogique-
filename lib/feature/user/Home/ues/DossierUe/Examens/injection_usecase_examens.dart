import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Application/usecase/usecase_Examen.dart';
import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Infrastructure/data/examens_impl.dart';

class InjectionUsecaseExamens {
  static late UsecaseExamens usecaseExamens;

  static void init() {
    final examensGetAllRepositories = ExamensGetAllImpl();
    final examensAddRepositories = ExamensAddImpl();
    final examensDeleteRepositories = ExamensDeleteImpl();
    final examensUpdateRepositories = ExamensUpdateImpl();
    final examensOpenRepositories = ExamensOpenImpl();
    final examensExportRepositories = ExamensExportImpl();

    usecaseExamens = UsecaseExamens(
      examenGetAllRepositories: examensGetAllRepositories,
      examensAddRepositories: examensAddRepositories,
      examensDeleteRepositories: examensDeleteRepositories,
      examensExportRepositories: examensExportRepositories,
      examensOpenRepositories: examensOpenRepositories,
      examensUpdateRepositories: examensUpdateRepositories,
    );
  }
}
