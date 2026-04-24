import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Domainr/Repositories/examen_repositories.dart';

class UsecaseExamens {
  final ExamensGetAllRepositories examenGetAllRepositories;
  final ExamensAddRepositories examensAddRepositories;
  final ExamensDeleteRepositories examensDeleteRepositories;
  final ExamensUpdateRepositories examensUpdateRepositories;
  final ExamensOpenRepositories examensOpenRepositories;
  final ExamensExportRepositories examensExportRepositories;

  UsecaseExamens({
    required this.examenGetAllRepositories,
    required this.examensAddRepositories,
    required this.examensDeleteRepositories,
    required this.examensExportRepositories,
    required this.examensOpenRepositories,
    required this.examensUpdateRepositories,
  });

  Future<List<ExamensEntiter>> getAllExamensSN() async {
    return examenGetAllRepositories.getAllExamensSN();
  }

  Future<List<ExamensEntiter>> getAllExamensSR() async {
    return examenGetAllRepositories.getAllExamensSR();
  }

  Future<List<ExamensEntiter>> getAllExamensTP() async {
    return examenGetAllRepositories.getAllExamensTP();
  }

  Future<List<ExamensEntiter>> getAllExamensR() async {
    return examenGetAllRepositories.getAllExamensR();
  }  
  Future<List<ExamensEntiter>> getAllExamensCC() async {
    return examenGetAllRepositories.getAllExamensCC();
  }


}

