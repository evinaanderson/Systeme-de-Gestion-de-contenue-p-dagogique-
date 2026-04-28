class UserCompte {
  String universiter;
  String faculter;
  String filliere;
  String niveau;
  String image;

  UserCompte({
    required this.universiter,
    required this.faculter,
    required this.filliere,
    required this.niveau,
    this.image = 'assets/images/tp.jpeg',
  });
}
