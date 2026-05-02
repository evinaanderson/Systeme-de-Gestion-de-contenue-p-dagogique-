
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/repositories/groupe_repositories.dart';

class GroupeImpl implements GroupeUpdateRepositories {
  @override
  Future<bool> updateGroupe(GroupesEntiter ge) async {
    return true;
  }

  @override
  bool controleChamts(GroupesEntiter ge) {
    return true;
  }
}

class GroupeGetAllImpl implements GroupeGetAllRepositories {
  @override
  Future<List<GroupesEntiter>> getAllSousGroupe(GroupesEntiter ge) async {
    return [
      GroupesEntiter(
        titre: "Groupe A",
        description: "Description du Groupe A",
        image: "assets/images/tp.jpeg",
        id: 1,
        numberSousGroupe: 3,
        path: "/groupes/a",
      ),
      GroupesEntiter(
        titre: "Groupe B",
        description: "Description du Groupe B",
        image: "assets/images/tp.jpeg",
        id: 2,
        numberSousGroupe: 2,
        path: "/groupes/b",
      ),
      GroupesEntiter(
        titre: "Groupe C",
        description: "Description du Groupe C",
        image: "assets/images/tp.jpeg",
        id: 3,
        numberSousGroupe: 5,
        path: "/groupes/c",
      ),
      GroupesEntiter(
        titre: "Groupe A",
        description: "Description du Groupe A",
        image: "assets/images/tp.jpeg",
        id: 1,
        numberSousGroupe: 3,
        path: "/groupes/a",
      ),
      GroupesEntiter(
        titre: "Groupe B",
        description: "Description du Groupe B",
        image: "assets/images/tp.jpeg",
        id: 2,
        numberSousGroupe: 2,
        path: "/groupes/b",
      ),
      GroupesEntiter(
        titre: "Groupe C",
        description: "Description du Groupe C",
        image: "assets/images/tp.jpeg",
        id: 3,
        numberSousGroupe: 5,
        path: "/groupes/c",
      ),GroupesEntiter(
        titre: "Groupe A",
        description: "Description du Groupe A",
        image: "assets/images/tp.jpeg",
        id: 1,
        numberSousGroupe: 3,
        path: "/groupes/a",
      ),
      GroupesEntiter(
        titre: "Groupe B",
        description: "Description du Groupe B",
        image: "assets/images/tp.jpeg",
        id: 2,
        numberSousGroupe: 2,
        path: "/groupes/b",
      ),
      GroupesEntiter(
        titre: "Groupe C",
        description: "Description du Groupe C",
        image: "assets/images/tp.jpeg",
        id: 3,
        numberSousGroupe: 5,
        path: "/groupes/c",
      ),
      GroupesEntiter(
        titre: "Groupe D",
        description: "Description du Groupe D",
        image: "assets/images/tp.jpeg",
        id: 4,
        numberSousGroupe: 1,
        path: "/groupes/d",
      ),
      GroupesEntiter(
        titre: "Groupe E",
        description: "Description du Groupe E",
        image: "assets/images/tp.jpeg",
        id: 5,
        numberSousGroupe: 4,
        path: "/groupes/e",
      ),
      GroupesEntiter(
        titre: "Groupe F",
        description: "Description du Groupe F",
        image: "assets/images/tp.jpeg",
        id: 6,
        numberSousGroupe: 2,
        path: "/groupes/f",
      ),
    ];
  }
  @override
  Future<List<GroupesEntiter>> getAllGroupe() async {
    return [
  GroupesEntiter(
    titre: "Groupe A",
    description: "Description du Groupe A",
    image: "assets/images/tp.jpeg",
    id: 1,
    numberSousGroupe: 3,
    path: "/groupes/a",
  ),
  GroupesEntiter(
    titre: "Groupe B",
    description: "Description du Groupe B",
    image: "assets/images/tp.jpeg",
    id: 2,
    numberSousGroupe: 2,
    path: "/groupes/b",
  ),
  GroupesEntiter(
    titre: "Groupe C",
    description: "Description du Groupe C",
    image: "assets/images/tp.jpeg",
    id: 3,
    numberSousGroupe: 5,
    path: "/groupes/c",
  ),
  GroupesEntiter(
    titre: "Groupe D",
    description: "Description du Groupe D",
    image: "assets/images/tp.jpeg",
    id: 4,
    numberSousGroupe: 1,
    path: "/groupes/d",
  ),
  GroupesEntiter(
    titre: "Groupe E",
    description: "Description du Groupe E",
    image: "assets/images/tp.jpeg",
    id: 5,
    numberSousGroupe: 4,
    path: "/groupes/e",
  ),
  GroupesEntiter(
    titre: "Groupe F",
    description: "Description du Groupe F",
    image: "assets/images/tp.jpeg",
    id: 6,
    numberSousGroupe: 2,
    path: "/groupes/f",
  ),
  GroupesEntiter(
        titre: "Groupe A",
        description: "Description du Groupe A",
        image: "assets/images/tp.jpeg",
        id: 1,
        numberSousGroupe: 3,
        path: "/groupes/a",
      ),
      GroupesEntiter(
        titre: "Groupe B",
        description: "Description du Groupe B",
        image: "assets/images/tp.jpeg",
        id: 2,
        numberSousGroupe: 2,
        path: "/groupes/b",
      ),
      GroupesEntiter(
        titre: "Groupe C",
        description: "Description du Groupe C",
        image: "assets/images/tp.jpeg",
        id: 3,
        numberSousGroupe: 5,
        path: "/groupes/c",
      ),
];


  }
}

class GroupeAddImpl implements GroupeAddRepositories {
  @override
  Future<bool> addGroupe(List<String> ge) async {
    return true;
  }

  @override
  bool controleChamts(List<String> chamts) {
    return true;
  }
}

class GroupeExportImpl implements GroupeExportRepositories {
  @override
  Future<bool> exporterGroupe(GroupesEntiter ge) async {
    // final tempDir = await getApplicationSupportDirectory();
    // final file = File('${tempDir.path}/docs_tech/Cours_UML.pdf');
    return true;
  }
}

class GroupeDeleteImpl implements GroupeDeleteRepositories {
  @override
  Future<bool> deleteGroupe(int id) async {
    return true;
  }
}
