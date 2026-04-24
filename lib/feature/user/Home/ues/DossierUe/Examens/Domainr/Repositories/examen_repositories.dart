
import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Domainr/Entite/examens_Entiter.dart';

abstract class ExamenRepositories {

}
abstract class ExamensGetAllRepositories {
  Future<List<ExamensEntiter>> getAllExamensCC();
  Future<List<ExamensEntiter>> getAllExamensSN();
  Future<List<ExamensEntiter>> getAllExamensSR();
  Future<List<ExamensEntiter>> getAllExamensTP();
  Future<List<ExamensEntiter>> getAllExamensR();
}

abstract class ExamensAddRepositories {
  Future<bool> examensAddExamens(List<String> chamts);
}

abstract class ExamensDeleteRepositories {
  Future<bool> examensDeleteExamens(ExamensEntiter Examens);
}

abstract class ExamensUpdateRepositories {
  Future<bool> examensUpdateExamens(ExamensEntiter Examens);
}

abstract class ExamensOpenRepositories {
  Future<bool> examensOpenExamens(ExamensEntiter Examens);
}

abstract class ExamensExportRepositories {
  Future<bool> examensExportExamens(ExamensEntiter Examens);
}


