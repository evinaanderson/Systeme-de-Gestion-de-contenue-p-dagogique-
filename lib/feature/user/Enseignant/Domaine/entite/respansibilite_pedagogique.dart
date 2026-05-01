class ResponsabilitePedagogique {
  final int id;
  final int filiereId;
  final int anneeUniv;
  final String type; // 'COORDONNATEUR_L1', 'CHEF_DEPT'

  ResponsabilitePedagogique({
    required this.id,
    required this.filiereId,
    required this.anneeUniv,
    required this.type,
  });

  factory ResponsabilitePedagogique.fromJson(Map<String, dynamic> json) {
    return ResponsabilitePedagogique(
      id: json['id'],
      filiereId: json['filiere_id'],
      anneeUniv: json['annee_univ'],
      type: json['type'],
    );
  }
}
