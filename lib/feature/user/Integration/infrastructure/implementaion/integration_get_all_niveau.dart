import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';

class IntegrationGetAllNiveau implements NiveauRepositories {
  @override
  Future<List<NiveauModelIntegraation>> getAllNiveau(String idFiliere) async {
    // 1. Cycles de la filière
    final cycleSnap = await FirebaseFirestore.instance
        .collection('cycles')
        .where('id_filiere', isEqualTo: idFiliere)
        .get();

    if (cycleSnap.docs.isEmpty) return [];

    // Map id → libelle et code du cycle
    final cycleNoms = {for (final c in cycleSnap.docs) c.id: c['libelle'] as String? ?? ''};

    final codeCycles = {for (final c in cycleSnap.docs) c.id: c['code'] as String? ?? ''};

    final cycleIds  = cycleSnap.docs.map((d) => d.id).toList();

    // 2. Niveaux de ces cycles
    final nivSnap = await FirebaseFirestore.instance
        .collection('niveaux')
        .where('id_cycle', whereIn: cycleIds)
        .get();

    return nivSnap.docs.map((doc) {
      final cycleId = doc['id_cycle'] as String? ?? '';
      return NiveauModelIntegraation(
        id:       doc.id,
        nom:      doc['libelle'] as String? ?? '',
        codeNiveau: doc['code'] as String? ?? '', 
        cycleId:  cycleId,
        cycleNom: cycleNoms[cycleId] ?? '', 
        codecycle: codeCycles[cycleId] ?? '',
      );
    }).toList();
  }
}