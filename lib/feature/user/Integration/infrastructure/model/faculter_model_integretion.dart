class FaculterModelIntegretion {
  final String nom;
  final String id;
  final String description;
  final String code;
  FaculterModelIntegretion({
    required this.id,
    required this.nom,
    required this.description, 
    required this.code,
  });
  String getNom() => nom;
  String getId() => id;
  String getDescription() => description;
}
