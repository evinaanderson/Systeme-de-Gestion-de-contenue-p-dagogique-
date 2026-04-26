class Cours {
  //les attributs de la classe

  final String _nom;
  final String _titre;
  final String _description;
  final String _image;
  final int _id;
  final String _folderPath;
  // final DateTime annee;

  //les methodes

  //le constructeur de la classe
  Cours({
    String nom = 'Chapitre 1',
    String titre = "Titre du cours",
    String description = "Une description sur le cours",
    // String annee = DateTime([2026, 3, 15]),
    String image = "assets/images/albert-einstein-great.jpg",
    required int id,
    required String folderPath,
  }) : _nom = nom,
       _titre = titre,
       _description = description,
       _id = id,
       _image = image,
       _folderPath = folderPath;

  //les getters
  String getNom() => _nom;
  String getTitre() => _titre;
  String getDescription() => _description;
  String getImage() => _image;
  int getId() => _id;
  String getFolderPath() => _folderPath;
  // String getAnnee() => _annee;

  //les setters
}
