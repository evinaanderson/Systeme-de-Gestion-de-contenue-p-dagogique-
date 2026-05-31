
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';

class IntegrationGetAllFaculter implements FaculterRepositories{
  @override
  Future<List<FaculterModelIntegretion>> getAllFaculter(String idUniversite) async {
    final snap = await FirebaseFirestore.instance
        .collection('facultes')
        .where('id_universite', isEqualTo: idUniversite)
        .get();
    return snap.docs.map((doc) => FaculterModelIntegretion(
      id: doc.id,
      nom: doc['nom_faculte'],
      description: doc['description'],
      code: doc['code'],
    )).toList();
  }
}
