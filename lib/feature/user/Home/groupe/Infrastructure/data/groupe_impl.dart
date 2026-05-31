// ============================================================
// groupe_impl.dart — SGCP v6
// Fix principal :
//   PathAccessException permission denied lors de l'export
//   Cause : FilePicker.getDirectoryPath() retourne un chemin
//           restreint (/storage/emulated/0/Pictures/) sur Android 10+
//   Solution : export vers getExternalStorageDirectory() (toujours
//              accessible sans MANAGE_EXTERNAL_STORAGE), sous-dossier
//              "SGCP_Exports/". L'utilisateur retrouve le fichier via
//              son gestionnaire de fichiers dans Android/data/<pkg>/files/
// ============================================================

import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:sgcp/core/data/sgcp_database_local.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/repositories/groupe_repositories.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_storage_service.dart';

// ── Dossier d'export dans le stockage externe accessible ─────
const _kExportFolder = 'SGCP_Exports';

/// Résout le dossier d'export : préfère getExternalStorageDirectory()
/// (Application-Specific External Storage, toujours accessible sans
/// permission spéciale sur Android 10+), sinon retombe sur le
/// répertoire Documents de l'application.
Future<Directory> _resolveExportDir() async {
  Directory? dir;
  try {
    dir = await getExternalStorageDirectory();
  } catch (_) {}
  dir ??= await getApplicationDocumentsDirectory();
  final exports = Directory(p.join(dir.path, _kExportFolder));
  if (!await exports.exists()) await exports.create(recursive: true);
  return exports;
}

// ════════════════════════════════════════════════════════════
// GET ALL — Groupes + Sous-groupes
// ════════════════════════════════════════════════════════════
class GroupeGetAllSqfliteImpl implements GroupeGetAllRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<List<GroupesEntiter>> getAllGroupe() async {
    final user = await LocalStorageService.getUser();
    if (user == null) return [];
    final rows = await _db.getAllGroupesByUser(user.uid);
    return rows.map(_rowToGroupesEntiter).toList();
  }

  @override
  Future<List<GroupesEntiter>> getAllSousGroupe(GroupesEntiter ge) async {
    final rows = await _db.getSousGroupesByGroupe(ge.getId());
    return rows.map((row) => GroupesEntiter(
      id:               row['id'] as int,
      titre:            row['libelle'] as String,
      description:      row['description'] as String? ?? '',
      image:            row['image'] as String? ??
                        'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
      path:             row['folder'] as String? ?? '',
      numberSousGroupe: 0,
    )).toList();
  }

  @override
  Future<List<SousGroupeEntiter>> getSousGroupesTyped(int idGroupe) async {
    final rows = await _db.getSousGroupesByGroupe(idGroupe);
    return rows.map(SousGroupeEntiter.fromMap).toList();
  }

  GroupesEntiter _rowToGroupesEntiter(Map<String, dynamic> row) {
    return GroupesEntiter(
      id:               row['id']               as int,
      titre:            row['titre']             as String,
      description:      row['description']       as String? ?? '',
      image:            row['image']             as String? ??
                        'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
      path:             row['path']              as String? ?? '',
      numberSousGroupe: row['number_sous_groupe'] as int?   ?? 0,
    );
  }
}

// ════════════════════════════════════════════════════════════
// ADD — Groupe
// ════════════════════════════════════════════════════════════
class GroupeAddSqfliteImpl implements GroupeAddRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  bool controleChamts(List<String> chamts) {
    if (chamts.length < 2) return false;
    return chamts[0].trim().isNotEmpty && chamts[1].trim().isNotEmpty;
  }

  @override
  Future<bool> addGroupe(List<String> chamts) async {
    try {
      if (!controleChamts(chamts)) return false;
      final user = await LocalStorageService.getUser();
      if (user == null) return false;

      final titre       = chamts[0].trim();
      final desc        = chamts[1].trim();
      final sourceImage = chamts.length > 2 ? chamts[2] : '';

      final groupeFolder   = await _createGroupeFolder(titre);
      final finalImagePath = await _copyImageToFolder(
        sourceImagePath: sourceImage,
        titre: titre,
        destFolder: groupeFolder,
      );

      final id = await _db.insertGroupe({
        'titre':              titre,
        'description':        desc,
        'image':              finalImagePath,
        'path':               groupeFolder,
        'number_sous_groupe': 0,
        'id_user':            user.uid,
        'created_at':         DateTime.now().toIso8601String(),
      });
      return id > 0;
    } catch (e) {
      debugPrint('GroupeAddSqfliteImpl.addGroupe error: $e');
      return false;
    }
  }

  Future<String> _createGroupeFolder(String titre) async {
    final appDir   = await getApplicationDocumentsDirectory();
    final safeName = _safe(titre);
    final path = p.join(appDir.path, 'groupes',
        '${safeName}_${DateTime.now().millisecondsSinceEpoch}');
    await Directory(path).create(recursive: true);
    return path;
  }

  Future<String> _copyImageToFolder({
    required String sourceImagePath,
    required String titre,
    required String destFolder,
  }) async {
    if (sourceImagePath.isEmpty) {
      return 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg';
    }
    final src = File(sourceImagePath);
    if (!await src.exists()) {
      return 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg';
    }
    final ext      = p.extension(sourceImagePath).toLowerCase();
    final destPath = p.join(destFolder, '${_safe(titre)}$ext');
    await File(destPath).writeAsBytes(await src.readAsBytes(), flush: true);
    debugPrint('✅ Image groupe copiée : $destPath');
    return destPath;
  }

  String _safe(String s) =>
      s.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
}

// ════════════════════════════════════════════════════════════
// UPDATE — Groupe
// ════════════════════════════════════════════════════════════
class GroupeUpdateSqfliteImpl implements GroupeUpdateRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  bool controleChamts(GroupesEntiter ge) => ge.getTitre().trim().isNotEmpty;

  @override
  Future<bool> updateGroupe(GroupesEntiter ge) async {
    try {
      if (!controleChamts(ge)) return false;
      final rows = await _db.update(
        'groupes',
        {
          'titre':       ge.getTitre(),
          'description': ge.getDescription(),
          'image':       ge.getImage(),
        },
        'id = ?', [ge.getId()],
      );
      return rows > 0;
    } catch (e) {
      debugPrint('GroupeUpdateSqfliteImpl.updateGroupe error: $e');
      return false;
    }
  }
}

// ════════════════════════════════════════════════════════════
// DELETE — Groupe (cascade dossier + BDD)
// ════════════════════════════════════════════════════════════
class GroupeDeleteSqfliteImpl implements GroupeDeleteRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<bool> deleteGroupe(int id) async {
    try {
      final groupe      = await _db.getGroupeById(id);
      final sousGroupes = await _db.getSousGroupesByGroupe(id);

      for (final sg in sousGroupes) {
        final sgId = sg['id'] as int;
        await _db.delete('fichiers_groupes', 'id_sous_groupe = ?', [sgId]);
        await _db.deleteSousGroupe(sgId);
      }

      final rows = await _db.deleteGroupe(id);

      if (groupe != null) {
        final path = groupe['path'] as String?;
        if (path != null && path.isNotEmpty) {
          final dir = Directory(path);
          if (await dir.exists()) await dir.delete(recursive: true);
        }
      }
      return rows > 0;
    } catch (e) {
      debugPrint('GroupeDeleteSqfliteImpl.deleteGroupe error: $e');
      return false;
    }
  }
}

// ════════════════════════════════════════════════════════════
// EXPORT — Groupe
// FIX : remplace FilePicker.getDirectoryPath() par
//       getExternalStorageDirectory() → toujours accessible
// ════════════════════════════════════════════════════════════
class GroupeExportSqfliteImpl implements GroupeExportRepositories {

  @override
  Future<bool> exporterGroupe(GroupesEntiter ge) async {
    final sourcePath = ge.getPath();

    if (sourcePath.isEmpty) {
      throw Exception(
          '[ExportGroupe] Chemin du groupe vide pour « ${ge.getTitre()} ».');
    }

    final sourceDir = Directory(sourcePath);
    if (!await sourceDir.exists()) {
      throw Exception('[ExportGroupe] Dossier introuvable : $sourcePath');
    }

    // ── Compression en mémoire ──────────────────────────────
    final archive  = Archive();
    final entities = sourceDir.listSync(recursive: true);

    if (entities.isEmpty) {
      throw Exception('[ExportGroupe] Le dossier est vide, rien à exporter.');
    }

    for (final entity in entities) {
      final relative = entity.path.substring(sourceDir.path.length + 1);
      if (entity is File) {
        final bytes = await entity.readAsBytes();
        archive.addFile(ArchiveFile(relative, bytes.length, bytes));
      } else {
        archive.addFile(ArchiveFile('$relative/', 0, []));
      }
    }

    final zipData = ZipEncoder().encode(archive);
    if (zipData == null) {
      throw Exception('[ExportGroupe] Échec de la compression ZIP.');
    }

    // ── Écriture dans le stockage accessible ───────────────
    final exportDir  = await _resolveExportDir();
    final safeName   = ge.getTitre().replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final outputPath = _uniquePath(exportDir.path, safeName, '.zip');
    final outputFile = File(outputPath);

    await outputFile.writeAsBytes(zipData, flush: true);

    if (!await outputFile.exists()) {
      throw Exception('[ExportGroupe] Fichier ZIP non créé : $outputPath');
    }

    debugPrint('✅ Export groupe → $outputPath');
    return true;
  }

  // Renvoie le chemin d'export pour l'afficher à l'utilisateur
  Future<String> getExportPath(GroupesEntiter ge) async {
    final exportDir = await _resolveExportDir();
    final safeName  = ge.getTitre().replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    return p.join(exportDir.path, '$safeName.zip');
  }
}

// ════════════════════════════════════════════════════════════
// ADD SOUS-GROUPE — copie de l'image en binaire (fix cache)
// ════════════════════════════════════════════════════════════
class SousGroupeAddSqfliteImpl {
  final SgcpDatabase _db = SgcpDatabase.instance;

  Future<bool> addSousGroupe({
    required int    idGroupe,
    required String libelle,
    String description = '',
    String image       = '',
  }) async {
    final id = await addSousGroupeAndReturnId(
      idGroupe: idGroupe, libelle: libelle,
      description: description, image: image,
    );
    return id > 0;
  }

  Future<int> addSousGroupeAndReturnId({
    required int    idGroupe,
    required String libelle,
    String description = '',
    String image       = '',
  }) async {
    try {
      if (libelle.trim().isEmpty) {
        throw Exception('[AddSousGroupe] Le libellé est vide.');
      }

      final groupe = await _db.getGroupeById(idGroupe);
      if (groupe == null) {
        throw Exception('[AddSousGroupe] Groupe $idGroupe introuvable.');
      }

      final groupePath = groupe['path'] as String? ?? '';
      if (groupePath.isEmpty) {
        throw Exception('[AddSousGroupe] Le chemin du groupe est vide.');
      }

      final safeName   = libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
      final folderPath = p.join(
          groupePath, '${safeName}_${DateTime.now().millisecondsSinceEpoch}');
      await Directory(folderPath).create(recursive: true);

      final finalImage = await _copyImageToFolder(
        sourceImagePath: image, libelle: libelle, destFolder: folderPath,
      );

      final id = await _db.insertSousGroupe({
        'libelle':     libelle,
        'description': description,
        'image':       finalImage,
        'folder':      folderPath,
        'id_groupe':   idGroupe,
      });

      if (id <= 0) throw Exception('[AddSousGroupe] Insertion SQLite échouée.');

      final currentCount = groupe['number_sous_groupe'] as int? ?? 0;
      await _db.update('groupes', {'number_sous_groupe': currentCount + 1},
          'id = ?', [idGroupe]);

      return id;
    } catch (e) {
      debugPrint('SousGroupeAddSqfliteImpl.addSousGroupeAndReturnId error: $e');
      rethrow;
    }
  }

  Future<String> _copyImageToFolder({
    required String sourceImagePath,
    required String libelle,
    required String destFolder,
  }) async {
    const defaultAsset =
        'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg';
    if (sourceImagePath.isEmpty || sourceImagePath.startsWith('assets/')) {
      return defaultAsset;
    }
    final src = File(sourceImagePath);
    if (!await src.exists()) {
      debugPrint(
          '[AddSousGroupe] Image source introuvable : $sourceImagePath → défaut.');
      return defaultAsset;
    }
    final ext      = p.extension(sourceImagePath).toLowerCase();
    final safe     = libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final destPath = p.join(destFolder, 'cover_$safe$ext');
    final Uint8List bytes = await src.readAsBytes();
    await File(destPath).writeAsBytes(bytes, flush: true);
    debugPrint('✅ Image sous-groupe copiée : $destPath');
    return destPath;
  }
}

// ════════════════════════════════════════════════════════════
// UPDATE + DELETE — Sous-groupe
// ════════════════════════════════════════════════════════════
class SousGroupeUpdateSqfliteImpl implements SousGroupeRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<bool> updateSousGroupe(SousGroupeEntiter se) async {
    try {
      if (se.libelle.trim().isEmpty) {
        throw Exception('[UpdateSousGroupe] Libellé vide.');
      }

      String finalImage = se.image;
      if (se.image.isNotEmpty &&
          !se.image.startsWith('assets/') &&
          se.folder.isNotEmpty) {
        final src = File(se.image);
        if (await src.exists()) {
          final ext      = p.extension(se.image).toLowerCase();
          final safe     = se.libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
          final destPath = p.join(se.folder, 'cover_${safe}_upd$ext');
          await File(destPath).writeAsBytes(
              await src.readAsBytes(), flush: true);
          finalImage = destPath;
        }
      }

      final rows = await _db.update('sous_groupes', {
        'libelle':     se.libelle,
        'description': se.description,
        'image':       finalImage,
      }, 'id = ?', [se.id]);
      return rows > 0;
    } catch (e) {
      debugPrint('SousGroupeUpdateSqfliteImpl.updateSousGroupe error: $e');
      rethrow;
    }
  }

  @override
  Future<bool> deleteSousGroupe(int id) async {
    try {
      await _db.delete('fichiers_groupes', 'id_sous_groupe = ?', [id]);

      final rows = await _db.rawQuery(
          'SELECT folder FROM sous_groupes WHERE id = ?', [id]);
      if (rows.isNotEmpty) {
        final folder = rows.first['folder'] as String? ?? '';
        if (folder.isNotEmpty) {
          final dir = Directory(folder);
          if (await dir.exists()) await dir.delete(recursive: true);
        }
      }

      final deleted = await _db.deleteSousGroupe(id);
      return deleted > 0;
    } catch (e) {
      debugPrint('SousGroupeUpdateSqfliteImpl.deleteSousGroupe error: $e');
      rethrow;
    }
  }

  @override
  Future<SousGroupeEntiter?> getSousGroupeById(int id) async {
    final db   = await _db.database;
    final rows = await db.query('sous_groupes',
        where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return SousGroupeEntiter.fromMap(rows.first);
  }
}

// ════════════════════════════════════════════════════════════
// EXPORT — Sous-groupe
// FIX : même correctif que GroupeExportSqfliteImpl
// ════════════════════════════════════════════════════════════
class SousGroupeExportSqfliteImpl {

  Future<bool> exporterSousGroupe(SousGroupeEntiter se) async {
    if (se.folder.isEmpty) {
      throw Exception(
          '[ExportSousGroupe] Chemin vide pour « ${se.libelle} ».');
    }

    final sourceDir = Directory(se.folder);
    if (!await sourceDir.exists()) {
      throw Exception('[ExportSousGroupe] Dossier introuvable : ${se.folder}');
    }

    final archive  = Archive();
    final entities = sourceDir.listSync(recursive: true);
    if (entities.isEmpty) {
      throw Exception('[ExportSousGroupe] Le dossier est vide.');
    }

    for (final entity in entities) {
      final relative = entity.path.substring(sourceDir.path.length + 1);
      if (entity is File) {
        final bytes = await entity.readAsBytes();
        archive.addFile(ArchiveFile(relative, bytes.length, bytes));
      } else {
        archive.addFile(ArchiveFile('$relative/', 0, []));
      }
    }

    final zipData = ZipEncoder().encode(archive);
    if (zipData == null) {
      throw Exception('[ExportSousGroupe] Échec de la compression ZIP.');
    }

    // ── Écriture dans le stockage accessible ───────────────
    final exportDir  = await _resolveExportDir();
    final safeName   = se.libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final outputPath = _uniquePath(exportDir.path, safeName, '.zip');
    final outputFile = File(outputPath);

    await outputFile.writeAsBytes(zipData, flush: true);

    if (!await outputFile.exists()) {
      throw Exception('[ExportSousGroupe] ZIP non créé : $outputPath');
    }

    debugPrint('✅ Export sous-groupe → $outputPath');
    return true;
  }

  /// Retourne le chemin où sera écrit l'export (pour l'afficher à l'utilisateur)
  Future<String> getExportPath(SousGroupeEntiter se) async {
    final exportDir = await _resolveExportDir();
    final safeName  = se.libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    return p.join(exportDir.path, '$safeName.zip');
  }
}

// ════════════════════════════════════════════════════════════
// EXPORT — Fichier seul
// FIX : même correctif
// ════════════════════════════════════════════════════════════
class FichierExportSqfliteImpl {

  Future<bool> exporterFichier(FileEntite fe) async {
    final srcPath = fe.getPath();
    if (srcPath.isEmpty) {
      throw Exception('[ExportFichier] Chemin vide pour « ${fe.getTitre()} ».');
    }

    final srcFile = File(srcPath);
    if (!await srcFile.exists()) {
      throw Exception('[ExportFichier] Fichier introuvable : $srcPath');
    }

    // ── Copie dans le dossier d'export ─────────────────────
    final exportDir     = await _resolveExportDir();
    final originalName  = p.basename(srcPath);
    final stem          = p.basenameWithoutExtension(srcPath);
    final ext           = p.extension(srcPath);
    final destPath      = _uniquePath(exportDir.path, stem, ext,
        baseName: originalName);
    final Uint8List bytes = await srcFile.readAsBytes();
    await File(destPath).writeAsBytes(bytes, flush: true);

    if (!await File(destPath).exists()) {
      throw Exception('[ExportFichier] Fichier non créé : $destPath');
    }

    debugPrint('✅ Export fichier → $destPath');
    return true;
  }

  Future<String> getExportPath(FileEntite fe) async {
    final exportDir = await _resolveExportDir();
    return p.join(exportDir.path, p.basename(fe.getPath()));
  }
}

// ════════════════════════════════════════════════════════════
// ADD FICHIER SOUS-GROUPE
// ════════════════════════════════════════════════════════════
class FichierSousGroupeAddSqfliteImpl implements FichierGroupeRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<bool> addFichier({
    required int    idSousGroupe,
    required String sourcePath,
    required String titre,
    String description = '',
    String session     = '',
  }) async {
    try {
      if (sourcePath.isEmpty) throw Exception('[AddFichier] Chemin source vide.');
      if (titre.trim().isEmpty) throw Exception('[AddFichier] Titre vide.');

      final db     = await SgcpDatabase.instance.database;
      final sgRows = await db.query('sous_groupes',
          where: 'id = ?', whereArgs: [idSousGroupe], limit: 1);
      if (sgRows.isEmpty) {
        throw Exception('[AddFichier] Sous-groupe $idSousGroupe introuvable.');
      }

      final folder = sgRows.first['folder'] as String? ?? '';
      if (folder.isEmpty) {
        throw Exception('[AddFichier] Dossier du sous-groupe vide.');
      }

      final destDir = Directory(folder);
      if (!await destDir.exists()) await destDir.create(recursive: true);

      final srcFile = File(sourcePath);
      if (!await srcFile.exists()) {
        throw Exception('[AddFichier] Fichier source introuvable : $sourcePath');
      }

      final ext      = p.extension(sourcePath);
      final destPath = p.join(
          folder, '${DateTime.now().millisecondsSinceEpoch}$ext');
      await File(destPath).writeAsBytes(
          await srcFile.readAsBytes(), flush: true);

      final id = await _db.insertFichierGroupe({
        'titre':          titre,
        'session':        session.isNotEmpty ? session : _currentSession(),
        'path':           destPath,
        'description':    description,
        'is_like':        0,
        'id_sous_groupe': idSousGroupe,
      });

      if (id <= 0) throw Exception('[AddFichier] Insertion SQLite échouée.');
      return true;
    } catch (e) {
      debugPrint('FichierSousGroupeAddSqfliteImpl.addFichier error: $e');
      rethrow;
    }
  }

  @override
  Future<bool> updateFichier(FileEntite fe) async {
    try {
      final rows = await _db.update('fichiers_groupes', {
        'titre':       fe.getTitre(),
        'description': fe.getDescription(),
        'session':     fe.getSection(),
      }, 'id = ?', [fe.getId()]);
      return rows > 0;
    } catch (e) {
      debugPrint('updateFichier error: $e');
      return false;
    }
  }

  @override
  Future<bool> deleteFichier(int id) async {
    try {
      final rows = await _db.rawQuery(
          'SELECT path FROM fichiers_groupes WHERE id = ?', [id]);
      if (rows.isNotEmpty) {
        final path = rows.first['path'] as String? ?? '';
        if (path.isNotEmpty) {
          final f = File(path);
          if (await f.exists()) await f.delete();
        }
      }
      final deleted = await _db.deleteFichierGroupe(id);
      return deleted > 0;
    } catch (e) {
      debugPrint('deleteFichier error: $e');
      return false;
    }
  }

  String _currentSession() {
    final now = DateTime.now();
    return '${now.year}/${now.year + 1}';
  }
}

// ════════════════════════════════════════════════════════════
// HELPERS
// ════════════════════════════════════════════════════════════

/// Génère un chemin unique : ajoute un suffixe timestamp si le fichier existe déjà
String _uniquePath(String dir, String stem, String ext,
    {String? baseName}) {
  final base = baseName ?? '$stem$ext';
  var destPath = p.join(dir, base);
  if (File(destPath).existsSync()) {
    destPath = p.join(dir,
        '${stem}_${DateTime.now().millisecondsSinceEpoch}$ext');
  }
  return destPath;
}





















































// // ============================================================
// // groupe_impl.dart — SGCP v5
// // Corrections :
// //   1. SousGroupeAddSqfliteImpl.addSousGroupe / addSousGroupeAndReturnId :
// //      l'image est copiée en binaire dans le dossier du sous-groupe
// //      (fix cache : chemin absolu toujours valide même après vidage du cache)
// //   2. GroupeGetAllSqfliteImpl : getSousGroupesTyped retourne SousGroupeEntiter
// //   3. SousGroupeUpdateSqfliteImpl / SousGroupeDeleteSqfliteImpl : nouveaux
// //   4. FichierSousGroupeAddSqfliteImpl.addFichier : inchangé mais robuste
// //   5. Export groupe/sous-groupe avec exceptions détaillées
// //   6. Export fichier seul (copie binaire sans compression)
// // ============================================================

// import 'dart:io';
// import 'dart:typed_data';

// import 'package:archive/archive_io.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:path/path.dart' as p;
// import 'package:path_provider/path_provider.dart';

// import 'package:sgcp/core/data/sgcp_database_local.dart';
// import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
// import 'package:sgcp/feature/user/Home/groupe/Domain/repositories/groupe_repositories.dart';
// import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
// import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';
// import 'package:sgcp/feature/user/user/Infrastructure/data/local_storage_service.dart';

// // ════════════════════════════════════════════════════════════
// // GET ALL — Groupes + Sous-groupes
// // ════════════════════════════════════════════════════════════
// class GroupeGetAllSqfliteImpl implements GroupeGetAllRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   Future<List<GroupesEntiter>> getAllGroupe() async {
//     final user = await LocalStorageService.getUser();
//     if (user == null) return [];
//     final rows = await _db.getAllGroupesByUser(user.uid);
//     return rows.map(_rowToGroupesEntiter).toList();
//   }

//   // Rétrocompatibilité : renvoie des GroupesEntiter (pour les pages existantes)
//   @override
//   Future<List<GroupesEntiter>> getAllSousGroupe(GroupesEntiter ge) async {
//     final rows = await _db.getSousGroupesByGroupe(ge.getId());
//     return rows.map((row) => GroupesEntiter(
//       id:               row['id']    as int,
//       titre:            row['libelle'] as String,
//       description:      row['description'] as String? ?? '',
//       image:            row['image']  as String? ??
//                         'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
//       path:             row['folder'] as String? ?? '',
//       numberSousGroupe: 0,
//     )).toList();
//   }

//   // Typé — utilisé par SousGroupePage et SousGroupeWidget
//   @override
//   Future<List<SousGroupeEntiter>> getSousGroupesTyped(int idGroupe) async {
//     final rows = await _db.getSousGroupesByGroupe(idGroupe);
//     return rows.map(SousGroupeEntiter.fromMap).toList();
//   }

//   GroupesEntiter _rowToGroupesEntiter(Map<String, dynamic> row) {
//     return GroupesEntiter(
//       id:               row['id']               as int,
//       titre:            row['titre']             as String,
//       description:      row['description']       as String? ?? '',
//       image:            row['image']             as String? ??
//                         'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
//       path:             row['path']              as String? ?? '',
//       numberSousGroupe: row['number_sous_groupe'] as int?   ?? 0,
//     );
//   }
// }

// // ════════════════════════════════════════════════════════════
// // ADD — Groupe
// // ════════════════════════════════════════════════════════════
// class GroupeAddSqfliteImpl implements GroupeAddRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   bool controleChamts(List<String> chamts) {
//     if (chamts.length < 2) return false;
//     return chamts[0].trim().isNotEmpty && chamts[1].trim().isNotEmpty;
//   }

//   @override
//   Future<bool> addGroupe(List<String> chamts) async {
//     try {
//       if (!controleChamts(chamts)) return false;

//       final user = await LocalStorageService.getUser();
//       if (user == null) return false;

//       final titre       = chamts[0].trim();
//       final desc        = chamts[1].trim();
//       final sourceImage = chamts.length > 2 ? chamts[2] : '';

//       final groupeFolder  = await _createGroupeFolder(titre);
//       final finalImagePath = await _copyImageToFolder(
//         sourceImagePath: sourceImage,
//         titre:           titre,
//         destFolder:      groupeFolder,
//       );

//       final id = await _db.insertGroupe({
//         'titre':              titre,
//         'description':        desc,
//         'image':              finalImagePath,
//         'path':               groupeFolder,
//         'number_sous_groupe': 0,
//         'id_user':            user.uid,
//         'created_at':         DateTime.now().toIso8601String(),
//       });
//       return id > 0;
//     } catch (e) {
//       debugPrint('GroupeAddSqfliteImpl.addGroupe error: $e');
//       return false;
//     }
//   }

//   Future<String> _createGroupeFolder(String titre) async {
//     final appDir   = await getApplicationDocumentsDirectory();
//     final safeName = _safe(titre);
//     // Suffixe timestamp pour éviter collision si même titre
//     final path = p.join(appDir.path, 'groupes', '${safeName}_${DateTime.now().millisecondsSinceEpoch}');
//     await Directory(path).create(recursive: true);
//     return path;
//   }

//   Future<String> _copyImageToFolder({
//     required String sourceImagePath,
//     required String titre,
//     required String destFolder,
//   }) async {
//     if (sourceImagePath.isEmpty) {
//       return 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg';
//     }
//     final src = File(sourceImagePath);
//     if (!await src.exists()) {
//       return 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg';
//     }
//     final ext      = p.extension(sourceImagePath).toLowerCase();
//     final destPath = p.join(destFolder, '${_safe(titre)}$ext');
//     final bytes    = await src.readAsBytes();
//     await File(destPath).writeAsBytes(bytes, flush: true);
//     debugPrint('✅ Image groupe copiée : $destPath');
//     return destPath;
//   }

//   String _safe(String s) =>
//       s.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
// }

// // ════════════════════════════════════════════════════════════
// // UPDATE — Groupe (avec mise à jour de l'image si changée)
// // ════════════════════════════════════════════════════════════
// class GroupeUpdateSqfliteImpl implements GroupeUpdateRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   bool controleChamts(GroupesEntiter ge) => ge.getTitre().trim().isNotEmpty;

//   @override
//   Future<bool> updateGroupe(GroupesEntiter ge) async {
//     try {
//       if (!controleChamts(ge)) return false;
//       final rows = await _db.update(
//         'groupes',
//         {
//           'titre':       ge.getTitre(),
//           'description': ge.getDescription(),
//           'image':       ge.getImage(),
//         },
//         'id = ?',
//         [ge.getId()],
//       );
//       return rows > 0;
//     } catch (e) {
//       debugPrint('GroupeUpdateSqfliteImpl.updateGroupe error: $e');
//       return false;
//     }
//   }
// }

// // ════════════════════════════════════════════════════════════
// // DELETE — Groupe (cascade dossier + BDD)
// // ════════════════════════════════════════════════════════════
// class GroupeDeleteSqfliteImpl implements GroupeDeleteRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   Future<bool> deleteGroupe(int id) async {
//     try {
//       final groupe      = await _db.getGroupeById(id);
//       final sousGroupes = await _db.getSousGroupesByGroupe(id);

//       for (final sg in sousGroupes) {
//         final sgId = sg['id'] as int;
//         await _db.delete('fichiers_groupes', 'id_sous_groupe = ?', [sgId]);
//         await _db.deleteSousGroupe(sgId);
//       }

//       final rows = await _db.deleteGroupe(id);

//       if (groupe != null) {
//         final path = groupe['path'] as String?;
//         if (path != null && path.isNotEmpty) {
//           final dir = Directory(path);
//           if (await dir.exists()) await dir.delete(recursive: true);
//         }
//       }
//       return rows > 0;
//     } catch (e) {
//       debugPrint('GroupeDeleteSqfliteImpl.deleteGroupe error: $e');
//       return false;
//     }
//   }
// }

// // ════════════════════════════════════════════════════════════
// // EXPORT — Groupe  (zip + exceptions détaillées)
// // ════════════════════════════════════════════════════════════
// class GroupeExportSqfliteImpl implements GroupeExportRepositories {
//   @override
//   Future<bool> exporterGroupe(GroupesEntiter ge) async {
//     final sourcePath = ge.getPath();
//     if (sourcePath.isEmpty) {
//       throw Exception(
//         '[ExportGroupe] Chemin du groupe vide pour « ${ge.getTitre()} ».',
//       );
//     }

//     final sourceDir = Directory(sourcePath);
//     if (!await sourceDir.exists()) {
//       throw Exception(
//         '[ExportGroupe] Dossier introuvable : $sourcePath',
//       );
//     }

//     // 1. Compression en mémoire
//     final archive  = Archive();
//     final entities = sourceDir.listSync(recursive: true);
//     if (entities.isEmpty) {
//       throw Exception(
//         '[ExportGroupe] Le dossier est vide, rien à exporter.',
//       );
//     }

//     for (final entity in entities) {
//       final relative = entity.path.substring(sourceDir.path.length + 1);
//       if (entity is File) {
//         final bytes = await entity.readAsBytes();
//         archive.addFile(ArchiveFile(relative, bytes.length, bytes));
//       } else {
//         archive.addFile(ArchiveFile('$relative/', 0, []));
//       }
//     }

//     final zipData = ZipEncoder().encode(archive);
//     if (zipData == null) {
//       throw Exception('[ExportGroupe] Échec de la compression ZIP.');
//     }

//     // 2. Dossier de destination
//     final selectedDir = await FilePicker.getDirectoryPath();
//     if (selectedDir == null) {
//       throw Exception('[ExportGroupe] Exportation annulée par l\'utilisateur.');
//     }

//     // 3. Écriture binaire
//     final safeName   = ge.getTitre().replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
//     final outputFile = File(p.join(selectedDir, '$safeName.zip'));
//     await outputFile.writeAsBytes(zipData, flush: true);

//     if (!await outputFile.exists()) {
//       throw Exception(
//         '[ExportGroupe] Fichier ZIP non créé : ${outputFile.path}',
//       );
//     }
//     debugPrint('✅ Export groupe → ${outputFile.path}');
//     return true;
//   }
// }

// // ════════════════════════════════════════════════════════════
// // ADD SOUS-GROUPE — copie de l'image en binaire (fix cache)
// // ════════════════════════════════════════════════════════════
// class SousGroupeAddSqfliteImpl {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   // ── Retourne bool (usage interne simple) ─────────────────
//   Future<bool> addSousGroupe({
//     required int    idGroupe,
//     required String libelle,
//     String description = '',
//     String image       = '',
//   }) async {
//     final id = await addSousGroupeAndReturnId(
//       idGroupe:    idGroupe,
//       libelle:     libelle,
//       description: description,
//       image:       image,
//     );
//     return id > 0;
//   }

//   // ── Retourne l'id inséré (usage depuis UsecaseGroupe) ────
//   Future<int> addSousGroupeAndReturnId({
//     required int    idGroupe,
//     required String libelle,
//     String description = '',
//     String image       = '',
//   }) async {
//     try {
//       if (libelle.trim().isEmpty) {
//         throw Exception('[AddSousGroupe] Le libellé est vide.');
//       }

//       final groupe = await _db.getGroupeById(idGroupe);
//       if (groupe == null) {
//         throw Exception('[AddSousGroupe] Groupe $idGroupe introuvable.');
//       }

//       final groupePath = groupe['path'] as String? ?? '';
//       if (groupePath.isEmpty) {
//         throw Exception('[AddSousGroupe] Le chemin du groupe est vide.');
//       }

//       final safeName   = libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
//       // Suffixe timestamp → évite collision entre sous-groupes de même nom
//       final folderPath = p.join(
//         groupePath,
//         '${safeName}_${DateTime.now().millisecondsSinceEpoch}',
//       );
//       await Directory(folderPath).create(recursive: true);

//       // ── FIX CACHE : copier l'image en chemin absolu ──────
//       // Si l'image est un chemin absolu (fichier local temporaire picker),
//       // on la copie dans le dossier du sous-groupe pour qu'elle survive
//       // au vidage du cache de l'app.
//       final finalImage = await _copyImageToFolder(
//         sourceImagePath: image,
//         libelle:         libelle,
//         destFolder:      folderPath,
//       );

//       final id = await _db.insertSousGroupe({
//         'libelle':     libelle,
//         'description': description,
//         'image':       finalImage,
//         'folder':      folderPath,
//         'id_groupe':   idGroupe,
//       });

//       if (id <= 0) {
//         throw Exception('[AddSousGroupe] Insertion SQLite échouée.');
//       }

//       // Mise à jour du compteur du groupe parent
//       final currentCount = groupe['number_sous_groupe'] as int? ?? 0;
//       await _db.update(
//         'groupes',
//         {'number_sous_groupe': currentCount + 1},
//         'id = ?',
//         [idGroupe],
//       );

//       return id;
//     } catch (e) {
//       debugPrint('SousGroupeAddSqfliteImpl.addSousGroupeAndReturnId error: $e');
//       rethrow; // Propage pour que UsecaseGroupe puisse l'afficher
//     }
//   }

//   /// Copie l'image source en binaire dans destFolder.
//   /// Retourne le chemin absolu local — jamais un chemin temporaire du cache.
//   /// Si pas d'image fournie ou fichier absent, retourne le chemin de l'asset.
//   Future<String> _copyImageToFolder({
//     required String sourceImagePath,
//     required String libelle,
//     required String destFolder,
//   }) async {
//     const defaultAsset =
//         'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg';

//     if (sourceImagePath.isEmpty || sourceImagePath.startsWith('assets/')) {
//       return defaultAsset;
//     }

//     final src = File(sourceImagePath);
//     if (!await src.exists()) {
//       debugPrint(
//         '[AddSousGroupe] Image source introuvable : $sourceImagePath → utilisation du défaut.',
//       );
//       return defaultAsset;
//     }

//     final ext      = p.extension(sourceImagePath).toLowerCase();
//     final safe     = libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
//     final destPath = p.join(destFolder, 'cover_$safe$ext');

//     final Uint8List bytes = await src.readAsBytes();
//     await File(destPath).writeAsBytes(bytes, flush: true);
//     debugPrint('✅ Image sous-groupe copiée : $destPath');
//     return destPath;
//   }
// }

// // ════════════════════════════════════════════════════════════
// // UPDATE — Sous-groupe
// // ════════════════════════════════════════════════════════════
// class SousGroupeUpdateSqfliteImpl implements SousGroupeRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   Future<bool> updateSousGroupe(SousGroupeEntiter se) async {
//     try {
//       if (se.libelle.trim().isEmpty) {
//         throw Exception('[UpdateSousGroupe] Libellé vide.');
//       }

//       // Si l'image a changé et est un chemin absolu temporaire,
//       // on la copie dans le dossier du sous-groupe
//       String finalImage = se.image;
//       if (se.image.isNotEmpty &&
//           !se.image.startsWith('assets/') &&
//           se.folder.isNotEmpty) {
//         final src = File(se.image);
//         if (await src.exists()) {
//           final ext      = p.extension(se.image).toLowerCase();
//           final safe     = se.libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
//           final destPath = p.join(se.folder, 'cover_${safe}_upd$ext');
//           final bytes    = await src.readAsBytes();
//           await File(destPath).writeAsBytes(bytes, flush: true);
//           finalImage = destPath;
//         }
//       }

//       final rows = await _db.update(
//         'sous_groupes',
//         {
//           'libelle':     se.libelle,
//           'description': se.description,
//           'image':       finalImage,
//         },
//         'id = ?',
//         [se.id],
//       );
//       return rows > 0;
//     } catch (e) {
//       debugPrint('SousGroupeUpdateSqfliteImpl.updateSousGroupe error: $e');
//       rethrow;
//     }
//   }

//   @override
//   Future<bool> deleteSousGroupe(int id) async {
//     try {
//       // Supprimer les fichiers liés
//       await _db.delete('fichiers_groupes', 'id_sous_groupe = ?', [id]);

//       // Supprimer le dossier physique
//       final rows = await _db.rawQuery(
//         'SELECT folder FROM sous_groupes WHERE id = ?',
//         [id],
//       );
//       if (rows.isNotEmpty) {
//         final folder = rows.first['folder'] as String? ?? '';
//         if (folder.isNotEmpty) {
//           final dir = Directory(folder);
//           if (await dir.exists()) await dir.delete(recursive: true);
//         }
//       }

//       final deleted = await _db.deleteSousGroupe(id);
//       return deleted > 0;
//     } catch (e) {
//       debugPrint('SousGroupeUpdateSqfliteImpl.deleteSousGroupe error: $e');
//       rethrow;
//     }
//   }

//   @override
//   Future<SousGroupeEntiter?> getSousGroupeById(int id) async {
//     final db   = await _db.database;
//     final rows = await db.query(
//       'sous_groupes',
//       where:     'id = ?',
//       whereArgs: [id],
//       limit:     1,
//     );
//     if (rows.isEmpty) return null;
//     return SousGroupeEntiter.fromMap(rows.first);
//   }
// }

// // ════════════════════════════════════════════════════════════
// // EXPORT — Sous-groupe (zip + exceptions détaillées)
// // ════════════════════════════════════════════════════════════
// class SousGroupeExportSqfliteImpl {
//   Future<bool> exporterSousGroupe(SousGroupeEntiter se) async {
//     if (se.folder.isEmpty) {
//       throw Exception(
//         '[ExportSousGroupe] Chemin du sous-groupe vide pour « ${se.libelle} ».',
//       );
//     }

//     final sourceDir = Directory(se.folder);
//     if (!await sourceDir.exists()) {
//       throw Exception(
//         '[ExportSousGroupe] Dossier introuvable : ${se.folder}',
//       );
//     }

//     final archive  = Archive();
//     final entities = sourceDir.listSync(recursive: true);
//     if (entities.isEmpty) {
//       throw Exception('[ExportSousGroupe] Le dossier est vide.');
//     }

//     for (final entity in entities) {
//       final relative = entity.path.substring(sourceDir.path.length + 1);
//       if (entity is File) {
//         final bytes = await entity.readAsBytes();
//         archive.addFile(ArchiveFile(relative, bytes.length, bytes));
//       } else {
//         archive.addFile(ArchiveFile('$relative/', 0, []));
//       }
//     }

//     final zipData = ZipEncoder().encode(archive);
//     if (zipData == null) {
//       throw Exception('[ExportSousGroupe] Échec de la compression ZIP.');
//     }

//     final selectedDir = await FilePicker.getDirectoryPath();
//     if (selectedDir == null) {
//       throw Exception(
//         '[ExportSousGroupe] Exportation annulée par l\'utilisateur.',
//       );
//     }

//     final safeName   = se.libelle.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
//     final outputFile = File(p.join(selectedDir, '$safeName.zip'));
//     await outputFile.writeAsBytes(zipData, flush: true);

//     if (!await outputFile.exists()) {
//       throw Exception(
//         '[ExportSousGroupe] ZIP non créé : ${outputFile.path}',
//       );
//     }
//     debugPrint('✅ Export sous-groupe → ${outputFile.path}');
//     return true;
//   }
// }

// // ════════════════════════════════════════════════════════════
// // EXPORT — Fichier seul (copie binaire, pas de compression)
// // ════════════════════════════════════════════════════════════
// class FichierExportSqfliteImpl {
//   Future<bool> exporterFichier(FileEntite fe) async {
//     final srcPath = fe.getPath();
//     if (srcPath.isEmpty) {
//       throw Exception(
//         '[ExportFichier] Chemin vide pour « ${fe.getTitre()} ».',
//       );
//     }

//     final srcFile = File(srcPath);
//     if (!await srcFile.exists()) {
//       throw Exception(
//         '[ExportFichier] Fichier source introuvable : $srcPath',
//       );
//     }

//     final selectedDir = await FilePicker.getDirectoryPath();
//     if (selectedDir == null) {
//       throw Exception('[ExportFichier] Exportation annulée par l\'utilisateur.');
//     }

//     // Conserver le nom d'origine (+ timestamp si collision)
//     final originalName = p.basename(srcPath);
//     var destPath = p.join(selectedDir, originalName);
//     if (await File(destPath).exists()) {
//       final stem = p.basenameWithoutExtension(srcPath);
//       final ext  = p.extension(srcPath);
//       destPath   = p.join(
//         selectedDir,
//         '${stem}_${DateTime.now().millisecondsSinceEpoch}$ext',
//       );
//     }

//     // Copie binaire
//     final Uint8List bytes = await srcFile.readAsBytes();
//     await File(destPath).writeAsBytes(bytes, flush: true);

//     if (!await File(destPath).exists()) {
//       throw Exception('[ExportFichier] Fichier non créé : $destPath');
//     }
//     debugPrint('✅ Export fichier → $destPath');
//     return true;
//   }
// }

// // ════════════════════════════════════════════════════════════
// // ADD FICHIER SOUS-GROUPE — LOCAL ONLY
// // ════════════════════════════════════════════════════════════
// class FichierSousGroupeAddSqfliteImpl implements FichierGroupeRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   Future<bool> addFichier({
//     required int    idSousGroupe,
//     required String sourcePath,
//     required String titre,
//     String description = '',
//     String session     = '',
//   }) async {
//     try {
//       if (sourcePath.isEmpty) {
//         throw Exception('[AddFichier] Chemin source vide.');
//       }
//       if (titre.trim().isEmpty) {
//         throw Exception('[AddFichier] Titre vide.');
//       }

//       final db     = await SgcpDatabase.instance.database;
//       final sgRows = await db.query(
//         'sous_groupes',
//         where:     'id = ?',
//         whereArgs: [idSousGroupe],
//         limit:     1,
//       );
//       if (sgRows.isEmpty) {
//         throw Exception('[AddFichier] Sous-groupe $idSousGroupe introuvable.');
//       }

//       final folder  = sgRows.first['folder'] as String? ?? '';
//       if (folder.isEmpty) {
//         throw Exception('[AddFichier] Dossier du sous-groupe vide.');
//       }

//       final destDir = Directory(folder);
//       if (!await destDir.exists()) await destDir.create(recursive: true);

//       final srcFile = File(sourcePath);
//       if (!await srcFile.exists()) {
//         throw Exception('[AddFichier] Fichier source introuvable : $sourcePath');
//       }

//       final ext      = p.extension(sourcePath);
//       final destPath = p.join(folder, '${DateTime.now().millisecondsSinceEpoch}$ext');

//       final Uint8List bytes = await srcFile.readAsBytes();
//       await File(destPath).writeAsBytes(bytes, flush: true);

//       final id = await _db.insertFichierGroupe({
//         'titre':          titre,
//         'session':        session.isNotEmpty ? session : _currentSession(),
//         'path':           destPath,
//         'description':    description,
//         'is_like':        0,
//         'id_sous_groupe': idSousGroupe,
//       });

//       if (id <= 0) {
//         throw Exception('[AddFichier] Insertion SQLite échouée.');
//       }
//       return true;
//     } catch (e) {
//       debugPrint('FichierSousGroupeAddSqfliteImpl.addFichier error: $e');
//       rethrow;
//     }
//   }

//   @override
//   Future<bool> updateFichier(FileEntite fe) async {
//     try {
//       final rows = await _db.update(
//         'fichiers_groupes',
//         {
//           'titre':       fe.getTitre(),
//           'description': fe.getDescription(),
//           'session':     fe.getSection(),
//         },
//         'id = ?',
//         [fe.getId()],
//       );
//       return rows > 0;
//     } catch (e) {
//       debugPrint('FichierSousGroupeAddSqfliteImpl.updateFichier error: $e');
//       return false;
//     }
//   }

//   @override
//   Future<bool> deleteFichier(int id) async {
//     try {
//       // Récupérer le chemin avant suppression
//       final rows = await _db.rawQuery(
//         'SELECT path FROM fichiers_groupes WHERE id = ?',
//         [id],
//       );
//       if (rows.isNotEmpty) {
//         final path = rows.first['path'] as String? ?? '';
//         if (path.isNotEmpty) {
//           final f = File(path);
//           if (await f.exists()) await f.delete();
//         }
//       }
//       final deleted = await _db.deleteFichierGroupe(id);
//       return deleted > 0;
//     } catch (e) {
//       debugPrint('FichierSousGroupeAddSqfliteImpl.deleteFichier error: $e');
//       return false;
//     }
//   }

//   String _currentSession() {
//     final now = DateTime.now();
//     return '${now.year}/${now.year + 1}';
//   }
// }
