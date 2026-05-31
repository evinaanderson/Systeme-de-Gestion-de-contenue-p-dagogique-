// ============================================================
// ue_get_impl.dart — SGCP v3
// Implémentation réelle depuis SQLite (SgcpDatabase)
// + implémentation de la mise à niveau (UeRefreshRepositories)
// ============================================================

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sgcp/core/data/sgcp_database_local.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/repositories/ue_repositories.dart';

// ============================================================
// LECTURE
// ============================================================
class UeGetImpl implements UeReadRepositories {

  final SgcpDatabase _db;

  UeGetImpl({SgcpDatabase? db}) : _db = db ?? SgcpDatabase.instance;

  // ── Requête générique ──────────────────────────────────────
  Future<List<UeEntite>> _query(String semestre) async {
    // JOIN ues ⟶ modules pour récupérer libelle et crédit
    final rows = await _db.rawQuery('''
      SELECT
        u.id,
        u.code_ue,
        u.nom_ue,
        u.description,
        u.semestre,
        u.folder_path,
        u.folder_path_online,
        u.local_image_path,
        u.online_image_path,
        u.id_module,
        u.last_updated_at,
        m.libelle  AS module_libelle,
        m.nombre_credit AS module_credit
      FROM ues u
      LEFT JOIN modules m ON m.id = u.id_module
      WHERE u.semestre = ?
      ORDER BY u.code_ue ASC
    ''', [semestre]);

    return rows.map(UeEntite.fromMap).toList();
  }

  @override
  Future<List<UeEntite>> readAllSemestre1() => _query('Semestre 1');

  @override
  Future<List<UeEntite>> readAllSemestre2() => _query('Semestre 2');

  @override
  Future<UeEntite> readForCodeUe(String codeUe) async {
    final rows = await _db.rawQuery('''
      SELECT
        u.*,
        m.libelle       AS module_libelle,
        m.nombre_credit AS module_credit
      FROM ues u
      LEFT JOIN modules m ON m.id = u.id_module
      WHERE u.code_ue = ?
      LIMIT 1
    ''', [codeUe]);

    if (rows.isEmpty) {
      throw Exception('UE introuvable : $codeUe');
    }
    return UeEntite.fromMap(rows.first);
  }

  @override
  Future<List<UeEntite>> readForArgument(
    String nameForArgument,
    String value,
  ) async {
    // Whitelist des colonnes autorisées pour éviter les injections
    const allowed = {
      'code_ue', 'nom_ue', 'semestre', 'id_module', 'id_semestre',
    };
    if (!allowed.contains(nameForArgument)) {
      throw ArgumentError('Colonne non autorisée : $nameForArgument');
    }

    final rows = await _db.rawQuery('''
      SELECT
        u.*,
        m.libelle       AS module_libelle,
        m.nombre_credit AS module_credit
      FROM ues u
      LEFT JOIN modules m ON m.id = u.id_module
      WHERE u.$nameForArgument = ?
    ''', [value]);

    return rows.map(UeEntite.fromMap).toList();
  }
}

// ============================================================
// MISE À NIVEAU
// Cherche dans Firestore/Storage les documents nouveaux :
//   • image par défaut (defaultImage.png)
//   • nouveaux cours associés à l'UE
//   • nouveaux examens associés à l'UE
// ============================================================
class UeRefreshImpl implements UeRefreshRepositories {

  final SgcpDatabase      _db;
  final FirebaseFirestore  _firestore;
  final FirebaseStorage    _storage;

  UeRefreshImpl({
    SgcpDatabase?     db,
    FirebaseFirestore? firestore,
    FirebaseStorage?   storage,
  })  : _db        = db        ?? SgcpDatabase.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage   = storage   ?? FirebaseStorage.instance;

  @override
  Future<bool> refresh(UeEntite ue) async {
    bool updated = false;

    // 1. Vérifier l'image par défaut ─────────────────────────
    updated |= await _refreshImage(ue);

    // 2. Vérifier les cours ──────────────────────────────────
    updated |= await _refreshCours(ue);

    // 3. Vérifier les examens ────────────────────────────────
    updated |= await _refreshExamens(ue);

    // 4. Mettre à jour last_updated_at dans SQLite ───────────
    if (updated) {
      await _db.rawUpdate(
        'UPDATE ues SET last_updated_at = ? WHERE code_ue = ?',
        [DateTime.now().toIso8601String(), ue.codeUe],
      );
    }

    return updated;
  }

  // ── Image par défaut ──────────────────────────────────────
  Future<bool> _refreshImage(UeEntite ue) async {
    if (ue.onlineImagePath.isEmpty) return false;

    try {
      final storagePath = _extractStoragePath(ue.onlineImagePath);
      if (storagePath.isEmpty) return false;

      final localPath = await _toAbsolutePath(storagePath);
      final file      = File(localPath);

      if (await file.exists()) return false; // déjà présente

      final ref = _storage.ref().child(storagePath);
      await file.parent.create(recursive: true);
      await ref.writeToFile(file);

      // Mettre à jour le chemin local dans SQLite
      await _db.rawUpdate(
        'UPDATE ues SET local_image_path = ? WHERE code_ue = ?',
        [localPath, ue.codeUe],
      );
      debugPrint("✅ Mise à niveau image : ${ue.codeUe}");
      return true;
    } catch (e) {
      debugPrint("⚠️ Image ${ue.codeUe} : $e");
      return false;
    }
  }

  // ── Nouveaux cours ────────────────────────────────────────
  Future<bool> _refreshCours(UeEntite ue) async {
    bool found = false;
    try {
      final snap = await _firestore
          .collection('cours')
          .where('code_ue', isEqualTo: ue.codeUe)
          .get();

      for (final doc in snap.docs) {
        // Vérifier si le cours existe déjà localement
        final existing = await _db.rawQuery(
          'SELECT id FROM cours WHERE id = ?',
          [doc.id],
        );
        if (existing.isNotEmpty) continue;

        final data        = doc.data();
        final folderPath  = data['folderPath'] as String? ?? '';
        final folderLocal = folderPath.isNotEmpty
            ? await _toAbsolutePath(folderPath)
            : null;

        await _db.upsertCours({
          'id':                doc.id,
          'description':       data['description'],
          'online_image_path': data['onlineImagePath'] ?? '',
          'local_image_path':  '',
          'annee':             data['annee'],
          'status':            data['status'] ?? 'non certifier',
          'etat':              data['etat'] ?? 'en cour',
          'code_ue':           data['code_ue'],
          'id_enseignant':     data['id_enseignant'],
          'folder_path':       folderPath,
          'folder_path_online':data['folderPathOnline'] ?? '',
          'folder_local':      folderLocal,
          'date': (data['date'] as Timestamp?)?.toDate().toIso8601String(),
        });

        // Télécharger les fichiers du cours si possible
        if (folderPath.isNotEmpty) {
          await _tryDownloadFolder(folderPath);
        }
        found = true;
      }
    } catch (e) {
      debugPrint("⚠️ Cours ${ue.codeUe} : $e");
    }
    return found;
  }

  // ── Nouveaux examens ──────────────────────────────────────
  Future<bool> _refreshExamens(UeEntite ue) async {
    bool found = false;
    try {
      final snap = await _firestore
          .collection('examens')
          .where('code_ue', isEqualTo: ue.codeUe)
          .get();

      for (final doc in snap.docs) {
        final existing = await _db.rawQuery(
          'SELECT id FROM examens WHERE id = ?',
          [doc.id],
        );
        if (existing.isNotEmpty) continue;

        final data        = doc.data();
        final folderPath  = data['folderPath'] as String? ?? '';
        final folderLocal = folderPath.isNotEmpty
            ? await _toAbsolutePath(folderPath)
            : null;

        await _db.upsertExamen({
          'id':                 doc.id,
          'titre':              data['titre'],
          'folder_path':        folderPath,
          'folder_path_online': data['folderPathOnline'] ?? '',
          'folder_local':       folderLocal,
          'type_examen':        data['type_examen'] ?? '',
          'code_ue':            data['code_ue'],
          'id_enseignant':      data['id_enseignant'],
          'annee':              data['annee'],
          'description':        data['description'],
        });
        found = true;
      }
    } catch (e) {
      debugPrint("⚠️ Examens ${ue.codeUe} : $e");
    }
    return found;
  }

  // ── Utilitaires ───────────────────────────────────────────
  Future<void> _tryDownloadFolder(String storagePath) async {
    try {
      final ref      = _storage.ref().child(storagePath);
      final listing  = await ref.listAll();
      for (final item in listing.items) {
        final localPath = await _toAbsolutePath(item.fullPath);
        final file      = File(localPath);
        if (await file.exists()) continue;
        await file.parent.create(recursive: true);
        await item.writeToFile(file);
      }
    } catch (_) {}
  }

  String _extractStoragePath(String fullPath) {
    final parts = fullPath.split('/');
    return parts.length < 2 ? '' : parts.sublist(1).join('/');
  }

  Future<String> _toAbsolutePath(String storagePath) async {
    final appDir     = await getApplicationDocumentsDirectory();
    final normalized = storagePath.replaceAll('\\', '/');
    return p.join(appDir.path, 'sgcp_storage', normalized);
  }
}
