import 'package:sgcp/feature/user/Enseignant/Domaine/entite/enseignant_entite.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

class Cours {
  //les attributs de la classe

  final UeEntite ue;
  final EnseignantEntite enseignantEntite;

  final String _description;
  final String _image;
  final int _id;
  final String _folderPath;
  final String _pathOnline; 
  final DateTime date;
  
  final int status;
  final int etats;

  Cours({
    String description = "Une description sur le cours",
    String image = "assets/images/albert-einstein-great.jpg",
    required int id,
    required String folderPath,
    String pathOnline = '',
    required this.enseignantEntite,
    required this.date,
    required this.ue,
    required this.status,
    required this.etats,
  }) : _description = description,
       _id = id,
       _image = image,
       _folderPath = folderPath,
       _pathOnline = pathOnline;
       

  //les getters
  String getDescription() => _description;
  String getImage() => _image;
  int getId() => _id;
  DateTime getDate() => date;
  String getFolderPath() => _folderPath;
  int getStatus() => status;
  int getEtat() => etats;

  String getNomEnseignant() => enseignantEntite.getNom();
  String getPrenomEnseignant() => enseignantEntite.getPrenom();
  String getEmailEnseignant() => enseignantEntite.getEmail();
  String getSpecialiteEnseignant() => enseignantEntite.getSpecialiter();
  String getMatriculeEnseignant() => enseignantEntite.getMatricule();
  String getNumero() => enseignantEntite.getNumero();
  // String getImageEnseignant() => enseignantEntite.getImage();

  String getCodeUe() => ue.getCodeUe();
  String getNomUe() => ue.getNomUe();
  String getSemestre() => ue.getSemestre();
  // String getAnnee() => _annee;

  //les setters
}