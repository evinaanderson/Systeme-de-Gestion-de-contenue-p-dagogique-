import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/etudiant.dart';

abstract class EtudiantRepositories {
  Future<List<Etudiant>> getAllCompte();
  Future<Etudiant> getInfosCompte();
}
