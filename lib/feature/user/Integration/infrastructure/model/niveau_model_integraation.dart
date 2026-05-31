class NiveauModelIntegraation {
  final String id;
  final String nom;
  final String codeNiveau;
  final String cycleId; // ← NOUVEAU : id du cycle parent
  final String codecycle;
  final String cycleNom; // ← NOUVEAU : nom du cycle parent

  const NiveauModelIntegraation({
    required this.id,
    required this.nom,
    this.cycleId = '',
    this.cycleNom = '', 
    required this.codeNiveau, 
    required this.codecycle,
  });
}
