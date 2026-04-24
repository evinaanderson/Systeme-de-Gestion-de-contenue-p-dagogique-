class NiveauModelIntegraation {
  final String nom;
  final int id;
  final String description;
  NiveauModelIntegraation({
    required this.id,
    required this.nom,
    required this.description,
  });
  String getNom() => nom;
  int getId() => id;
  String getDescription() => description;
}