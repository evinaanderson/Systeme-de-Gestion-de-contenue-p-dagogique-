class FilliereModelIntegration {
  final String id;
  final String nom;
  final String description;
  final String codeFil;
  final String codeDep;
  final String departementId; // ← NOUVEAU : id du département parent
  final String departementNom; // ← NOUVEAU : nom du département parent

  const FilliereModelIntegration({
    required this.id,
    required this.nom,
    required this.description,
    this.departementId = '',
    this.departementNom = '', 
    required this.codeFil, 
    required this.codeDep,
  });
}
