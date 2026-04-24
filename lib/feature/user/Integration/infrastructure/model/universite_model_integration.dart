class UniversiteModelIntegration {
  final String nom;
  final int id;
  final String description;
  UniversiteModelIntegration({
    required this.id,
    required this.nom,
    required this.description,
  });
  String getNom() => nom;
  int getId() => id;
  String getDescription() => description;
}
