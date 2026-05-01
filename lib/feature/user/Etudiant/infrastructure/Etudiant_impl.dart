import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/etudiant.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/repositories/etudiant_repositories.dart';

class UserGetInfosCompteImpl implements EtudiantRepositories {
  @override
  Future<List<Etudiant>> getAllCompte() async {
    return [
      Etudiant(universiter: "Universiter d'Ebolowa", faculter: "faculter des sciences", filliere: "technologie de l'information et de la communication", niveau: "License 1", matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', idUser: 2, photo: '', device_id: ''),
      Etudiant(universiter: "universiter de Maroua", faculter: "faculter dessciences juridique et politique", filliere: "Droi publique", niveau: "master 2", matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', idUser: 4, photo: '', device_id: ''),
      Etudiant(universiter: "universiter yaounde 1", faculter: "faculter des lettres et art", filliere: "science economique", niveau: "licence 2", matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', idUser: 4, photo: '', device_id: '')
    ];
  }
  
  @override
  Future<Etudiant> getInfosCompte() async {
    return Etudiant(universiter: "Universiter d'Ebolowa", faculter: "faculter des sciences", filliere: "technologie de l'information et de la communication", niveau: "License 2", matricule: '', nomUser: '', roles: [], email: '', prenomUser: '', password: '', idUser: 6, photo: '', device_id: '');
  }
}

