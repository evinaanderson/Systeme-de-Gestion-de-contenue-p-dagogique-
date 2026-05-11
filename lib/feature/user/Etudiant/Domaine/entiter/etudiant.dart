import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/delegation.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_path.dart';
import 'package:sgcp/feature/user/user/Domain/entite/type_role_user.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';

class Etudiant extends UserProfile {
  // final String image;
  final String matricule;
  final Delegation? delegation;

  Etudiant({
    // required this.universiter,
    // required this.faculter,
    // required this.filliere,
    // required this.niveau,
    // this.image = 'assets/images/tp.jpeg',
    required this.matricule,
    this.delegation,
    required super.nomUser,
    required super.roles,
    required super.email,
    required super.prenomUser,
    required super.password,
    // required super.photo,
    required super.device_id,
    required super.uid,
    // required super.comptesUsers
  });

  factory Etudiant.fromJson(Map<String, dynamic> json) {
    return Etudiant(
      // universiter: json['Universite'],
      // faculter: json['Faculte'],
      // filliere: json['Filliere'],
      // niveau: json['Niveau'],
      matricule: json['Matricule'],
      nomUser: json['Nom'],
      roles: (json['roles'] as List<dynamic>)
          .map((e) => TypeRoleUser.values.byName(e))
          .toList(),
      email: json['Email'],
      prenomUser: json['Prenom'],
      password: json['Password'],
      // photo: json['Photo'],
      device_id: json['DeviceId'],
      delegation: json['Delegation'] != null
          ? Delegation.fromJson(json['Delegation'])
          : null,
      uid: json['uid'],
      // comptesUsers: (json['comptesUsers'] as List<dynamic>? ?? []).map((e) => AcademicPath.fromJson(e)).toList(),
    );
  }

  String getMatricule() => matricule;
  // String getNiveau() => niveau;
  // String getFilliere() => filliere;
  // String getFaculter() => faculter;
  // String getUniversite() => universiter;
}
