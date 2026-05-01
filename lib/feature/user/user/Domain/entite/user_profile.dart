import 'package:sgcp/feature/user/user/Domain/entite/type_role_user.dart';

class UserProfile {
  final String nomUser;
  final String prenomUser;
  final String email;
  final String photo;
  final int idUser;
  final String device_id;
  final String password;
  final List<TypeRoleUser> roles;

  UserProfile({
    required this.nomUser,
    required this.password,
    required this.roles,
    required this.idUser,
    required this.email,
    required this.prenomUser,
    required this.photo,
    required this.device_id,
  });

  String getNom() => nomUser;
  String getPrenom() => prenomUser;
  String getEmail() => email;
  String getPhoto() => photo;
  int getIdUser() => idUser;
  String getDeviceId() => device_id;
  String getPassword() => password;
  bool hasRole(TypeRoleUser r) => roles.contains(r);
}
