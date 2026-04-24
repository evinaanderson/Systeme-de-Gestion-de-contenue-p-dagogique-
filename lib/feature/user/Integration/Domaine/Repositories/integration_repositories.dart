
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';

abstract class UniversityRepositories {
  Future<List<UniversiteModelIntegration>> getAllUniversities();
}

abstract class FaculterRepositories {
  Future<List<FaculterModelIntegretion>> getAllFaculter(int id);
}

abstract class FilliereRepositories {
  Future<List<FilliereModelIntegration>> getAlFilliere(int id);
}

abstract class NiveauRepositories {
  Future<List<NiveauModelIntegraation>> getAllNiveau(int id);
}
