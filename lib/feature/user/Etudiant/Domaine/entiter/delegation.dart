import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/type_delegue.dart';

class Delegation {
  final int id;
  final TypeDelegue type;
  final int niveau;
  final int anneeUniv;
  final DateTime dateNomination;

  Delegation({
    required this.id,
    required this.type,
    required this.niveau,
    required this.anneeUniv,
    required this.dateNomination,
  });

  factory Delegation.fromJson(Map<String, dynamic> json) {
    return Delegation(
      id: json['Id'],
      type: TypeDelegue.values.byName(json['type']),
      niveau: json['Niveau'],
      anneeUniv: json['annee_iuniv'],
      dateNomination: json['date_nomination'],
    );
  }
}
