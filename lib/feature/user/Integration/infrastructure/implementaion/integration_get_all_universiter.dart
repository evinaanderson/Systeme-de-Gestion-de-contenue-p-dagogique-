
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';

class IntegrationGetAllUniversiter implements UniversityRepositories{
  @override
  Future<List<UniversiteModelIntegration>> getAllUniversities() async {
    final snap = await FirebaseFirestore.instance.collection('universites').get();
    return snap.docs.map((doc) => UniversiteModelIntegration(
      id: doc.id,
      nom: doc['nom_universite'],
      description: doc['description'],
      code: doc['code']

    )).toList();
  }
}
