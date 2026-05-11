import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/etudiant.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/repositories/etudiant_repositories.dart';

class UserGetInfosCompteImpl implements EtudiantRepositories {
  @override
  Future<List<Etudiant>> getAllCompte() async {
    return [
      Etudiant( matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', device_id: '', uid: ''),
      Etudiant( matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', device_id: '', uid: ''),
      Etudiant( matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', device_id: '', uid: '')
    ];
  }
  
  @override
  Future<Etudiant> getInfosCompte() async {
    return Etudiant( matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', device_id: '', uid: '');
  }
}

