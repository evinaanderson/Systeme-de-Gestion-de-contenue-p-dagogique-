class UserProfile {
  final String nomUser;
  final String prenomUser;
  final String email;
  final String photo;
  final int idUser;
  final String password;
  final String role;

  UserProfile({
    required this.nomUser,
    this.password = "12345",
    this.role = 'Etudiants',
    this.idUser = 4,
    required this.email,
    required this.prenomUser,
    this.photo = 'assets/images/Poo.jpeg'
  });
}
