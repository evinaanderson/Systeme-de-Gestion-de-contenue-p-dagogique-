class GroupesEntiter {
  String titre;
  String description;
  String image;
  int id;
  int numberSousGroupe;
  String path;

  GroupesEntiter({
    required this.description,
    required this.image,
    required this.titre,
    required this.id,
    required this.numberSousGroupe,
    required this.path,
  });
  String getTitre() => titre;
  String getImage() => image;
  String getDescription() => description;
  int getId() => id;
  int getNombreSousGroupe() => numberSousGroupe;
  String getPath() => path;
}
