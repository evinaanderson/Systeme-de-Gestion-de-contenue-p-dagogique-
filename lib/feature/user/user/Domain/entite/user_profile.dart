import 'package:sgcp/feature/user/user/Domain/entite/academic_path.dart';
import 'package:sgcp/feature/user/user/Domain/entite/type_role_user.dart';

class UserProfile {
  final String nomUser;
  final String prenomUser;
  final String uid;
  final String email;
  final String? localPhoto;
  final String? onlinePhoto;
  final String device_id;
  final String password;
  final List<TypeRoleUser>? roles;
  // final List<AcademicPath> comptesUsers;

  UserProfile({
    required this.nomUser,
    required this.password,
    required this.roles,
    required this.email,
    required this.prenomUser,
    required this.device_id, 
    required this.uid, 
    this.localPhoto, 
    this.onlinePhoto,
    // required this.comptesUsers, 
  });

  String getNom() => nomUser;
  String getPrenom() => prenomUser;
  String getEmail() => email;
  // String getPhoto() => (photo == null || photo!.isEmpty)
  //     ? 'assets/images/default/Etudiant/DefaultUser/Poo.jpeg'
  //     : photo!;
  String getDeviceId() => device_id;
  String getPassword() => password;
  bool hasRole(TypeRoleUser r) => roles!.contains(r);

  Map<String, dynamic> toJson() {
    return {
      "nomUser": nomUser,
      "prenomUser": prenomUser,
      'uid': uid,
      "email": email,
      "device_id": device_id,
      "password": password,
      "roles": roles?.map((e) => e.name).toList(),
      "localPhoto": localPhoto,
      "onlinePhoto": onlinePhoto,
      // "comptesUsers":comptesUsers.map((e) => e.toJson()).toList(),

    };
  }
  factory UserProfile.fromJson(
  Map<String, dynamic> json,
  ) {
    return UserProfile(
      uid: json['uid'],
      nomUser: json['nomUser'],
      prenomUser: json['prenomUser'],
      email: json['email'],
      device_id: json['device_id'],
      password: json['password'],
      localPhoto: json["localPhoto"] as String?,   
      onlinePhoto: json["onlinePhoto"] as String?, 
      roles: (json['roles'] as List<dynamic>? ?? []).map((e) => TypeRoleUser.values.byName(e),).toList(),
      // comptesUsers: (json['comptesUsers'] as List<dynamic>? ?? []).map((e) => AcademicPath.fromJson(e)).toList(),
    );
  }
}
