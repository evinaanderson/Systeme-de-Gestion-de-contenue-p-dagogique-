class NiveauModelIntegraation {
  final String nom;
  final int id;
  NiveauModelIntegraation({
    required this.id,
    required this.nom,
  });
  String getNom() => nom;
  int getId() => id;
}