// ============================================================
// examens_impl.dart — lecture depuis SQLite (SgcpDatabase)
// Remplace les listes hardcodées par des requêtes BDD réelles
// ============================================================

import 'package:sgcp/core/data/sgcp_database_local.dart';
import 'package:sgcp/feature/user/Enseignant/Domaine/entite/enseignant_entite.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/type_evaluation_enum.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Repositories/examen_repositories.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

class ExamensGetAllImpl implements ExamensGetAllRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  // ── Requête commune : examens filtrés par type ──────────
  Future<List<ExamensEntiter>> _getByType(String typeExamen) async {
    final rows = await _db.rawQuery('''
      SELECT
        ex.id              AS exam_id,
        ex.titre,
        ex.folder_path,
        ex.folder_path_online,
        ex.folder_local,
        ex.type_examen,
        ex.annee,
        ex.description     AS exam_description,
        u.id               AS ue_id,
        u.code_ue,
        u.nom_ue,
        u.semestre,
        u.description      AS ue_description,
        u.folder_path      AS ue_folder_path,
        e.id               AS ens_id,
        e.matricule,
        e.numero_tel,
        e.specialiter,
        us.nom,
        us.prenom,
        us.email,
        us.password,
        us.device_id,
        us.online_photo
      FROM examens ex
      INNER JOIN ues u         ON ex.code_ue      = u.code_ue
      INNER JOIN enseignants e  ON ex.id_enseignant = e.id
      INNER JOIN users us       ON e.id_user        = us.id
      WHERE ex.type_examen = ?
      ORDER BY ex.annee DESC
    ''', [typeExamen]);

    return rows.map((row) => _rowToExamen(row)).toList();
  }

  ExamensEntiter _rowToExamen(Map<String, dynamic> row) {
    final ue = UeEntite(
      id:          _asInt(row['ue_id']),
      codeUe:      row['code_ue']       as String? ?? '',
      nomUe:       row['nom_ue']        as String? ?? '',
      semestre:    row['semestre']      as String? ?? '',
      description: row['ue_description'] as String? ?? '',
      folderPath:  row['ue_folder_path'] as String? ?? '',
    );

    final ens = EnseignantEntite(
      uid:         row['ens_id']     as String? ?? '',
      matricule:   row['matricule']  as String? ?? '',
      numero:      row['numero_tel'] as String? ?? '',
      specialiter: row['specialiter'] as String? ?? '',
      nomUser:     row['nom']        as String? ?? '',
      prenomUser:  row['prenom']     as String? ?? '',
      email:       row['email']      as String? ?? '',
      password:    row['password']   as String? ?? '',
      device_id:   row['device_id']  as String? ?? '',
      roles:       [],
    );

    return ExamensEntiter(
      id:          _asInt(row['exam_id']),
      libelle:     row['titre']            as String? ?? '',
      description: row['exam_description'] as String? ?? '',
      folder:      row['folder_path']      as String? ?? '',
      date:        DateTime.now(),   // pas de date dans le schéma examens
      type:        _typeFromString(row['type_examen'] as String? ?? ''),
      ue:          ue,
      eE:          ens,
    );
  }

  TypeEvaluationEnum _typeFromString(String t) {
    switch (t) {
      case 'controle_continue':        return TypeEvaluationEnum.CC;
      case 'session_normale':          return TypeEvaluationEnum.SN;
      case 'session_rattrapage':       return TypeEvaluationEnum.SR;
      case 'travaux_pratique':         return TypeEvaluationEnum.TP;
      case 'travaux_pratique_etudiant':return TypeEvaluationEnum.TP; // TPE → TP si pas d'enum dédié
      case 'rapport_stage':            return TypeEvaluationEnum.R;
      default:                         return TypeEvaluationEnum.CC;
    }
  }

  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  @override
  Future<List<ExamensEntiter>> getAllExamensCC() =>
      _getByType('controle_continue');

  @override
  Future<List<ExamensEntiter>> getAllExamensSN() =>
      _getByType('session_normale');

  @override
  Future<List<ExamensEntiter>> getAllExamensSR() =>
      _getByType('session_rattrapage');

  @override
  Future<List<ExamensEntiter>> getAllExamensTP() async {
    // TP + TPE combinés
    final tp  = await _getByType('travaux_pratique');
    final tpe = await _getByType('travaux_pratique_etudiant');
    return [...tp, ...tpe];
  }

  @override
  Future<List<ExamensEntiter>> getAllExamensR() =>
      _getByType('rapport_stage');
}

class ExamensAddImpl implements ExamensAddRepositories {
  @override
  Future<bool> examensAddExamens(List<String> chamts) async => true;
}

class ExamensDeleteImpl implements ExamensDeleteRepositories {
  @override
  Future<bool> examensDeleteExamens(ExamensEntiter examens) async => true;
}

class ExamensUpdateImpl implements ExamensUpdateRepositories {
  @override
  Future<bool> examensUpdateExamens(ExamensEntiter examens) async => true;
}

class ExamensOpenImpl implements ExamensOpenRepositories {
  @override
  Future<bool> examensOpenExamens(ExamensEntiter examens) async => true;
}

class ExamensExportImpl implements ExamensExportRepositories {
  @override
  Future<bool> examensExportExamens(ExamensEntiter examens) async => true;
}

















// import 'package:sgcp/feature/user/Enseignant/Domaine/entite/enseignant_entite.dart';
// import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/examens_Entiter.dart';
// import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/type_evaluation_enum.dart';
// import 'package:sgcp/feature/user/Home/Examens/Domainr/Repositories/examen_repositories.dart';
// import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

// class ExamensGetAllImpl implements ExamensGetAllRepositories {
//   @override
//   Future<List<ExamensEntiter>> getAllExamensCC() async {
//     return [
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.CC,
//         ue: UeEntite(
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique", 
//           description: '',
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//      ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.CC,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.CC,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.CC,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.CC,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//     ];
//   }

//   @override
//   Future<List<ExamensEntiter>> getAllExamensSN() async {
//     return [
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SN,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SN,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SN,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SN,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SN,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SN,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//     ];
//   }

//   @override
//   Future<List<ExamensEntiter>> getAllExamensSR() async {
//     return [
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.SR,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//     ];
//   }

//   @override
//   Future<List<ExamensEntiter>> getAllExamensTP() async {
//     return [
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.TP,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),

//     ];
//   }

//   @override
//   Future<List<ExamensEntiter>> getAllExamensR() async {
//     return [
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),

//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),

//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),

//       ExamensEntiter(
//         libelle: 'Chapitre 1',
//         date: DateTime(2006,1,16),
//         description: "Une description sur le ExamensEntiter",
//         id: 1,
//         folder: "nom",
//         type: TypeEvaluationEnum.R,
//         ue: UeEntite(
//           description: '',
//           id: 1,
//           folderPath: "/ue/algo",
//           codeUe: "INF101",
//           nomUe: "Algorithmique",
//         ),
//         eE: EnseignantEntite(
        
//           uid: "",
//           matricule: "ENS001",
//           numero: "690000001",
//           specialiter: "Informatique",
//           nomUser: "Ngono",
//           prenomUser: "Jean",
//           roles: [],
//           password: "",
//           // photo: "",
//           email: "jean@uni.cm",
//           device_id: "dev1",
//         ),
//       ),
      
//     ];
//   }
// }

// class ExamensAddImpl implements ExamensAddRepositories {
//   @override
//   Future<bool> examensAddExamens(List<String> chamts) async {
//     return true;
//   }
// }

// class ExamensDeleteImpl implements ExamensDeleteRepositories {
//   @override
//   Future<bool> examensDeleteExamens(ExamensEntiter Examens)async {
//     return true;
//   }
// }

// class ExamensUpdateImpl implements ExamensUpdateRepositories {
//   @override
//   Future<bool> examensUpdateExamens(ExamensEntiter Examens) async{
//     return true;
//   }
// }

// class ExamensOpenImpl implements ExamensOpenRepositories {
//   @override
//   Future<bool> examensOpenExamens(ExamensEntiter Examens) async{
//     return true;
//   }
// }

// class ExamensExportImpl implements ExamensExportRepositories {
//   @override
//   Future<bool> examensExportExamens(ExamensEntiter Examens) async {
//     return true;
//   }
// }
