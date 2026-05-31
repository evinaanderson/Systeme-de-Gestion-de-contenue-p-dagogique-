class FileEntite {
  //les attributs de la classe
  final String _titre;
  final String _session;
  final String _description;
  final int _id;
  final String _path;
  final String _pathOnline;
  bool _isLike;

  //les methodes de la classe

  //le constructeur
  FileEntite({
    String titre = 'titre du document',
    required String path,
    bool isLike = false,
    String pathOnline = '',
    String section = '2025/2026',
    String description = 'nouveau fichoer enregistre',
    required int id,
  }) : _description = description,
       _id = id,
       _path = path,
       _pathOnline = pathOnline,
       _session = section,
       _titre = titre,
       _isLike = isLike;

  //les getters
  String getTitre() => _titre;

  String getPath() => _path;

  String getSection() => _session;

  String getDescription() => _description;

  int getId() => _id;

  bool getIsLike() => _isLike;

  String getPathOnline() => _pathOnline;  
  //les setters
  void setIsLike() {
    _isLike = !_isLike;
  }
}
