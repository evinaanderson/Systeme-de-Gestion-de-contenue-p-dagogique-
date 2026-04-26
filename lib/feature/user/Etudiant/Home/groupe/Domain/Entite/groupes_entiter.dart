import 'package:flutter/painting.dart';

class GroupesEntiter {
  String titre;
  String description;
  String image;
  int id;
  int numberSousGroupe;
  String path;

  GroupesEntiter({
    String titre = 'Groupe',
    String description = 'une description du sous groupe',
    String image = "assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg",
    int numbrerSousGroupe = 0,
    required String path,
    required int id, required int numberSousGroupe,
  }) : titre = titre,
        description = description,
        image = image,
        id = id,
        path = path,
        numberSousGroupe = numbrerSousGroupe
        ;
  String getTitre() => titre;
  String getImage() => image;
  String getDescription() => description;
  int getId() => id;
  int getNombreSousGroupe() => numberSousGroupe;
  String getPath() => path;
}
