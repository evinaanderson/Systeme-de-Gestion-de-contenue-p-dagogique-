
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';

class IntegrationGetAllFillier implements FilliereRepositories {
  @override
  Future<List<FilliereModelIntegration>> getAlFilliere(String idFaculte) async {
    // 1. Départements de la faculté
    final deptSnap = await FirebaseFirestore.instance
        .collection('departements')
        .where('id_faculte', isEqualTo: idFaculte)
        .get();

    if (deptSnap.docs.isEmpty) return [];

    // 2. Filières de ces départements
    final deptIds = deptSnap.docs.map((d) => d.id).toList();

    // Map id → nom pour retrouver le nom du département facilement
    final deptNoms = {for (final d in deptSnap.docs) d.id: d['nom_departement'] as String? ?? ''};

    final depCodes = {for (final d in deptSnap.docs) d.id: d['code'] as String? ?? ''};

    final filSnap = await FirebaseFirestore.instance
        .collection('filieres')
        .where('id_departement', whereIn: deptIds)
        .get();

    return filSnap.docs.map((doc) {
      final deptId = doc['id_departement'] as String? ?? '';
      return FilliereModelIntegration(
        id:            doc.id,
        nom:           doc['nom_filiere']  as String? ?? '',
        description:   doc['description'] as String? ?? '',
        departementId: deptId,
        departementNom: deptNoms[deptId] ?? '', 
        codeDep: depCodes[deptId] ?? '',
        codeFil: doc['code'] as String? ?? '', 
      );
    }).toList();
  }
}
