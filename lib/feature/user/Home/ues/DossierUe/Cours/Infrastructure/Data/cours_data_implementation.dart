import 'package:sgcp/feature/user/Home/ues/DossierUe/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/ues/DossierUe/Cours/Domain/repositories/cours_repositories.dart';

class CoursGetAllImpl implements CoursGetAllRepositories {
  @override
  Future<List<Cours>> getAllCours() async {
    return [
      Cours(
        nom: 'Chapitre 1',
        titre: "Titre du cours",
        description: "Une description sur le cours",
        image: "assets/images/albert-einstein-great.jpg",
        id: 1,
        folderPath: "nom",
      ),
      Cours(
        nom: 'Chapitre 2',
        titre: "Titre du cours",
        description: "Une description sur le cours",
        image: "assets/images/albert-einstein-great.jpg",
        id: 2,
        folderPath: "nom",
      ),
      Cours(
        nom: 'Chapitre 2',
        titre: "Titre du cours",
        description: "Une description sur le cours",
        image: "assets/images/albert-einstein-great.jpg",
        id: 4,
        folderPath: "nom",
      ),
      Cours(
        nom: 'Chapitre 3',
        titre: "Titre du cours",
        description: "Une description sur le cours",
        image: "assets/images/albert-einstein-great.jpg",
        id: 5,
        folderPath: "nom",
      ),
      Cours(
        nom: 'Chapitre 4',
        titre: "Titre du cours",
        description: "Une description sur le cours",
        image: "assets/images/albert-einstein-great.jpg",
        id: 6,
        folderPath: "nom",
      ),
      Cours(
        nom: 'Chapitre 5',
        titre: "Titre du cours",
        description: "Une description sur le cours",
        image: "assets/images/albert-einstein-great.jpg",
        id: 7,
        folderPath: "nom",
      ),
    ];
  }
}

class CoursAddImpl implements CoursAddRepositories {
  @override
  Future<bool> coursAddCours(List<String> chamts) async {
    return true;
  }

  bool controleChamts(List<String> champs) {
    return true;
  }
}

class CoursDeleteImpl implements CoursDeleteRepositories {
  @override
  Future<bool> coursDeleteCours(Cours cours) async {
    return true;
  }
}

class CoursUpdateImpl implements CoursUpdateRepositories {
  @override
  Future<bool> coursUpdateCours(Cours cours) async {
    return true;
  }
}

class CoursOpenImpl implements CoursOpenRepositories {
  @override
  Future<bool> coursOpenCours(Cours cours) async {
    return true;
  }
}

class CoursExportImpl implements CoursExportRepositories {
  @override
  Future<bool> coursExportCours(Cours cours) async {
    return true;
  }
}
