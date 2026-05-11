import 'package:sgcp/feature/user/Enseignant/Domaine/entite/enseignant_entite.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/repositories/cours_repositories.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

class CoursGetAllImpl implements CoursGetAllRepositories {
  @override
  Future<List<Cours>> getAllCours(UeEntite ue) async {
    return [

  Cours(
    id: 1,
    folderPath: "/cours/algo",
    date: DateTime.now(),
    status: 0,
    etats: 1,
    ue: UeEntite(
      id: 1,
      folderPath: "/ue/algo",
      codeUe: "INF101",
      nomUe: "Algorithmique",
    ),
    enseignantEntite: EnseignantEntite(
    
      matricule: "ENS001",
      numero: "690000001",
      specialiter: "Informatique",
      nomUser: "Ngono",
      prenomUser: "Jean",
      roles: [],
      password: "",
      // photo: "",
      email: "jean@uni.cm",
      device_id: "dev1",
      uid: '',
    ),
  ),

  Cours(
    id: 2,
    folderPath: "/cours/poo",
    date: DateTime(2024,8,13),
    status: 1,
    etats: 1,
    ue: UeEntite(
      id: 2,
      folderPath: "/ue/poo",
      codeUe: "INF102",
      nomUe: "Programmation Orientée Objet",
    ),
    enseignantEntite: EnseignantEntite(
    
      matricule: "ENS002",
      numero: "690000002",
      specialiter: "Génie Logiciel",
      nomUser: "Mballa",
      prenomUser: "Paul",
      roles: [],
      password: "",
      // photo: "",
      email: "paul@uni.cm",
      device_id: "dev2", 
      uid: '',
    ),
  ),

  Cours(
    id: 3,
    folderPath: "/cours/reseau",
    date:DateTime(2024,8,13),
    status: 0,
    etats: 1,
    ue: UeEntite(
      id: 3,
      folderPath: "/ue/reseau",
      codeUe: "INF201",
      nomUe: "Réseaux Informatiques",
    ),
    enseignantEntite: EnseignantEntite(
    
      matricule: "ENS003",
      numero: "690000003",
      specialiter: "Réseaux",
      nomUser: "Essomba",
      prenomUser: "Alice",
      roles: [],
      password: "",
      // photo: "",
      email: "alice@uni.cm",
      device_id: "dev3", 
      uid: '',
    ),
  ),

  Cours(
    id: 4,
    folderPath: "/cours/bd",
    date: DateTime(2024,8,13),
    status: 1,
    etats: 1,
    ue: UeEntite(
      id: 4,
      folderPath: "/ue/bd",
      codeUe: "INF202",
      nomUe: "Bases de Données",
    ),
    enseignantEntite: EnseignantEntite(
      matricule: "ENS004",
    
      numero: "690000004",
      specialiter: "Data",
      nomUser: "Fouda",
      prenomUser: "Marie",
      roles: [],
      password: "",
      // photo: "",
      email: "marie@uni.cm",
      device_id: "dev4", 
      uid: '',
    ),
  ),

  Cours(
    id: 5,
    folderPath: "/cours/web",
    date: DateTime(2024,8,13),
    status: 0,
    etats: 1,
    ue: UeEntite(
      id: 5,
      folderPath: "/ue/web",
      codeUe: "INF203",
      nomUe: "Développement Web",
    ),
    enseignantEntite: EnseignantEntite(
      matricule: "ENS005",
    
      numero: "690000005",
      specialiter: "Web",
      nomUser: "Abena",
      prenomUser: "David",
      roles: [],
      password: "",
      // photo: "",
      email: "david@uni.cm",
      device_id: "dev5", 
      uid: '',
    ),
  ),

  Cours(
    id: 6,
    folderPath: "/cours/mobile",
    date: DateTime(2024,8,13),
    status: 1,
    etats: 1,
    ue: UeEntite(
      id: 6,
      folderPath: "/ue/mobile",
      codeUe: "INF204",
      nomUe: "Développement Mobile",
    ),
    enseignantEntite: EnseignantEntite(
      matricule: "ENS006",
    
      numero: "690000006",
      specialiter: "Mobile",
      nomUser: "Tchameni",
      prenomUser: "Eric",
      roles: [],
      password: "",
      // photo: "",
      email: "eric@uni.cm",
      device_id: "dev6", 
      uid: '',
    ),
  ),

  Cours(
    id: 7,
    folderPath: "/cours/ia",
    date: DateTime(2024,8,13),
    status: 0,
    etats: 1,
    ue: UeEntite(
      id: 7,
      folderPath: "/ue/ia",
      codeUe: "INF301",
      nomUe: "Intelligence Artificielle",
    ),
    enseignantEntite: EnseignantEntite(
      matricule: "ENS007",
    
      numero: "690000007",
      specialiter: "IA",
      nomUser: "Nlend",
      prenomUser: "Sophie",
      roles: [],
      password: "",
      // photo: "",
      email: "sophie@uni.cm",
      device_id: "dev7", 
      uid: '',
    ),
  ),

  Cours(
    id: 8,
    folderPath: "/cours/securite",
    date: DateTime(2024,8,13),
    status: 1,
    etats: 1,
    ue: UeEntite(
      id: 8,
      folderPath: "/ue/securite",
      codeUe: "INF302",
      nomUe: "Sécurité Informatique",
    ),
    enseignantEntite: EnseignantEntite(
      matricule: "ENS008",
    
      numero: "690000008",
      specialiter: "CyberSécurité",
      nomUser: "Onana",
      prenomUser: "Kevin",
      roles: [],
      password: "",
      // photo: "",
      email: "kevin@uni.cm",
      device_id: "dev8", 
      uid: '',
    ),
  ),

  Cours(
    id: 9,
    folderPath: "/cours/systeme",
    date: DateTime(2024,8,13),
    status: 0,
    etats: 1,
    ue: UeEntite(
      id: 9,
      folderPath: "/ue/systeme",
      codeUe: "INF303",
      nomUe: "Systèmes d'Exploitation",
    ),
    enseignantEntite: EnseignantEntite(
      matricule: "ENS009",
    
      numero: "690000009",
      specialiter: "Système",
      nomUser: "Etoa",
      prenomUser: "Luc",
      roles: [],
      password: "",
      // photo: "",
      email: "luc@uni.cm",
      device_id: "dev9", 
      uid: '',
    ),
  ),

  Cours(
    id: 10,
    folderPath: "/cours/cloud",
    date: DateTime(2024,8,13),
    status: 1,
    etats: 1,
    ue: UeEntite(
      id: 10,
      folderPath: "/ue/cloud",
      codeUe: "INF304",
      nomUe: "Cloud Computing",
    ),
    enseignantEntite: EnseignantEntite(
      matricule: "ENS010",
    
      numero: "690000010",
      specialiter: "Cloud",
      nomUser: "Biloa",
      prenomUser: "Anne",
      roles: [],
      password: "",
      // photo: "",
      email: "anne@uni.cm",
      device_id: "dev10",
       uid: '',
    ),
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
