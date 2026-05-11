import 'package:sgcp/feature/user/Enseignant/Domaine/entite/respansibilite_pedagogique.dart';
import 'package:sgcp/feature/user/user/Domain/entite/type_role_user.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';

class EnseignantEntite extends UserProfile {
  final String matricule;
  final String numero;
  final String specialiter;
  final List<ResponsabilitePedagogique> responsabilites;

  EnseignantEntite({
    required this.matricule,
    required this.numero,
    required this.specialiter,
    required super.nomUser,
    required super.prenomUser,
    required super.roles,
    required super.password,
    // required super.photo,
    required super.email,
    required super.device_id,

    this.responsabilites = const [],
    required super.uid,
    // required super.comptesUsers,
  });
  factory EnseignantEntite.fromJson(Map<String, dynamic> json) {
    return EnseignantEntite(
      numero: json['Universite'],
      specialiter: json['Faculte'],
      matricule: json['Matricule'],
      nomUser: json['Nom'],
      roles: (json['Roles'] as List)
          .map((r) => TypeRoleUser.values.byName(r))
          .toList(),
      email: json['Email'],
      prenomUser: json['Prenom'],
      password: json['Password'],
      // photo: json['Photo'],
      device_id: json['DeviceId'],
      uid: json['uid'],
      // comptesUsers: [],
    );
  }

  bool estRespPedag(int filiereId, int anneeUniv) {
    return responsabilites.any(
      (r) => r?.filiereId == filiereId && r.anneeUniv == anneeUniv,
    );
  }

  String getMatricule() => matricule;
  String getNumero() => numero;
  String getSpecialiter() => specialiter;
  String getImage() => "as"; //getPhoto();
}
