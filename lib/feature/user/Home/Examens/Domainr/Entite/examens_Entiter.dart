import 'package:sgcp/feature/user/Enseignant/Domaine/entite/enseignant_entite.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/type_evaluation_enum.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

class ExamensEntiter {
  final UeEntite ue;
  final EnseignantEntite eE;
  final int id;
  final TypeEvaluationEnum type;
  final DateTime date;
  final String folder;
  final String description;
  final String libelle;

  const ExamensEntiter({
    required this.date,
    required this.description,
    required this.folder,
    required this.id,
    required this.ue,
    required this.libelle,
    required this.type,
    required this.eE,
  });

  int getId() => id;
  String getFolder() => folder;
  String getLibelle() => libelle;
  String getDescription() => description;
  DateTime getDate() => date;

  // String getPhotoEnseignant() => eE.getPhoto();
  String getNomEnseignant() => eE.getNom();
  String getPrenomEnseignant() => eE.getPrenom();
  String getTypeExamens() => type.getLibelle();
  TypeEvaluationEnum getTypeEvaluation() => type;

  // String get
  // String get
  // String get

  String getNomUe() => ue.getNomUe();
  String getCodeUe() => ue.getCodeUe();
}
