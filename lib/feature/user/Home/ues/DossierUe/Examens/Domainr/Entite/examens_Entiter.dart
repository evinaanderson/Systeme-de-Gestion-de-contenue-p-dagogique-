
import 'package:sgcp/feature/user/Home/ues/DossierUe/Examens/Domainr/Entite/type_evaluation_enum.dart';

class ExamensEntiter {
  final int idUe;
  final int id;
  final TypeEvaluationEnum type;
  final DateTime date;
  final String folder;
  final String image;
  final String description;
  final String libelle;

  const ExamensEntiter({
    required this.date,
    required this.description,
    required this.folder,
    required this.id,
    required this.idUe,
    required this.image,
    required this.libelle,
    required this.type,
  });

}

