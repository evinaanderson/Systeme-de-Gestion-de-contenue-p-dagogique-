class UeEntite {
  final String _codeUe;
  final String _semestre;
  final String _intituler;
  final String _description;
  final String _image;
  final int _id;
  final String _folderPath;

  //les methodes de la classe

  //les constructeure
  UeEntite({
    String semestre = 'semestre 1',
    String codeUe = 'Code Ue',
    String nomUe = "Nom de l'Ue",
    String description = "Une description de l'Ue",
    String image = "assets/images/default/Etudiant/defaultUe/Ue.jpeg",
    required int id,
    required String folderPath,
  }) : _intituler = nomUe,
       _semestre = semestre,
       _codeUe = codeUe,
       _description = description,
       _image = image,
       _id = id,
       _folderPath = folderPath;

  //Les getters
  String getCodeUe() => _codeUe;

  String getNomUe() => _intituler;

  String getDescription() => _description;

  String getImage() => _image;

  int getId() => _id;

  String getFolderPath() => _folderPath;

  String getSemestre() => _semestre;
  //les setters
}
