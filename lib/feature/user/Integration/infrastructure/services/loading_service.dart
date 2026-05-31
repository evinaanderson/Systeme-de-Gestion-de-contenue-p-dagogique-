// ============================================================
// loading_service.dart — SGCP v7
// Améliorations :
//   1. _syncCours   : filtre par code_ue présents en BDD locale
//                     + chargement des chapitres/fichiers
//   2. _syncExamens : idem, charge aussi les fichiers_examens
//                     + supporte CC/SN/SR/TP/TPE/RS
//   3. _syncAcademicStructure : users + enseignants avant cours
//   4. Résumé final : log détaillé par type d'examen
//   5. _localCoursIds : évite les doublons en BDD lors des relances
// ============================================================

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sgcp/core/data/sgcp_database_local.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/acadenic_accounts_service.dart';

const _kDefaultUeImage = 'assets/images/default/Etudiant/defaultUe/Ue.jpeg';
const _kStorageBucket  = 'sgcp-a4c3c.firebasestorage.app';

// ── Types d'examens reconnus ─────────────────────────────────
const _kExamTypes = [
  'controle_continue',
  'session_normale',
  'session_rattrapage',
  'travaux_pratique',
  'travaux_pratique_etudiant',
  'rapport_stage',
];

class LoadingResult {
  final int    totalSteps;
  final int    completedSteps;
  final String currentStep;
  final bool   isCompleted;
  final String? error;

  const LoadingResult({
    required this.totalSteps,
    required this.completedSteps,
    required this.currentStep,
    this.isCompleted = false,
    this.error,
  });

  double get progress => totalSteps == 0 ? 0 : completedSteps / totalSteps;
}

class LoadingService {
  final FirebaseFirestore _firestore;
  final FirebaseStorage   _storage;
  final SgcpDatabase      _db;

  LoadingService({
    FirebaseFirestore? firestore,
    FirebaseStorage?   storage,
    SgcpDatabase?      db,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage   = storage   ?? FirebaseStorage.instance,
        _db        = db        ?? SgcpDatabase.instance;

  // ══════════════════════════════════════════════════════════
  // SYNCHRONISATION PRINCIPALE
  // ══════════════════════════════════════════════════════════
  Stream<LoadingResult> synchronize() async* {
    try {
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 0,
        currentStep: "Lecture du parcours académique...",
      );

      final account = await AcademicAccountsService.getActiveAccount();
      if (account == null) {
        debugPrint("❌ LoadingService : aucun compte académique actif");
        yield const LoadingResult(
          totalSteps: 100, completedSteps: 100,
          currentStep: "Aucun parcours académique configuré.",
          isCompleted: true, error: "no_academic_account",
        );
        return;
      }

      final path = account.academicPath;
      debugPrint("▶ parcours : uni=${path.universiteId} | fac=${path.faculteId}"
                 " | fil=${path.filiereId} | niv=${path.niveauId}");

      // ── Étape 1 : Structure académique + users + enseignants ──
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 5,
        currentStep: "Téléchargement de la structure académique...",
      );
      await _safeRun("structure", () => _syncAcademicStructure(path));

      // ── Étape 2 : UEs ─────────────────────────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 15,
        currentStep: "Synchronisation des UEs...",
      );
      final ueImagePaths = await _safeRunWithResult(
        "UEs", () => _syncUes(path),
        defaultValue: <_UeImageInfo>[],
      );
      debugPrint("▶ UEs insérées : ${ueImagePaths.length}");

      // ── Étape 3 : Images UEs ──────────────────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 27,
        currentStep: "Téléchargement des images des UEs...",
      );
      await _safeRun("images UEs", () => _downloadUeImages(ueImagePaths));

      // ── Étape 4 : COURS ───────────────────────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 38,
        currentStep: "Synchronisation des cours...",
      );
      await _safeRun("cours", () => _syncCours(path));

      // ── Étape 5 : CC (Contrôles Continus) ────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 48,
        currentStep: "Synchronisation des contrôles continus (CC)...",
      );
      await _safeRun("CC", () => _syncExamensParType(path, "controle_continue"));

      // ── Étape 6 : TP + TPE ────────────────────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 57,
        currentStep: "Synchronisation des travaux pratiques (TP/TPE)...",
      );
      await _safeRun("TP",  () => _syncExamensParType(path, "travaux_pratique"));
      await _safeRun("TPE", () => _syncExamensParType(path, "travaux_pratique_etudiant"));

      // ── Étape 7 : SN + SR ─────────────────────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 65,
        currentStep: "Synchronisation des sessions (SN/SR)...",
      );
      await _safeRun("SN", () => _syncExamensParType(path, "session_normale"));
      await _safeRun("SR", () => _syncExamensParType(path, "session_rattrapage"));

      // ── Étape 8 : RS (Rapport de stage) ──────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 72,
        currentStep: "Synchronisation des rapports de stage (RS)...",
      );
      await _safeRun("RS", () => _syncExamensParType(path, "rapport_stage"));

      // ── Étape 9 : Storage ─────────────────────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 80,
        currentStep: "Téléchargement des fichiers...",
      );
      await _safeRun(
        "Storage",
        () => _downloadStorageFolder(
          _buildStorageRoot(path),
          onProgress: (done, total, file) async =>
              debugPrint("[$done/$total] $file"),
        ),
      );

      // ── Étape 10 : Forums ─────────────────────────────────
      yield const LoadingResult(
        totalSteps: 100, completedSteps: 92,
        currentStep: "Synchronisation des forums...",
      );
      await _safeRun("forums", () => _syncForums());

      // ── Rapport final ─────────────────────────────────────
      await _debugFinalReport();

      yield const LoadingResult(
        totalSteps: 100, completedSteps: 100,
        currentStep: "Synchronisation terminée !",
        isCompleted: true,
      );
    } catch (e, st) {
      debugPrint("❌ LoadingService erreur critique : $e\n$st");
      yield LoadingResult(
        totalSteps: 100, completedSteps: 100,
        currentStep: "Synchronisation terminée avec des erreurs.",
        isCompleted: true, error: e.toString(),
      );
    }
  }

  // ══════════════════════════════════════════════════════════
  // HELPERS GÉNÉRAUX
  // ══════════════════════════════════════════════════════════

  Future<void> _safeRun(String label, Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e, st) {
      debugPrint("⚠️ [$label] : $e\n$st");
    }
  }

  Future<T> _safeRunWithResult<T>(
    String label,
    Future<T> Function() fn, {
    required T defaultValue,
  }) async {
    try {
      return await fn();
    } catch (e, st) {
      debugPrint("⚠️ [$label] : $e\n$st");
      return defaultValue;
    }
  }

  // ── Récupère les code_ue présents en BDD locale ──────────
  Future<Set<String>> _getLocalUeCodes() async {
    final rows = await _db.rawQuery('SELECT code_ue FROM ues');
    return rows.map((r) => r['code_ue'] as String).toSet();
  }

  // ── Récupère les ids enseignants présents en BDD locale ──
  Future<Set<String>> _getLocalEnseignantIds() async {
    final rows = await _db.rawQuery('SELECT id FROM enseignants');
    return rows.map((r) => r['id'] as String).toSet();
  }

  // ── Récupère les ids cours déjà en BDD locale ────────────
  Future<Set<String>> _getLocalCoursIds() async {
    final rows = await _db.rawQuery('SELECT id FROM cours');
    return rows.map((r) => r['id'] as String).toSet();
  }

  // ── Récupère les ids examens déjà en BDD locale ──────────
  Future<Set<String>> _getLocalExamenIds() async {
    final rows = await _db.rawQuery('SELECT id FROM examens');
    return rows.map((r) => r['id'] as String).toSet();
  }

  Future<void> _debugFinalReport() async {
    try {
      // Cours
      final coursRows = await _db.rawQuery('SELECT COUNT(*) as nb FROM cours');
      debugPrint("▶ FINAL — cours en BDD : ${coursRows.first['nb']}");

      // Examens par type
      final exRows = await _db.rawQuery(
        'SELECT type_examen, COUNT(*) as nb FROM examens GROUP BY type_examen',
      );
      for (final r in exRows) {
        debugPrint("▶ FINAL — examens type='${r['type_examen']}' : ${r['nb']}");
      }

      // UEs
      final ueRows = await _db.rawQuery(
        'SELECT semestre, COUNT(*) as nb FROM ues GROUP BY semestre',
      );
      for (final r in ueRows) {
        debugPrint("▶ FINAL — UEs semestre='${r['semestre']}' : ${r['nb']}");
      }
    } catch (e) {
      debugPrint("⚠️ Debug rapport final : $e");
    }
  }

  // ══════════════════════════════════════════════════════════
  // CHEMIN STORAGE
  // ══════════════════════════════════════════════════════════

  String _buildStorageRoot(dynamic ap) => ap.repertoire as String;

  String _buildUeStoragePath(dynamic ap, String semCode, String codeUe) {
    final repertoire = ap.repertoire.toString();
    return '$repertoire/$semCode/$codeUe';
  }

  // ══════════════════════════════════════════════════════════
  // SYNC STRUCTURE ACADÉMIQUE
  // ══════════════════════════════════════════════════════════
  Future<void> _syncAcademicStructure(dynamic path) async {

    // Universités
    final uniSnap = await _firestore.collection('universites').get();
    debugPrint("▶ universites Firestore : ${uniSnap.docs.length}");
    for (final doc in uniSnap.docs) {
      await _db.upsertUniversite({'id': doc.id, ...doc.data()});
    }

    // Facultés
    final facSnap = await _firestore
        .collection('facultes')
        .where('id_universite', isEqualTo: path.universiteId)
        .get();
    debugPrint("▶ facultes : ${facSnap.docs.length}");
    for (final doc in facSnap.docs) {
      await _db.upsertFaculte({'id': doc.id, ...doc.data()});
    }

    // Départements
    final deptSnap = await _firestore
        .collection('departements')
        .where('id_faculte', isEqualTo: path.faculteId)
        .get();
    debugPrint("▶ departements : ${deptSnap.docs.length}");
    for (final doc in deptSnap.docs) {
      await _db.upsertDepartement({'id': doc.id, ...doc.data()});
    }

    // Filières
    final deptIds = deptSnap.docs.map((d) => d.id).toList();
    if (deptIds.isNotEmpty) {
      final filSnap = await _firestore
          .collection('filieres')
          .where('id_departement', whereIn: deptIds)
          .get();
      debugPrint("▶ filieres : ${filSnap.docs.length}");
      for (final doc in filSnap.docs) {
        await _db.upsertFiliere({'id': doc.id, ...doc.data()});
      }
    }

    // Cycles
    final cycleSnap = await _firestore
        .collection('cycles')
        .where('id_filiere', isEqualTo: path.filiereId)
        .get();
    debugPrint("▶ cycles : ${cycleSnap.docs.length}");
    for (final doc in cycleSnap.docs) {
      await _db.upsertCycle({'id': doc.id, ...doc.data()});
    }

    // Niveaux
    final cycleIds = cycleSnap.docs.map((d) => d.id).toList();
    if (cycleIds.isNotEmpty) {
      final nivSnap = await _firestore
          .collection('niveaux')
          .where('id_cycle', whereIn: cycleIds)
          .get();
      debugPrint("▶ niveaux : ${nivSnap.docs.length}");
      for (final doc in nivSnap.docs) {
        await _db.upsertNiveau({'id': doc.id, ...doc.data()});
      }
    }

    // Semestres (tous les semestres du niveau courant)
    final semSnap = await _firestore
        .collection('semestres')
        .where('id_niveau', isEqualTo: path.niveauId)
        .get();
    debugPrint("▶ semestres pour niveauId='${path.niveauId}' : ${semSnap.docs.length}");
    for (final doc in semSnap.docs) {
      await _db.upsertSemestre({'id': doc.id, ...doc.data()});
    }

    // Modules
    final modSnap = await _firestore.collection('modules').get();
    debugPrint("▶ modules : ${modSnap.docs.length}");
    for (final doc in modSnap.docs) {
      await _db.upsertModule({'id': doc.id, ...doc.data()});
    }

    // Users (avant enseignants pour respecter la FK)
    await _syncUsers();

    // Enseignants (avant cours pour respecter la FK)
    await _syncEnseignants();
  }

  Future<void> _syncUsers() async {
    try {
      final snap = await _firestore.collection('users').get();
      debugPrint("▶ users Firestore : ${snap.docs.length}");
      for (final doc in snap.docs) {
        final data = doc.data();
        await _db.upsertUser({
          'id':           doc.id,
          'nom':          data['nom']        ?? '',
          'prenom':       data['prenom']     ?? '',
          'email':        data['email']      ?? '',
          'password':     data['password']   ?? '',
          'device_id':    data['device_id']  ?? '',
          'online_photo': data['onlinePhoto'] ?? '',
          'local_photo':  '',
          'role':         data['role']       ?? 'ETUDIANT',
        });
      }
    } catch (e) {
      debugPrint("⚠️ _syncUsers : $e");
    }
  }

  Future<void> _syncEnseignants() async {
    try {
      final snap = await _firestore.collection('enseignants').get();
      debugPrint("▶ enseignants Firestore : ${snap.docs.length}");
      for (final doc in snap.docs) {
        final data = doc.data();
        await _db.upsertEnseignant({
          'id':          doc.id,
          'matricule':   data['matricule']   ?? '',
          'numero_tel':  data['numero_tel']  ?? '',
          'specialiter': data['specialiter'] ?? '',
          'status':      data['status']      ?? 1,
          'id_user':     data['id_user']     ?? '',
        });
      }
    } catch (e) {
      debugPrint("⚠️ _syncEnseignants : $e");
    }
  }

  // ══════════════════════════════════════════════════════════
  // SYNC UEs
  // ══════════════════════════════════════════════════════════
  Future<List<_UeImageInfo>> _syncUes(dynamic path) async {
    final semSnap = await _firestore
        .collection('semestres')
        .where('id_niveau', isEqualTo: path.niveauId)
        .get();
    debugPrint("▶ semestres (syncUes) : ${semSnap.docs.length}");

    if (semSnap.docs.isEmpty) {
      debugPrint("⚠️ Aucun semestre pour niveauId='${path.niveauId}'");
      return [];
    }

    // S'assurer que les semestres sont en BDD
    for (final doc in semSnap.docs) {
      await _db.upsertSemestre({'id': doc.id, ...doc.data()});
    }

    final imageInfos = <_UeImageInfo>[];

    for (final semDoc in semSnap.docs) {
      final semId      = semDoc.id;
      final semCode    = semDoc.data()['code']    as String? ?? 'SEMESTRE_1';
      final semLibelle = _normalizeSemestreLibelle(
          semDoc.data()['libelle'] as String? ?? semCode);

      debugPrint("▶ semestre : $semId code=$semCode libelle='$semLibelle'");

      final ueSnap = await _firestore
          .collection('ues')
          .where('id_semestre', isEqualTo: semId)
          .get();
      debugPrint("▶ UEs pour '$semId' : ${ueSnap.docs.length}");
      if (ueSnap.docs.isEmpty) continue;

      for (final doc in ueSnap.docs) {
        final data   = doc.data();
        final codeUe = data['code_ue'] as String? ?? doc.id;

        final storageImagePath = '${_buildUeStoragePath(path, semCode, codeUe)}/defaultImage.png';
        final onlineImagePath  = '$_kStorageBucket/$storageImagePath';
        final folderStoragePath = _buildUeStoragePath(path, semCode, codeUe);
        final folderPathOnline  = '$_kStorageBucket/$folderStoragePath';

        final semestreValue = _normalizeSemestreLibelle(
            data['semestre'] as String? ?? semLibelle);

        debugPrint("   → INSERT ue: code=$codeUe semestre='$semestreValue'");

        await _db.upsertUe({
          'id':                doc.id,
          'code_ue':           codeUe,
          'nom_ue':            data['nom_ue']      ?? '',
          'semestre':          semestreValue,
          'description':       data['description'] ?? '',
          'online_image_path': onlineImagePath,
          'local_image_path':  _kDefaultUeImage,
          'folder_path_online': folderPathOnline,
          'folder_path':       folderStoragePath,
          'folder_local':      null,
          'id_module':         data['id_module']   ?? '',
          'id_semestre':       semId,
        });

        imageInfos.add(_UeImageInfo(
          codeUe: codeUe,
          storageImagePath: storageImagePath,
          onlineImagePath:  onlineImagePath,
        ));
      }
    }
    return imageInfos;
  }

  String _normalizeSemestreLibelle(String raw) {
    final lower = raw.toLowerCase().trim();
    if (lower.contains('1') || lower.contains('un') || lower.contains('one')) {
      return 'Semestre 1';
    }
    if (lower.contains('2') || lower.contains('deux') || lower.contains('two')) {
      return 'Semestre 2';
    }
    return raw;
  }

  // ══════════════════════════════════════════════════════════
  // DOWNLOAD IMAGES UEs
  // ══════════════════════════════════════════════════════════
  Future<void> _downloadUeImages(List<_UeImageInfo> infos) async {
    for (final info in infos) {
      try {
        final ref       = _storage.ref().child(info.storageImagePath);
        final localPath = await _toAbsoluteLocalPath(info.storageImagePath);
        final file      = File(localPath);

        if (!await file.exists()) {
          await file.parent.create(recursive: true);
          await ref.writeToFile(file);
          debugPrint("✅ Image téléchargée : $localPath");
        } else {
          debugPrint("ℹ️ Image en cache : $localPath");
        }
        await _db.updateUeLocalImagePath(info.onlineImagePath, localPath);
      } catch (e) {
        debugPrint("❌ Image absente (${info.codeUe}) : $e");
        await _db.updateUeLocalImagePath(info.onlineImagePath, _kDefaultUeImage);
      }
    }
  }

  // ══════════════════════════════════════════════════════════
  // SYNC COURS
  // ══════════════════════════════════════════════════════════
  Future<void> _syncCours(dynamic path) async {
    final snap = await _firestore.collection('cours').get();
    debugPrint("▶ cours Firestore total : ${snap.docs.length}");
    if (snap.docs.isEmpty) return;

    final localUeCodes       = await _getLocalUeCodes();
    final localEnseignantIds = await _getLocalEnseignantIds();
    final localCoursIds      = await _getLocalCoursIds();

    debugPrint("▶ UEs locales : ${localUeCodes.length}"
               " | Enseignants : ${localEnseignantIds.length}"
               " | Cours déjà en BDD : ${localCoursIds.length}");

    int inserted = 0, skipped = 0, updated = 0;

    for (final doc in snap.docs) {
      final data       = doc.data();
      final codeUe     = data['code_ue']       as String? ?? '';
      final idEns      = data['id_enseignant']  as String? ?? '';
      final folderPath = data['folderPath']     as String? ?? '';

      // Vérification FK
      if (!localUeCodes.contains(codeUe)) {
        debugPrint("⏭ cours '${doc.id}' ignoré : code_ue='$codeUe' absent en BDD");
        skipped++; continue;
      }
      if (!localEnseignantIds.contains(idEns)) {
        debugPrint("⏭ cours '${doc.id}' ignoré : id_enseignant='$idEns' absent en BDD");
        skipped++; continue;
      }

      final alreadyExists = localCoursIds.contains(doc.id);

      try {
        await _db.upsertCours({
          'id':                doc.id,
          'description':       data['description']    ?? '',
          'online_image_path': data['onlineImagePath'] ?? '',
          'local_image_path':  '',
          'annee':             data['annee']           ?? '',
          'status':            data['status']          ?? 'non certifier',
          'etat':              data['etat']            ?? 'en cour',
          'code_ue':           codeUe,
          'id_enseignant':     idEns,
          'folder_path':       folderPath,
          'folder_path_online': data['folderPathOnline'] ?? '',
          'folder_local': folderPath.isNotEmpty
              ? await _toAbsoluteLocalPath(folderPath)
              : null,
          'date': (data['date'] as Timestamp?)?.toDate().toIso8601String(),
        });

        alreadyExists ? updated++ : inserted++;

        // Chapitres + fichiers (uniquement si nouveau ou mise à jour forcée)
        final chapSnap = await _firestore
            .collection('cours').doc(doc.id).collection('chapitres').get();

        for (final chap in chapSnap.docs) {
          final cd = chap.data();
          await _db.upsertChapitre({
            'id':       chap.id,
            'titre':    cd['titre'] ?? '',
            'ordre':    cd['ordre'] ?? 0,
            'id_cours': doc.id,
          });

          final fichSnap = await _firestore
              .collection('cours').doc(doc.id)
              .collection('chapitres').doc(chap.id)
              .collection('fichiers').get();

          for (final fich in fichSnap.docs) {
            final fd = fich.data();
            await _db.upsertFichierEnseignement({
              'id':           fich.id,
              'titre':        fd['titre']        ?? '',
              'session':      fd['session']       ?? '',
              'path':         fd['path']          ?? '',
              'path_online':  fd['pathOnline']    ?? '',
              'description':  fd['description']   ?? '',
              'status':       fd['status']        ?? 1,
              'id_chapitre':  chap.id,
              'id_enseignant': fd['id_enseignant'] ?? idEns,
            });
          }
        }
      } catch (e) {
        debugPrint("⚠️ cours '${doc.id}' erreur : $e");
        skipped++;
      }
    }
    debugPrint("▶ COURS — $inserted insérés, $updated mis à jour, $skipped ignorés");
  }

  // ══════════════════════════════════════════════════════════
  // SYNC EXAMENS PAR TYPE
  // Appelé séparément pour CC, SN, SR, TP, TPE, RS
  // ══════════════════════════════════════════════════════════
  Future<void> _syncExamensParType(dynamic path, String typeExamen) async {
    // Vérification du type
    if (!_kExamTypes.contains(typeExamen)) {
      debugPrint("⚠️ type_examen '$typeExamen' non reconnu, sync ignorée.");
      return;
    }

    final snap = await _firestore
        .collection('examens')
        .where('type_examen', isEqualTo: typeExamen)
        .get();

    debugPrint("▶ examens type='$typeExamen' Firestore : ${snap.docs.length}");
    if (snap.docs.isEmpty) return;

    final localUeCodes       = await _getLocalUeCodes();
    final localEnseignantIds = await _getLocalEnseignantIds();
    final localExamenIds     = await _getLocalExamenIds();

    int inserted = 0, skipped = 0;

    for (final doc in snap.docs) {
      final data       = doc.data();
      final codeUe     = data['code_ue']       as String? ?? '';
      final idEns      = data['id_enseignant']  as String? ?? '';
      final folderPath = data['folderPath']     as String? ?? '';

      if (!localUeCodes.contains(codeUe)) {
        debugPrint("⏭ examen '$typeExamen' '${doc.id}' ignoré : code_ue='$codeUe' absent");
        skipped++; continue;
      }
      if (!localEnseignantIds.contains(idEns)) {
        debugPrint("⏭ examen '$typeExamen' '${doc.id}' ignoré : id_enseignant='$idEns' absent");
        skipped++; continue;
      }

      try {
        await _db.upsertExamen({
          'id':                doc.id,
          'titre':             data['titre']           ?? '',
          'folder_path':       folderPath,
          'folder_path_online': data['folderPathOnline'] ?? '',
          'folder_local': folderPath.isNotEmpty
              ? await _toAbsoluteLocalPath(folderPath)
              : null,
          'type_examen':   typeExamen,
          'code_ue':       codeUe,
          'id_enseignant': idEns,
          'annee':         data['annee']         ?? '',
          'description':   data['description']   ?? '',
        });

        if (!localExamenIds.contains(doc.id)) inserted++;

        // Fichiers de l'examen
        final fichSnap = await _firestore
            .collection('examens').doc(doc.id)
            .collection('fichiers_examens').get();

        for (final fich in fichSnap.docs) {
          final fd = fich.data();
          await _db.upsertFichierExamen({
            'id':           fich.id,
            'titre':        fd['titre']        ?? '',
            'status':       fd['status']       ?? 1,
            'type_fichier': fd['type_fichier'] ?? 'documents',
            'annee':        fd['annee']        ?? '',
            'path':         fd['path']         ?? '',
            'path_online':  fd['pathOnline']   ?? '',
            'id_examen':    doc.id,
          });
        }
      } catch (e) {
        debugPrint("⚠️ examen '$typeExamen' '${doc.id}' erreur : $e");
        skipped++;
      }
    }
    debugPrint("▶ EXAMENS[$typeExamen] — $inserted insérés, $skipped ignorés");
  }

  // ── Méthode publique : sync tous les types d'examens ─────
  Future<void> _syncExamens(dynamic path) async {
    for (final type in _kExamTypes) {
      await _safeRun("examens[$type]", () => _syncExamensParType(path, type));
    }
  }

  // ══════════════════════════════════════════════════════════
  // SYNC FORUMS
  // ══════════════════════════════════════════════════════════
  Future<void> _syncForums() async {
    final snap = await _firestore.collection('forums').get();
    if (snap.docs.isEmpty) return;
    for (final doc in snap.docs) {
      final data = doc.data();
      try {
        await _db.insert('forums', {
          'id':          doc.id,
          'titre':       data['titre']       ?? '',
          'description': data['description'] ?? '',
          'id_cours':    data['id_cours']    ?? '',
          'id_user':     data['id_user']     ?? '',
          'created_at': (data['created_at'] as Timestamp?)
              ?.toDate().toIso8601String() ?? '',
          'status':      data['status']      ?? 'ouvert',
        });
      } catch (_) {}

      final msgSnap = await _firestore
          .collection('forums').doc(doc.id).collection('messages').get();
      for (final msg in msgSnap.docs) {
        final md = msg.data();
        try {
          await _db.insert('messages', {
            'id':        msg.id,
            'contenu':   md['contenu']   ?? '',
            'id_user':   md['id_user']   ?? '',
            'id_forum':  doc.id,
            'id_parent': md['id_parent'],
            'created_at': (md['created_at'] as Timestamp?)
                ?.toDate().toIso8601String() ?? '',
            'likes':     md['likes']     ?? 0,
          });
        } catch (_) {}
      }
    }
  }

  // ══════════════════════════════════════════════════════════
  // TÉLÉCHARGEMENT STORAGE
  // ══════════════════════════════════════════════════════════
  Future<void> _downloadStorageFolder(
    String folder, {
    required Future<void> Function(int, int, String) onProgress,
  }) async {
    final ref = _storage.ref().child(folder);
    List<Reference> allFiles;
    try {
      allFiles = await _listAllFiles(ref);
    } catch (e) {
      debugPrint("ℹ️ Impossible de lister $folder : $e");
      return;
    }
    if (allFiles.isEmpty) return;
    int done = 0;
    for (final fileRef in allFiles) {
      try {
        await _downloadFile(fileRef);
        done++;
        await onProgress(done, allFiles.length, fileRef.fullPath);
      } catch (e) {
        debugPrint("⚠️ ${fileRef.fullPath}: $e");
      }
    }
  }

  Future<List<Reference>> _listAllFiles(Reference ref) async {
    final result = await ref.listAll();
    final files  = List<Reference>.from(result.items);
    for (final prefix in result.prefixes) {
      files.addAll(await _listAllFiles(prefix));
    }
    return files;
  }

  Future<String> _downloadFile(Reference ref) async {
    final localPath = await _toAbsoluteLocalPath(ref.fullPath);
    final file = File(localPath);
    if (await file.exists()) return localPath;
    await file.parent.create(recursive: true);
    await ref.writeToFile(file);
    return localPath;
  }

  Future<String> _toAbsoluteLocalPath(String storagePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    return p.join(appDir.path, 'sgcp_storage',
        storagePath.replaceAll('\\', '/'));
  }
}

// ── Data class image UE ──────────────────────────────────────
class _UeImageInfo {
  final String codeUe;
  final String storageImagePath;
  final String onlineImagePath;
  const _UeImageInfo({
    required this.codeUe,
    required this.storageImagePath,
    required this.onlineImagePath,
  });
}









































// // ============================================================
// // loading_service.dart — SGCP v6
// // Corrections :
// //   1. _syncCours : filtre uniquement les cours dont le code_ue
// //      existe en BDD locale (évite FK violation sur ues)
// //   2. _syncExamens : même filtre
// //   3. _syncAcademicStructure : insère users + enseignants
// //      AVANT les cours (résout FK sur id_enseignant)
// //   4. Ordre garanti : users → enseignants → ues → cours → examens
// //   5. _syncCours / _syncExamens : skip silencieux si UE ou
// //      enseignant absent (log détaillé sans crash)
// // ============================================================

// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:flutter/foundation.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart' as p;
// import 'package:sgcp/core/data/sgcp_database_local.dart';
// import 'package:sgcp/feature/user/user/Infrastructure/data/acadenic_accounts_service.dart';

// const _kDefaultUeImage = 'assets/images/default/Etudiant/defaultUe/Ue.jpeg';
// const _kStorageBucket  = 'sgcp-a4c3c.firebasestorage.app';

// class LoadingResult {
//   final int    totalSteps;
//   final int    completedSteps;
//   final String currentStep;
//   final bool   isCompleted;
//   final String? error;

//   const LoadingResult({
//     required this.totalSteps,
//     required this.completedSteps,
//     required this.currentStep,
//     this.isCompleted = false,
//     this.error,
//   });

//   double get progress => totalSteps == 0 ? 0 : completedSteps / totalSteps;
// }

// class LoadingService {
//   final FirebaseFirestore _firestore;
//   final FirebaseStorage   _storage;
//   final SgcpDatabase      _db;

//   LoadingService({
//     FirebaseFirestore? firestore,
//     FirebaseStorage?   storage,
//     SgcpDatabase?      db,
//   })  : _firestore = firestore ?? FirebaseFirestore.instance,
//         _storage   = storage   ?? FirebaseStorage.instance,
//         _db        = db        ?? SgcpDatabase.instance;

//   Stream<LoadingResult> synchronize() async* {
//     try {
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 0,
//         currentStep: "Lecture du parcours académique...",
//       );

//       final account = await AcademicAccountsService.getActiveAccount();
//       if (account == null) {
//         debugPrint("❌ LoadingService : aucun compte académique actif");
//         yield const LoadingResult(
//           totalSteps: 100, completedSteps: 100,
//           currentStep: "Aucun parcours académique configuré.",
//           isCompleted: true, error: "no_academic_account",
//         );
//         return;
//       }

//       final path = account.academicPath;
//       debugPrint(
//         "▶ parcours : uni=${path.universiteId}"
//         " | fac=${path.faculteId}"
//         " | fil=${path.filiereId}"
//         " | niv=${path.niveauId}",
//       );

//       // ── 1. Structure académique (universités → semestres)
//       //       + users + enseignants  ←── NOUVEAU : avant cours
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 5,
//         currentStep: "Téléchargement de la structure académique...",
//       );
//       await _safeRun("structure",
//           () => _syncAcademicStructure(path));

//       // ── 2. UEs
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 20,
//         currentStep: "Synchronisation des UEs...",
//       );
//       final ueImagePaths = await _safeRunWithResult(
//         "UEs", () => _syncUes(path),
//         defaultValue: <_UeImageInfo>[],
//       );
//       debugPrint("▶ UEs insérées : ${ueImagePaths.length}");

//       // ── 3. Images UEs
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 32,
//         currentStep: "Téléchargement des images des UEs...",
//       );
//       await _safeRun("images UEs",
//           () => _downloadUeImages(ueImagePaths));

//       // ── 4. Cours  (filtrés sur UEs + enseignants locaux)
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 42,
//         currentStep: "Synchronisation des cours...",
//       );
//       await _safeRun("cours", () => _syncCours(path));

//       // ── 5. Examens (filtrés sur UEs + enseignants locaux)
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 56,
//         currentStep: "Synchronisation des examens...",
//       );
//       await _safeRun("examens", () => _syncExamens(path));

//       // ── 6. Storage
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 66,
//         currentStep: "Téléchargement des fichiers...",
//       );
//       await _safeRun(
//         "Storage",
//         () => _downloadStorageFolder(
//           _buildStorageRoot(path),
//           onProgress: (done, total, file) async =>
//               debugPrint("[$done/$total] $file"),
//         ),
//       );

//       // ── 7. Forums
//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 92,
//         currentStep: "Synchronisation des forums...",
//       );
//       await _safeRun("forums", () => _syncForums());

//       // ── Debug final
//       await _debugCountUes();
//       await _debugCountCours();

//       yield const LoadingResult(
//         totalSteps: 100, completedSteps: 100,
//         currentStep: "Synchronisation terminée !",
//         isCompleted: true,
//       );
//     } catch (e, st) {
//       debugPrint("❌ LoadingService erreur critique : $e\n$st");
//       yield LoadingResult(
//         totalSteps: 100, completedSteps: 100,
//         currentStep: "Synchronisation terminée avec des erreurs.",
//         isCompleted: true, error: e.toString(),
//       );
//     }
//   }

//   // ══════════════════════════════════════════════════════════
//   // HELPERS
//   // ══════════════════════════════════════════════════════════

//   Future<void> _safeRun(String label, Future<void> Function() fn) async {
//     try {
//       await fn();
//     } catch (e, st) {
//       debugPrint("⚠️ [$label] : $e\n$st");
//     }
//   }

//   Future<T> _safeRunWithResult<T>(
//     String label, Future<T> Function() fn,
//     {required T defaultValue}) async {
//     try {
//       return await fn();
//     } catch (e, st) {
//       debugPrint("⚠️ [$label] : $e\n$st");
//       return defaultValue;
//     }
//   }

//   Future<void> _debugCountUes() async {
//     try {
//       final rows = await _db.rawQuery(
//         'SELECT semestre, COUNT(*) as nb FROM ues GROUP BY semestre',
//       );
//       if (rows.isEmpty) {
//         debugPrint("⚠️ BDD locale : TABLE ues VIDE !");
//       } else {
//         for (final r in rows) {
//           debugPrint(
//             "▶ UEs en BDD : semestre='${r['semestre']}' → ${r['nb']}",
//           );
//         }
//       }
//     } catch (e) {
//       debugPrint("⚠️ Debug UEs : $e");
//     }
//   }

//   Future<void> _debugCountCours() async {
//     try {
//       final rows = await _db.rawQuery(
//         'SELECT COUNT(*) as nb FROM cours',
//       );
//       debugPrint("▶ Cours en BDD : ${rows.first['nb']}");
//       final exRows = await _db.rawQuery(
//         'SELECT COUNT(*) as nb FROM examens',
//       );
//       debugPrint("▶ Examens en BDD : ${exRows.first['nb']}");
//     } catch (e) {
//       debugPrint("⚠️ Debug cours : $e");
//     }
//   }

//   // ── Récupère les code_ue présents en BDD locale ──────────
//   Future<Set<String>> _getLocalUeCodes() async {
//     final rows = await _db.rawQuery('SELECT code_ue FROM ues');
//     return rows.map((r) => r['code_ue'] as String).toSet();
//   }

//   // ── Récupère les id d'enseignants présents en BDD locale ─
//   Future<Set<String>> _getLocalEnseignantIds() async {
//     final rows = await _db.rawQuery('SELECT id FROM enseignants');
//     return rows.map((r) => r['id'] as String).toSet();
//   }

//   // ══════════════════════════════════════════════════════════
//   // CHEMIN STORAGE
//   // ══════════════════════════════════════════════════════════

//   String _buildStorageRoot(dynamic ap) => ap.repertoire as String;

//   String _buildUeStoragePath(dynamic ap, String semCode, String codeUe) {
//     final repertoire = ap.repertoire.toString();
//     return '$repertoire/$semCode/$codeUe';
//   }

//   // ══════════════════════════════════════════════════════════
//   // SYNC STRUCTURE ACADÉMIQUE
//   // Ajout : users + enseignants insérés ICI pour satisfaire
//   // les FK de la table cours + examens
//   // ══════════════════════════════════════════════════════════
//   Future<void> _syncAcademicStructure(dynamic path) async {

//     // ── Universités ──────────────────────────────────────
//     final uniSnap = await _firestore.collection('universites').get();
//     debugPrint("▶ universites Firestore : ${uniSnap.docs.length}");
//     for (final doc in uniSnap.docs) {
//       await _db.upsertUniversite({'id': doc.id, ...doc.data()});
//     }

//     // ── Facultés ─────────────────────────────────────────
//     final facSnap = await _firestore
//         .collection('facultes')
//         .where('id_universite', isEqualTo: path.universiteId)
//         .get();
//     debugPrint("▶ facultes : ${facSnap.docs.length}");
//     for (final doc in facSnap.docs) {
//       await _db.upsertFaculte({'id': doc.id, ...doc.data()});
//     }

//     // ── Départements ──────────────────────────────────────
//     final deptSnap = await _firestore
//         .collection('departements')
//         .where('id_faculte', isEqualTo: path.faculteId)
//         .get();
//     debugPrint("▶ departements : ${deptSnap.docs.length}");
//     for (final doc in deptSnap.docs) {
//       await _db.upsertDepartement({'id': doc.id, ...doc.data()});
//     }

//     // ── Filières ──────────────────────────────────────────
//     final deptIds = deptSnap.docs.map((d) => d.id).toList();
//     if (deptIds.isNotEmpty) {
//       final filSnap = await _firestore
//           .collection('filieres')
//           .where('id_departement', whereIn: deptIds)
//           .get();
//       debugPrint("▶ filieres : ${filSnap.docs.length}");
//       for (final doc in filSnap.docs) {
//         await _db.upsertFiliere({'id': doc.id, ...doc.data()});
//       }
//     }

//     // ── Cycles ────────────────────────────────────────────
//     final cycleSnap = await _firestore
//         .collection('cycles')
//         .where('id_filiere', isEqualTo: path.filiereId)
//         .get();
//     debugPrint("▶ cycles : ${cycleSnap.docs.length}");
//     for (final doc in cycleSnap.docs) {
//       await _db.upsertCycle({'id': doc.id, ...doc.data()});
//     }

//     // ── Niveaux ───────────────────────────────────────────
//     final cycleIds = cycleSnap.docs.map((d) => d.id).toList();
//     if (cycleIds.isNotEmpty) {
//       final nivSnap = await _firestore
//           .collection('niveaux')
//           .where('id_cycle', whereIn: cycleIds)
//           .get();
//       debugPrint("▶ niveaux : ${nivSnap.docs.length}");
//       for (final doc in nivSnap.docs) {
//         await _db.upsertNiveau({'id': doc.id, ...doc.data()});
//       }
//     }

//     // ── Semestres ─────────────────────────────────────────
//     final semSnap = await _firestore
//         .collection('semestres')
//         .where('id_niveau', isEqualTo: path.niveauId)
//         .get();
//     debugPrint(
//       "▶ semestres pour niveauId='${path.niveauId}' : ${semSnap.docs.length}",
//     );
//     for (final doc in semSnap.docs) {
//       await _db.upsertSemestre({'id': doc.id, ...doc.data()});
//     }

//     // ── Modules ───────────────────────────────────────────
//     final modSnap = await _firestore.collection('modules').get();
//     debugPrint("▶ modules : ${modSnap.docs.length}");
//     for (final doc in modSnap.docs) {
//       await _db.upsertModule({'id': doc.id, ...doc.data()});
//     }

//     // ── Users ─────────────────────────────────────────────
//     // Inséré ICI pour que les enseignants puissent respecter leur FK
//     await _syncUsers();

//     // ── Enseignants ───────────────────────────────────────
//     // Inséré ICI pour que cours + examens respectent leur FK id_enseignant
//     await _syncEnseignants();
//   }

//   // ── Sync tous les users ───────────────────────────────────
//   Future<void> _syncUsers() async {
//     try {
//       final snap = await _firestore.collection('users').get();
//       debugPrint("▶ users Firestore : ${snap.docs.length}");
//       for (final doc in snap.docs) {
//         final data = doc.data();
//         await _db.upsertUser({
//           'id':           doc.id,
//           'nom':          data['nom']          ?? '',
//           'prenom':       data['prenom']        ?? '',
//           'email':        data['email']         ?? '',
//           'password':     data['password']      ?? '',
//           'device_id':    data['device_id']     ?? '',
//           'online_photo': data['onlinePhoto']   ?? '',
//           'local_photo':  '',
//           'role':         data['role']          ?? 'ETUDIANT',
//         });
//       }
//     } catch (e) {
//       debugPrint("⚠️ _syncUsers : $e");
//     }
//   }

//   // ── Sync tous les enseignants ─────────────────────────────
//   Future<void> _syncEnseignants() async {
//     try {
//       final snap = await _firestore.collection('enseignants').get();
//       debugPrint("▶ enseignants Firestore : ${snap.docs.length}");
//       for (final doc in snap.docs) {
//         final data = doc.data();
//         await _db.upsertEnseignant({
//           'id':          doc.id,
//           'matricule':   data['matricule']    ?? '',
//           'numero_tel':  data['numero_tel']   ?? '',
//           'specialiter': data['specialiter']  ?? '',
//           'status':      data['status']       ?? 1,
//           'id_user':     data['id_user']      ?? '',
//         });
//       }
//     } catch (e) {
//       debugPrint("⚠️ _syncEnseignants : $e");
//     }
//   }

//   // ══════════════════════════════════════════════════════════
//   // SYNC UEs
//   // ══════════════════════════════════════════════════════════
//   Future<List<_UeImageInfo>> _syncUes(dynamic path) async {
//     final semSnap = await _firestore
//         .collection('semestres')
//         .where('id_niveau', isEqualTo: path.niveauId)
//         .get();
//     debugPrint("▶ semestres (syncUes) : ${semSnap.docs.length}");

//     if (semSnap.docs.isEmpty) {
//       debugPrint(
//         "⚠️ Aucun semestre pour niveauId='${path.niveauId}'",
//       );
//       return [];
//     }

//     // S'assurer que les semestres sont bien en BDD
//     for (final doc in semSnap.docs) {
//       await _db.upsertSemestre({'id': doc.id, ...doc.data()});
//     }

//     final imageInfos = <_UeImageInfo>[];

//     for (final semDoc in semSnap.docs) {
//       final semId      = semDoc.id;
//       final semCode    = semDoc.data()['code']    as String? ?? 'SEMESTRE_1';
//       final semLibelle = _normalizeSemestreLibelle(
//         semDoc.data()['libelle'] as String? ?? semCode,
//       );

//       debugPrint("▶ semestre : $semId code=$semCode libelle='$semLibelle'");

//       final ueSnap = await _firestore
//           .collection('ues')
//           .where('id_semestre', isEqualTo: semId)
//           .get();
//       debugPrint("▶ UEs pour '$semId' : ${ueSnap.docs.length}");
//       if (ueSnap.docs.isEmpty) continue;

//       for (final doc in ueSnap.docs) {
//         final data   = doc.data();
//         final codeUe = data['code_ue'] as String? ?? doc.id;

//         final storageImagePath =
//             '${_buildUeStoragePath(path, semCode, codeUe)}/defaultImage.png';
//         final onlineImagePath   = '$_kStorageBucket/$storageImagePath';
//         final folderStoragePath = _buildUeStoragePath(path, semCode, codeUe);
//         final folderPathOnline  = '$_kStorageBucket/$folderStoragePath';

//         final semestreValue = _normalizeSemestreLibelle(
//           data['semestre'] as String? ?? semLibelle,
//         );

//         debugPrint("   → INSERT ue: code=$codeUe semestre='$semestreValue'");

//         await _db.upsertUe({
//           'id':                doc.id,
//           'code_ue':           codeUe,
//           'nom_ue':            data['nom_ue']      ?? '',
//           'semestre':          semestreValue,
//           'description':       data['description'] ?? '',
//           'online_image_path': onlineImagePath,
//           'local_image_path':  _kDefaultUeImage,
//           'folder_path_online': folderPathOnline,
//           'folder_path':       folderStoragePath,
//           'folder_local':      null,
//           'id_module':         data['id_module']   ?? '',
//           'id_semestre':       semId,
//         });

//         imageInfos.add(_UeImageInfo(
//           codeUe:           codeUe,
//           storageImagePath: storageImagePath,
//           onlineImagePath:  onlineImagePath,
//         ));
//       }
//     }
//     return imageInfos;
//   }

//   String _normalizeSemestreLibelle(String raw) {
//     final lower = raw.toLowerCase().trim();
//     if (lower.contains('1') || lower.contains('un') || lower.contains('one')) {
//       return 'Semestre 1';
//     }
//     if (lower.contains('2') || lower.contains('deux') || lower.contains('two')) {
//       return 'Semestre 2';
//     }
//     return raw;
//   }

//   // ══════════════════════════════════════════════════════════
//   // DOWNLOAD IMAGES UEs
//   // ══════════════════════════════════════════════════════════
//   Future<void> _downloadUeImages(List<_UeImageInfo> infos) async {
//     for (final info in infos) {
//       try {
//         final ref       = _storage.ref().child(info.storageImagePath);
//         final localPath = await _toAbsoluteLocalPath(info.storageImagePath);
//         final file      = File(localPath);

//         if (!await file.exists()) {
//           await file.parent.create(recursive: true);
//           await ref.writeToFile(file);
//           debugPrint("✅ Image téléchargée : $localPath");
//         } else {
//           debugPrint("ℹ️ Image en cache : $localPath");
//         }
//         await _db.updateUeLocalImagePath(info.onlineImagePath, localPath);
//       } catch (e) {
//         debugPrint("❌ Image absente (${info.codeUe}) : $e");
//         await _db.updateUeLocalImagePath(
//           info.onlineImagePath, _kDefaultUeImage,
//         );
//       }
//     }
//   }

//   // ══════════════════════════════════════════════════════════
//   // SYNC COURS — corrigé : filtre sur UEs + enseignants locaux
//   // ══════════════════════════════════════════════════════════
//   Future<void> _syncCours(dynamic path) async {
//     final snap = await _firestore.collection('cours').get();
//     debugPrint("▶ cours Firestore total : ${snap.docs.length}");
//     if (snap.docs.isEmpty) return;

//     // Charger les codes UE et ids enseignants présents en BDD locale
//     final localUeCodes       = await _getLocalUeCodes();
//     final localEnseignantIds = await _getLocalEnseignantIds();
//     debugPrint(
//       "▶ UEs locales : ${localUeCodes.length}"
//       " | Enseignants locaux : ${localEnseignantIds.length}",
//     );

//     int inserted = 0;
//     int skipped  = 0;

//     for (final doc in snap.docs) {
//       final data       = doc.data();
//       final codeUe     = data['code_ue']       as String? ?? '';
//       final idEns      = data['id_enseignant']  as String? ?? '';
//       final folderPath = data['folderPath']     as String? ?? '';

//       // ── Vérification des FK avant insertion ────────────
//       if (!localUeCodes.contains(codeUe)) {
//         debugPrint(
//           "⏭ cours '${doc.id}' ignoré : code_ue='$codeUe' absent en BDD locale",
//         );
//         skipped++;
//         continue;
//       }
//       if (!localEnseignantIds.contains(idEns)) {
//         debugPrint(
//           "⏭ cours '${doc.id}' ignoré : id_enseignant='$idEns' absent en BDD locale",
//         );
//         skipped++;
//         continue;
//       }

//       try {
//         await _db.upsertCours({
//           'id':                doc.id,
//           'description':       data['description']   ?? '',
//           'online_image_path': data['onlineImagePath'] ?? '',
//           'local_image_path':  '',
//           'annee':             data['annee']          ?? '',
//           'status':            data['status']         ?? 'non certifier',
//           'etat':              data['etat']           ?? 'en cour',
//           'code_ue':           codeUe,
//           'id_enseignant':     idEns,
//           'folder_path':       folderPath,
//           'folder_path_online': data['folderPathOnline'] ?? '',
//           'folder_local': folderPath.isNotEmpty
//               ? await _toAbsoluteLocalPath(folderPath)
//               : null,
//           'date': (data['date'] as Timestamp?)
//               ?.toDate()
//               .toIso8601String(),
//         });
//         inserted++;

//         // ── Chapitres ─────────────────────────────────────
//         final chapSnap = await _firestore
//             .collection('cours')
//             .doc(doc.id)
//             .collection('chapitres')
//             .get();

//         for (final chap in chapSnap.docs) {
//           final cd = chap.data();
//           await _db.upsertChapitre({
//             'id':       chap.id,
//             'titre':    cd['titre']  ?? '',
//             'ordre':    cd['ordre']  ?? 0,
//             'id_cours': doc.id,
//           });

//           // ── Fichiers ───────────────────────────────────
//           final fichSnap = await _firestore
//               .collection('cours')
//               .doc(doc.id)
//               .collection('chapitres')
//               .doc(chap.id)
//               .collection('fichiers')
//               .get();

//           for (final fich in fichSnap.docs) {
//             final fd = fich.data();
//             await _db.upsertFichierEnseignement({
//               'id':           fich.id,
//               'titre':        fd['titre']        ?? '',
//               'session':      fd['session']       ?? '',
//               'path':         fd['path']          ?? '',
//               'path_online':  fd['pathOnline']    ?? '',
//               'description':  fd['description']   ?? '',
//               'status':       fd['status']        ?? 1,
//               'id_chapitre':  chap.id,
//               'id_enseignant': fd['id_enseignant'] ?? idEns,
//             });
//           }
//         }
//       } catch (e) {
//         debugPrint("⚠️ cours '${doc.id}' erreur : $e");
//         skipped++;
//       }
//     }
//     debugPrint(
//       "▶ cours : $inserted insérés, $skipped ignorés",
//     );
//   }

//   // ══════════════════════════════════════════════════════════
//   // SYNC EXAMENS — corrigé : filtre sur UEs + enseignants locaux
//   // ══════════════════════════════════════════════════════════
//   Future<void> _syncExamens(dynamic path) async {
//     final snap = await _firestore.collection('examens').get();
//     debugPrint("▶ examens Firestore total : ${snap.docs.length}");
//     if (snap.docs.isEmpty) return;

//     final localUeCodes       = await _getLocalUeCodes();
//     final localEnseignantIds = await _getLocalEnseignantIds();

//     int inserted = 0;
//     int skipped  = 0;

//     for (final doc in snap.docs) {
//       final data       = doc.data();
//       final codeUe     = data['code_ue']       as String? ?? '';
//       final idEns      = data['id_enseignant']  as String? ?? '';
//       final folderPath = data['folderPath']     as String? ?? '';

//       if (!localUeCodes.contains(codeUe)) {
//         debugPrint(
//           "⏭ examen '${doc.id}' ignoré : code_ue='$codeUe' absent",
//         );
//         skipped++;
//         continue;
//       }
//       if (!localEnseignantIds.contains(idEns)) {
//         debugPrint(
//           "⏭ examen '${doc.id}' ignoré : id_enseignant='$idEns' absent",
//         );
//         skipped++;
//         continue;
//       }

//       try {
//         await _db.upsertExamen({
//           'id':                doc.id,
//           'titre':             data['titre']         ?? '',
//           'folder_path':       folderPath,
//           'folder_path_online': data['folderPathOnline'] ?? '',
//           'folder_local': folderPath.isNotEmpty
//               ? await _toAbsoluteLocalPath(folderPath)
//               : null,
//           'type_examen':   data['type_examen']  ?? '',
//           'code_ue':       codeUe,
//           'id_enseignant': idEns,
//           'annee':         data['annee']         ?? '',
//           'description':   data['description']   ?? '',
//         });
//         inserted++;

//         final fichSnap = await _firestore
//             .collection('examens')
//             .doc(doc.id)
//             .collection('fichiers_examens')
//             .get();
//         for (final fich in fichSnap.docs) {
//           final fd = fich.data();
//           await _db.upsertFichierExamen({
//             'id':           fich.id,
//             'titre':        fd['titre']       ?? '',
//             'status':       fd['status']      ?? 1,
//             'type_fichier': fd['type_fichier'] ?? '',
//             'annee':        fd['annee']        ?? '',
//             'path':         fd['path']         ?? '',
//             'path_online':  fd['pathOnline']   ?? '',
//             'id_examen':    doc.id,
//           });
//         }
//       } catch (e) {
//         debugPrint("⚠️ examen '${doc.id}' erreur : $e");
//         skipped++;
//       }
//     }
//     debugPrint("▶ examens : $inserted insérés, $skipped ignorés");
//   }

//   // ══════════════════════════════════════════════════════════
//   // SYNC FORUMS
//   // ══════════════════════════════════════════════════════════
//   Future<void> _syncForums() async {
//     final snap = await _firestore.collection('forums').get();
//     if (snap.docs.isEmpty) return;
//     for (final doc in snap.docs) {
//       final data = doc.data();
//       try {
//         await _db.insert('forums', {
//           'id':          doc.id,
//           'titre':       data['titre']       ?? '',
//           'description': data['description'] ?? '',
//           'id_cours':    data['id_cours']    ?? '',
//           'id_user':     data['id_user']     ?? '',
//           'created_at': (data['created_at'] as Timestamp?)
//               ?.toDate().toIso8601String() ?? '',
//           'status':      data['status']      ?? 'ouvert',
//         });
//       } catch (_) {}

//       final msgSnap = await _firestore
//           .collection('forums')
//           .doc(doc.id)
//           .collection('messages')
//           .get();
//       for (final msg in msgSnap.docs) {
//         final md = msg.data();
//         try {
//           await _db.insert('messages', {
//             'id':        msg.id,
//             'contenu':   md['contenu']   ?? '',
//             'id_user':   md['id_user']   ?? '',
//             'id_forum':  doc.id,
//             'id_parent': md['id_parent'],
//             'created_at': (md['created_at'] as Timestamp?)
//                 ?.toDate().toIso8601String() ?? '',
//             'likes':     md['likes']     ?? 0,
//           });
//         } catch (_) {}
//       }
//     }
//   }

//   // ══════════════════════════════════════════════════════════
//   // TÉLÉCHARGEMENT STORAGE
//   // ══════════════════════════════════════════════════════════
//   Future<void> _downloadStorageFolder(
//     String folder, {
//     required Future<void> Function(int, int, String) onProgress,
//   }) async {
//     final ref = _storage.ref().child(folder);
//     List<Reference> allFiles;
//     try {
//       allFiles = await _listAllFiles(ref);
//     } catch (e) {
//       debugPrint("ℹ️ Impossible de lister $folder : $e");
//       return;
//     }
//     if (allFiles.isEmpty) return;
//     int done = 0;
//     for (final fileRef in allFiles) {
//       try {
//         await _downloadFile(fileRef);
//         done++;
//         await onProgress(done, allFiles.length, fileRef.fullPath);
//       } catch (e) {
//         debugPrint("⚠️ ${fileRef.fullPath}: $e");
//       }
//     }
//   }

//   Future<List<Reference>> _listAllFiles(Reference ref) async {
//     final result = await ref.listAll();
//     final files  = List<Reference>.from(result.items);
//     for (final prefix in result.prefixes) {
//       files.addAll(await _listAllFiles(prefix));
//     }
//     return files;
//   }

//   Future<String> _downloadFile(Reference ref) async {
//     final localPath = await _toAbsoluteLocalPath(ref.fullPath);
//     final file = File(localPath);
//     if (await file.exists()) return localPath;
//     await file.parent.create(recursive: true);
//     await ref.writeToFile(file);
//     return localPath;
//   }

//   Future<String> _toAbsoluteLocalPath(String storagePath) async {
//     final appDir = await getApplicationDocumentsDirectory();
//     return p.join(
//       appDir.path,
//       'sgcp_storage',
//       storagePath.replaceAll('\\', '/'),
//     );
//   }
// }

// class _UeImageInfo {
//   final String codeUe;
//   final String storageImagePath;
//   final String onlineImagePath;
//   const _UeImageInfo({
//     required this.codeUe,
//     required this.storageImagePath,
//     required this.onlineImagePath,
//   });
// }
