// ============================================================
// cours_impl.dart — lecture depuis SQLite (SgcpDatabase)
// Remplace les données hardcodées par une vraie requête BDD
// ============================================================

import 'package:sgcp/core/data/sgcp_database_local.dart';
import 'package:sgcp/feature/user/Enseignant/Domaine/entite/enseignant_entite.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/repositories/cours_repositories.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

class CoursGetAllImpl implements CoursGetAllRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<List<Cours>> getAllCours(UeEntite ue) async {
    // Requête : cours + UE + enseignant + user, filtrés par code_ue
    final rows = await _db.rawQuery('''
      SELECT
        c.id              AS cours_id,
        c.description     AS cours_description,
        c.online_image_path,
        c.local_image_path,
        c.annee,
        c.status,
        c.etat,
        c.folder_path,
        c.folder_path_online,
        c.folder_local,
        c.date            AS cours_date,
        u.id              AS ue_id,
        u.code_ue,
        u.nom_ue,
        u.semestre,
        u.description     AS ue_description,
        u.folder_path     AS ue_folder_path,
        e.id              AS ens_id,
        e.matricule,
        e.numero_tel,
        e.specialiter,
        e.status          AS ens_status,
        us.id             AS user_id,
        us.nom,
        us.prenom,
        us.email,
        us.password,
        us.device_id,
        us.online_photo,
        us.role
      FROM cours c
      INNER JOIN ues u        ON c.code_ue     = u.code_ue
      INNER JOIN enseignants e ON c.id_enseignant = e.id
      INNER JOIN users us      ON e.id_user     = us.id
      WHERE c.code_ue = ?
      ORDER BY c.date DESC
    ''', [ue.getCodeUe()]);

    return rows.map((row) => _rowToCours(row)).toList();
  }

  Cours _rowToCours(Map<String, dynamic> row) {
    final ueEntite = UeEntite(
      id:          _asInt(row['ue_id']),
      codeUe:      row['code_ue']      as String? ?? '',
      nomUe:       row['nom_ue']       as String? ?? '',
      semestre:    row['semestre']     as String? ?? '',
      description: row['ue_description'] as String? ?? '',
      folderPath:  row['ue_folder_path'] as String? ?? '',
    );

    final enseignant = EnseignantEntite(
      uid:         row['ens_id']    as String? ?? '',
      matricule:   row['matricule'] as String? ?? '',
      numero:      row['numero_tel'] as String? ?? '',
      specialiter: row['specialiter'] as String? ?? '',
      nomUser:     row['nom']       as String? ?? '',
      prenomUser:  row['prenom']    as String? ?? '',
      email:       row['email']     as String? ?? '',
      password:    row['password']  as String? ?? '',
      device_id:   row['device_id'] as String? ?? '',
      roles:       [],
    );

    return Cours(
      id:               _asInt(row['cours_id']),
      description:      row['cours_description'] as String? ?? '',
      image:            row['local_image_path']  as String? ??
                        'assets/images/albert-einstein-great.jpg',
      folderPath:       row['folder_path']       as String? ?? '',
      pathOnline:       row['folder_path_online'] as String? ?? '',
      date:             _parseDate(row['cours_date']),
      status:           _asInt(row['status'] == 'certifier' ? 1 : 0),
      etats:            row['etat'] == 'en cour' ? 1 : 0,
      ue:               ueEntite,
      enseignantEntite: enseignant,
    );
  }

  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is String && v.isNotEmpty) {
      return DateTime.tryParse(v) ?? DateTime.now();
    }
    return DateTime.now();
  }
}

class CoursAddImpl implements CoursAddRepositories {
  @override
  Future<bool> coursAddCours(List<String> chamts) async => true;

  @override
  bool controleChamts(List<String> champs) => true;
}

class CoursDeleteImpl implements CoursDeleteRepositories {
  @override
  Future<bool> coursDeleteCours(Cours cours) async => true;
}

class CoursUpdateImpl implements CoursUpdateRepositories {
  @override
  Future<bool> coursUpdateCours(Cours cours) async => true;
}

class CoursOpenImpl implements CoursOpenRepositories {
  @override
  Future<bool> coursOpenCours(Cours cours) async => true;
}

class CoursExportImpl implements CoursExportRepositories {
  @override
  Future<bool> coursExportCours(Cours cours) async => true;
}























// import 'package:sgcp/feature/user/Enseignant/Domaine/entite/enseignant_entite.dart';
// import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
// import 'package:sgcp/feature/user/Home/Cours/Domain/repositories/cours_repositories.dart';
// import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

// class CoursGetAllImpl implements CoursGetAllRepositories {
//   @override
//   Future<List<Cours>> getAllCours(UeEntite ue) async {
//     return [

//   Cours(
//     id: 1,
//     folderPath: "/cours/algo",
//     date: DateTime.now(),
//     status: 0,
//     etats: 1,
//     ue: UeEntite(
//       id: 1,
//       folderPath: "/ue/algo",
//       codeUe: "INF101",
//       nomUe: "Algorithmique", 
//       description: '',
//     ),
//     enseignantEntite: EnseignantEntite(
    
//       matricule: "ENS001",
//       numero: "690000001",
//       specialiter: "Informatique",
//       nomUser: "Ngono",
//       prenomUser: "Jean",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "jean@uni.cm",
//       device_id: "dev1",
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 2,
//     folderPath: "/cours/poo",
//     date: DateTime(2024,8,13),
//     status: 1,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 2,
//       folderPath: "/ue/poo",
//       codeUe: "INF102",
//       nomUe: "Programmation Orientée Objet",
//     ),
//     enseignantEntite: EnseignantEntite(
    
//       matricule: "ENS002",
//       numero: "690000002",
//       specialiter: "Génie Logiciel",
//       nomUser: "Mballa",
//       prenomUser: "Paul",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "paul@uni.cm",
//       device_id: "dev2", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 3,
//     folderPath: "/cours/reseau",
//     date:DateTime(2024,8,13),
//     status: 0,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 3,
//       folderPath: "/ue/reseau",
//       codeUe: "INF201",
//       nomUe: "Réseaux Informatiques",
//     ),
//     enseignantEntite: EnseignantEntite(
    
//       matricule: "ENS003",
//       numero: "690000003",
//       specialiter: "Réseaux",
//       nomUser: "Essomba",
//       prenomUser: "Alice",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "alice@uni.cm",
//       device_id: "dev3", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 4,
//     folderPath: "/cours/bd",
//     date: DateTime(2024,8,13),
//     status: 1,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 4,
//       folderPath: "/ue/bd",
//       codeUe: "INF202",
//       nomUe: "Bases de Données",
//     ),
//     enseignantEntite: EnseignantEntite(
//       matricule: "ENS004",
    
//       numero: "690000004",
//       specialiter: "Data",
//       nomUser: "Fouda",
//       prenomUser: "Marie",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "marie@uni.cm",
//       device_id: "dev4", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 5,
//     folderPath: "/cours/web",
//     date: DateTime(2024,8,13),
//     status: 0,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 5,
//       folderPath: "/ue/web",
//       codeUe: "INF203",
//       nomUe: "Développement Web",
//     ),
//     enseignantEntite: EnseignantEntite(
//       matricule: "ENS005",
    
//       numero: "690000005",
//       specialiter: "Web",
//       nomUser: "Abena",
//       prenomUser: "David",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "david@uni.cm",
//       device_id: "dev5", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 6,
//     folderPath: "/cours/mobile",
//     date: DateTime(2024,8,13),
//     status: 1,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 6,
//       folderPath: "/ue/mobile",
//       codeUe: "INF204",
//       nomUe: "Développement Mobile",
//     ),
//     enseignantEntite: EnseignantEntite(
//       matricule: "ENS006",
    
//       numero: "690000006",
//       specialiter: "Mobile",
//       nomUser: "Tchameni",
//       prenomUser: "Eric",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "eric@uni.cm",
//       device_id: "dev6", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 7,
//     folderPath: "/cours/ia",
//     date: DateTime(2024,8,13),
//     status: 0,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 7,
//       folderPath: "/ue/ia",
//       codeUe: "INF301",
//       nomUe: "Intelligence Artificielle",
//     ),
//     enseignantEntite: EnseignantEntite(
//       matricule: "ENS007",
    
//       numero: "690000007",
//       specialiter: "IA",
//       nomUser: "Nlend",
//       prenomUser: "Sophie",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "sophie@uni.cm",
//       device_id: "dev7", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 8,
//     folderPath: "/cours/securite",
//     date: DateTime(2024,8,13),
//     status: 1,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 8,
//       folderPath: "/ue/securite",
//       codeUe: "INF302",
//       nomUe: "Sécurité Informatique",
//     ),
//     enseignantEntite: EnseignantEntite(
//       matricule: "ENS008",
    
//       numero: "690000008",
//       specialiter: "CyberSécurité",
//       nomUser: "Onana",
//       prenomUser: "Kevin",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "kevin@uni.cm",
//       device_id: "dev8", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 9,
//     folderPath: "/cours/systeme",
//     date: DateTime(2024,8,13),
//     status: 0,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 9,
//       folderPath: "/ue/systeme",
//       codeUe: "INF303",
//       nomUe: "Systèmes d'Exploitation",
//     ),
//     enseignantEntite: EnseignantEntite(
//       matricule: "ENS009",
    
//       numero: "690000009",
//       specialiter: "Système",
//       nomUser: "Etoa",
//       prenomUser: "Luc",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "luc@uni.cm",
//       device_id: "dev9", 
//       uid: '',
//     ),
//   ),

//   Cours(
//     id: 10,
//     folderPath: "/cours/cloud",
//     date: DateTime(2024,8,13),
//     status: 1,
//     etats: 1,
//     ue: UeEntite(
//       description: '',
//       id: 10,
//       folderPath: "/ue/cloud",
//       codeUe: "INF304",
//       nomUe: "Cloud Computing",
//     ),
//     enseignantEntite: EnseignantEntite(
//       matricule: "ENS010",
    
//       numero: "690000010",
//       specialiter: "Cloud",
//       nomUser: "Biloa",
//       prenomUser: "Anne",
//       roles: [],
//       password: "",
//       // photo: "",
//       email: "anne@uni.cm",
//       device_id: "dev10",
//        uid: '',
//     ),
//   ),
// ];
//   }
// }

// class CoursAddImpl implements CoursAddRepositories {
//   @override
//   Future<bool> coursAddCours(List<String> chamts) async {
//     return true;
//   }

//   bool controleChamts(List<String> champs) {
//     return true;
//   }
// }

// class CoursDeleteImpl implements CoursDeleteRepositories {
//   @override
//   Future<bool> coursDeleteCours(Cours cours) async {
//     return true;
//   }
// }

// class CoursUpdateImpl implements CoursUpdateRepositories {
//   @override
//   Future<bool> coursUpdateCours(Cours cours) async {
//     return true;
//   }
// }

// class CoursOpenImpl implements CoursOpenRepositories {
//   @override
//   Future<bool> coursOpenCours(Cours cours) async {
//     return true;
//   }
// }

// class CoursExportImpl implements CoursExportRepositories {
//   @override
//   Future<bool> coursExportCours(Cours cours) async {
//     return true;
//   }
// }
