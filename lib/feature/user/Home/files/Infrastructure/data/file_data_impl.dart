// ============================================================
// file_impl.dart — SGCP v5
// Corrections :
//   1. LikeDeLikeImpl : persistance correcte par ID (plus par path)
//      et mise à jour de l'entité + BDD dans le bon ordre
//   2. FileUpdateImpl : vraie persistance SQLite
//   3. FileDeleteImpl : suppression physique + BDD
//   4. ExportFileImpl → délégué à FichierExportSqfliteImpl
// ============================================================

import 'dart:io';
import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;

import 'package:sgcp/core/data/sgcp_database_local.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Home/files/Domain/repositories/file_repositories.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/groupe/Infrastructure/data/groupe_impl.dart'
    show FichierExportSqfliteImpl;

enum _FileSource { groupe, examen, enseignement }

// ════════════════════════════════════════════════════════════
// FAVORIS
// ════════════════════════════════════════════════════════════
class FileGetAllLikeImple implements FileLikeRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<List<FileEntite>> getAllFileForLike() async {
    final db     = await _db.database;
    final result = <FileEntite>[];

    // fichiers_groupes (is_like = 1)
    final groupeRows = await db.rawQuery('''
      SELECT fg.id, fg.titre, fg.session, fg.path, fg.description, fg.is_like,
             '' AS path_online
      FROM fichiers_groupes fg
      WHERE fg.is_like = 1
    ''');
    for (final row in groupeRows) {
      result.add(_rowToFileEntite(row));
    }
    return result;
  }

  FileEntite _rowToFileEntite(Map<String, dynamic> row) => FileEntite(
    id:          row['id']          as int?    ?? 0,
    titre:       row['titre']       as String? ?? 'Sans titre',
    path:        row['path']        as String? ?? '',
    pathOnline:  row['path_online'] as String? ?? '',
    section:     row['session']     as String? ?? '',
    description: row['description'] as String? ?? '',
    isLike:      (row['is_like']    as int?    ?? 0) == 1,
  );
}

// ════════════════════════════════════════════════════════════
// RÉCENTS
// ════════════════════════════════════════════════════════════
class FileGetAllRecentImpl implements FileGetAllRecentRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  static Future<void> markAsRecent(String fileId, String source) async {
    final db = await SgcpDatabase.instance.database;
    await _ensureRecentTable(db);
    await db.insert(
      'recents_fichiers',
      {
        'file_id':   fileId,
        'source':    source,
        'opened_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
    await db.execute('''
      DELETE FROM recents_fichiers
      WHERE file_id NOT IN (
        SELECT file_id FROM recents_fichiers ORDER BY opened_at DESC LIMIT 50
      )
    ''');
  }

  @override
  Future<List<FileEntite>> getAllRecent() async {
    final db = await _db.database;
    await _ensureRecentTable(db);

    final rows = await db.rawQuery('''
      SELECT r.file_id, r.source, r.opened_at,
        COALESCE(fg.titre, fe.titre, fi.titre, 'Sans titre') AS titre,
        COALESCE(fg.path,  fe.path,  fi.path,  '')           AS path,
        COALESCE(fg.session, fe.annee, fi.session, '')        AS session,
        COALESCE(fg.description, fi.description, '')          AS description,
        COALESCE(fe.path_online, fi.path_online, '')          AS path_online,
        COALESCE(fg.is_like, 0)                               AS is_like
      FROM recents_fichiers r
      LEFT JOIN fichiers_groupes      fg ON r.source = 'groupe'       AND CAST(fg.id AS TEXT) = r.file_id
      LEFT JOIN fichiers_examens      fe ON r.source = 'examen'       AND fe.id = r.file_id
      LEFT JOIN fichiers_enseignement fi ON r.source = 'enseignement' AND fi.id = r.file_id
      ORDER BY r.opened_at DESC
      LIMIT 50
    ''');

    return rows.map((row) => FileEntite(
      id:          0,
      titre:       row['titre']       as String? ?? '',
      path:        row['path']        as String? ?? '',
      pathOnline:  row['path_online'] as String? ?? '',
      section:     row['session']     as String? ?? '',
      description: row['description'] as String? ?? '',
      isLike:      (row['is_like']    as int?    ?? 0) == 1,
    )).toList();
  }

  static Future<void> _ensureRecentTable(dynamic db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS recents_fichiers (
        file_id   TEXT NOT NULL,
        source    TEXT NOT NULL,
        opened_at TEXT NOT NULL,
        PRIMARY KEY (file_id, source)
      )
    ''');
  }
}

// ════════════════════════════════════════════════════════════
// GET ALL — fichiers selon la catégorie
// ════════════════════════════════════════════════════════════
class FileGetAllImplemete implements GetAllFile {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<List<FileEntite>> getAllFileForSousGroupe(GroupesEntiter ge) async {
    final db   = await _db.database;
    final rows = await db.rawQuery('''
      SELECT id, titre, session, path, description, is_like, '' AS path_online
      FROM fichiers_groupes
      WHERE id_sous_groupe = ?
      ORDER BY rowid DESC
    ''', [ge.getId()]);
    return rows.map(_groupeRowToFile).toList();
  }

  @override
  Future<List<FileEntite>> getAllFileForCours(Cours cour) async {
    final db   = await _db.database;
    final rows = await db.rawQuery('''
      SELECT fi.id, fi.titre, fi.session, fi.path, fi.description,
             fi.path_online, 0 AS is_like
      FROM fichiers_enseignement fi
      INNER JOIN chapitres c ON fi.id_chapitre = c.id
      WHERE c.id_cours = ?
      ORDER BY c.ordre ASC, fi.rowid ASC
    ''', [cour.getId()]);
    return rows.map(_enseignementRowToFile).toList();
  }

  @override
  Future<List<FileEntite>> getAllFileForExamens(ExamensEntiter exam) async {
    final db   = await _db.database;
    final rows = await db.rawQuery('''
      SELECT id, titre, annee AS session, path, '' AS description,
             path_online, 0 AS is_like
      FROM fichiers_examens
      WHERE id_examen = ?
      ORDER BY rowid ASC
    ''', [exam.getId()]);
    return rows.map(_examenRowToFile).toList();
  }

  FileEntite _groupeRowToFile(Map<String, dynamic> r) => FileEntite(
    id:          r['id']          as int?    ?? 0,
    titre:       r['titre']       as String? ?? 'Sans titre',
    path:        r['path']        as String? ?? '',
    pathOnline:  '',
    section:     r['session']     as String? ?? '',
    description: r['description'] as String? ?? '',
    isLike:      (r['is_like']    as int?    ?? 0) == 1,
  );

  FileEntite _enseignementRowToFile(Map<String, dynamic> r) => FileEntite(
    id:          0,
    titre:       r['titre']       as String? ?? 'Sans titre',
    path:        r['path']        as String? ?? '',
    pathOnline:  r['path_online'] as String? ?? '',
    section:     r['session']     as String? ?? '',
    description: r['description'] as String? ?? '',
    isLike:      false,
  );

  FileEntite _examenRowToFile(Map<String, dynamic> r) => FileEntite(
    id:          0,
    titre:       r['titre']       as String? ?? 'Sans titre',
    path:        r['path']        as String? ?? '',
    pathOnline:  r['path_online'] as String? ?? '',
    section:     r['session']     as String? ?? '',
    description: r['description'] as String? ?? '',
    isLike:      false,
  );
}

// ════════════════════════════════════════════════════════════
// OPEN FILE — marque comme récent
// ════════════════════════════════════════════════════════════
class OpenFileImpl implements OpenFileRepositories {
  @override
  void openFile(FileEntite fe) {
    FileGetAllRecentImpl.markAsRecent(
      fe.getId().toString(),
      _detectSource(fe),
    );
    OpenFilex.open(fe.getPath());
  }

  String _detectSource(FileEntite fe) {
    final path = fe.getPath().toLowerCase();
    if (path.contains('/groupes/')) return 'groupe';
    if (path.contains('/cc/') ||
        path.contains('/sn/') ||
        path.contains('/sr/')) return 'examen';
    return 'enseignement';
  }
}

// ════════════════════════════════════════════════════════════
// LIKE / DÉLIKE — persistant par ID (corrigé)
// ════════════════════════════════════════════════════════════
class LikeDeLikeImpl implements LikeDeLikeRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  /// Appelé quand le fichier est DÉJÀ liké → on le délike (is_like = 0)
  @override
  Future<void> popLike(FileEntite file) async {
    await _setLike(file, value: 0);
  }

  /// Appelé quand le fichier N'EST PAS liké → on le like (is_like = 1)
  @override
  Future<void> pushListLike(FileEntite file) async {
    await _setLike(file, value: 1);
  }

  Future<void> _setLike(FileEntite file, {required int value}) async {
    final db = await _db.database;
    final id = file.getId();

    if (id > 0) {
      // Mise à jour par ID — fiable même si le chemin change
      await db.update(
        'fichiers_groupes',
        {'is_like': value},
        where:     'id = ?',
        whereArgs: [id],
      );
    } else {
      // Fallback par chemin (fichiers_enseignement / fichiers_examens sans id entier)
      final path = file.getPath();
      try {
        await db.execute(
          'UPDATE fichiers_enseignement SET is_like = ? WHERE path = ?',
          [value, path],
        );
      } catch (_) {}
      try {
        await db.execute(
          'UPDATE fichiers_examens SET is_like = ? WHERE path = ?',
          [value, path],
        );
      } catch (_) {}
    }
  }
}

// ════════════════════════════════════════════════════════════
// UPDATE FICHIER — persistant SQLite
// ════════════════════════════════════════════════════════════
class FileUpdateImpl implements FileUpdateRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<bool> update(FileEntite fe) async {
    try {
      final db  = await _db.database;
      final id  = fe.getId();
      if (id > 0) {
        final rows = await db.update(
          'fichiers_groupes',
          {
            'titre':       fe.getTitre(),
            'description': fe.getDescription(),
            'session':     fe.getSection(),
          },
          where:     'id = ?',
          whereArgs: [id],
        );
        return rows > 0;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

// ════════════════════════════════════════════════════════════
// DELETE FICHIER — physique + BDD
// ════════════════════════════════════════════════════════════
class FileDeleteImpl implements FileDeleteRepositories {
  final SgcpDatabase _db = SgcpDatabase.instance;

  @override
  Future<bool> deleteFile(FileEntite fe) async {
    try {
      final db  = await _db.database;
      final id  = fe.getId();

      if (id > 0) {
        // Récupérer le chemin avant suppression
        final rows = await db.query(
          'fichiers_groupes',
          columns:   ['path'],
          where:     'id = ?',
          whereArgs: [id],
          limit:     1,
        );
        if (rows.isNotEmpty) {
          final path = rows.first['path'] as String? ?? '';
          if (path.isNotEmpty) {
            final f = File(path);
            if (await f.exists()) await f.delete();
          }
        }
        await db.delete('fichiers_groupes', where: 'id = ?', whereArgs: [id]);
      } else {
        // Suppression par chemin
        await db.delete(
          'fichiers_groupes',
          where:     'path = ?',
          whereArgs: [fe.getPath()],
        );
        final f = File(fe.getPath());
        if (await f.exists()) await f.delete();
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}

// ════════════════════════════════════════════════════════════
// EXPORT FICHIER — délégué à FichierExportSqfliteImpl
// ════════════════════════════════════════════════════════════
class ExporrtFileImpl implements ExportFileRepositories {
  final FichierExportSqfliteImpl _impl = FichierExportSqfliteImpl();

  @override
  Future<bool> exportFile(FileEntite fe) => _impl.exporterFichier(fe);
}

// ════════════════════════════════════════════════════════════
// GET ALL (attributs génériques — stub)
// ════════════════════════════════════════════════════════════
class FileGetAllImpl implements FileGetAllForAttributsRepositories {
  @override
  Future<List<FileEntite>> getFileforAttributs(dynamic attrinuts) async => [];
}


class FileAddImpl implements FileAddRepositories {
  @override
  Future<bool> addFile(List<String> fe) async => true;
}




























// // ============================================================
// // file_impl.dart — SGCP v4
// // Implémentations réelles depuis SQLite pour :
// //   - Favoris : recherche dans fichiers_groupes + fichiers_examens + fichiers_enseignement
// //   - Récents : derniers fichiers consultés (table recents_fichiers)
// //   - GetAllFile : fichiers liés à un SousGroupe / Cours / Examen
// // ============================================================

// import 'dart:io';
// import 'package:open_filex/open_filex.dart';
// import 'package:sgcp/core/data/sgcp_database_local.dart';
// import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
// import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/examens_Entiter.dart';
// import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';
// import 'package:sgcp/feature/user/Home/files/Domain/repositories/file_repositories.dart';
// import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';

// // Import manquant pour ConflictAlgorithm dans la méthode statique
// // import 'package:sqflite/sqflite.dart' as sqflite_ConflictAlgorithm show ConflictAlgorithm ;

// import 'package:sqflite/sqflite.dart' as sqflite;
// // ── Constante source ──────────────────────────────────────
// enum _FileSource { groupe, examen, enseignement }

// // ============================================================
// // FAVORIS — cherche dans les 3 tables (is_like = 1 ou status like)
// // ============================================================
// class FileGetAllLikeImple implements FileLikeRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   Future<List<FileEntite>> getAllFileForLike() async {
//     final db = await _db.database;
//     final result = <FileEntite>[];

//     // 1. fichiers_groupes (is_like = 1)
//     final groupeRows = await db.rawQuery('''
//       SELECT fg.id, fg.titre, fg.session, fg.path, fg.description, fg.is_like,
//              '' AS path_online
//       FROM fichiers_groupes fg
//       WHERE fg.is_like = 1
//     ''');
//     for (final row in groupeRows) {
//       result.add(_rowToFileEntite(row, _FileSource.groupe));
//     }

//     // 2. fichiers_examens (pas de champ is_like → on expose status = 1 comme favori
//     //    pour l'instant. Si tu ajoutes is_like à la table, adapte ici.)
//     // TODO: ajouter colonne is_like à fichiers_examens si besoin
//     // final examenRows = await db.rawQuery('''
//     //   SELECT id, titre, path, path_online, annee AS session, '' AS description, 0 AS is_like
//     //   FROM fichiers_examens WHERE is_like = 1
//     // ''');

//     // 3. fichiers_enseignement (même remarque)
//     // TODO: ajouter colonne is_like à fichiers_enseignement si besoin

//     return result;
//   }

//   FileEntite _rowToFileEntite(Map<String, dynamic> row, _FileSource src) {
//     return FileEntite(
//       id:          row['id'] as int? ?? 0,
//       titre:       row['titre'] as String? ?? 'Sans titre',
//       path:        row['path'] as String? ?? '',
//       pathOnline:  row['path_online'] as String? ?? '',
//       section:     row['session'] as String? ?? '',
//       description: row['description'] as String? ?? '',
//       isLike:      (row['is_like'] as int? ?? 0) == 1,
//     );
//   }
// }

// // ============================================================
// // RÉCENTS
// // Stratégie : table recents_fichiers (id TEXT, source TEXT, opened_at TEXT)
// // Si la table n'existe pas encore, on fait une migration auto.
// // ============================================================
// class FileGetAllRecentImpl implements FileGetAllRecentRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   /// Enregistre l'ouverture d'un fichier (à appeler depuis OpenFileImpl).
//   static Future<void> markAsRecent(String fileId, String source) async {
//     final db = await SgcpDatabase.instance.database;
//     await _ensureRecentTable(db);
//     await db.insert(
//       'recents_fichiers',
//       {
//         'file_id':   fileId,
//         'source':    source,
//         'opened_at': DateTime.now().toIso8601String(),
//       },
//       // Si déjà présent, on met à jour la date
//       conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
//     );
//     // Garder seulement les 50 plus récents
//     await db.execute('''
//       DELETE FROM recents_fichiers
//       WHERE file_id NOT IN (
//         SELECT file_id FROM recents_fichiers ORDER BY opened_at DESC LIMIT 50
//       )
//     ''');
//   }

//   @override
//   Future<List<FileEntite>> getAllRecent() async {
//     final db = await _db.database;
//     await _ensureRecentTable(db);

//     // Jointure selon la source
//     final rows = await db.rawQuery('''
//       SELECT r.file_id, r.source, r.opened_at,
//         COALESCE(fg.titre, fe.titre, fi.titre, 'Sans titre') AS titre,
//         COALESCE(fg.path,  fe.path,  fi.path,  '')           AS path,
//         COALESCE(fg.session, fe.annee, fi.session, '')        AS session,
//         COALESCE(fg.description, fi.description, '')          AS description,
//         COALESCE(fe.path_online, fi.path_online, '')          AS path_online,
//         COALESCE(fg.is_like, 0)                               AS is_like
//       FROM recents_fichiers r
//       LEFT JOIN fichiers_groupes      fg ON r.source = 'groupe'       AND CAST(fg.id AS TEXT) = r.file_id
//       LEFT JOIN fichiers_examens      fe ON r.source = 'examen'       AND fe.id = r.file_id
//       LEFT JOIN fichiers_enseignement fi ON r.source = 'enseignement' AND fi.id = r.file_id
//       ORDER BY r.opened_at DESC
//       LIMIT 50
//     ''');

//     return rows.map((row) => FileEntite(
//       id:          0,
//       titre:       row['titre'] as String? ?? '',
//       path:        row['path']  as String? ?? '',
//       pathOnline:  row['path_online'] as String? ?? '',
//       section:     row['session'] as String? ?? '',
//       description: row['description'] as String? ?? '',
//       isLike:      (row['is_like'] as int? ?? 0) == 1,
//     )).toList();
//   }

//   static Future<void> _ensureRecentTable(dynamic db) async {
//     await db.execute('''
//       CREATE TABLE IF NOT EXISTS recents_fichiers (
//         file_id   TEXT NOT NULL,
//         source    TEXT NOT NULL,
//         opened_at TEXT NOT NULL,
//         PRIMARY KEY (file_id, source)
//       )
//     ''');
//   }
// }


// // ============================================================
// // GET ALL — fichiers selon la catégorie (SQLite réel)
// // ============================================================
// class FileGetAllImplemete implements GetAllFile {

//   final SgcpDatabase _db = SgcpDatabase.instance;

//   // ── Fichiers d'un sous-groupe (via GroupesEntiter qui = sous-groupe ici)
//   @override
//   Future<List<FileEntite>> getAllFileForSousGroupe(GroupesEntiter ge) async {
//     final db = await _db.database;
//     // ge.getId() est l'id du sous-groupe
//     final rows = await db.rawQuery('''
//       SELECT id, titre, session, path, description, is_like, '' AS path_online
//       FROM fichiers_groupes
//       WHERE id_sous_groupe = ?
//       ORDER BY rowid DESC
//     ''', [ge.getId()]);
//     return rows.map(_groupeRowToFile).toList();
//   }

//   // ── Fichiers d'un cours (fichiers_enseignement via chapitres)
//   @override
//   Future<List<FileEntite>> getAllFileForCours(Cours cour) async {
//     final db = await _db.database;
//     final rows = await db.rawQuery('''
//       SELECT fi.id, fi.titre, fi.session, fi.path, fi.description,
//              fi.path_online, 0 AS is_like
//       FROM fichiers_enseignement fi
//       INNER JOIN chapitres c ON fi.id_chapitre = c.id
//       WHERE c.id_cours = ?
//       ORDER BY c.ordre ASC, fi.rowid ASC
//     ''', [cour.getId()]);
//     return rows.map(_enseignementRowToFile).toList();
//   }

//   // ── Fichiers d'un examen
//   @override
//   Future<List<FileEntite>> getAllFileForExamens(ExamensEntiter exam) async {
//     final db = await _db.database;
//     final rows = await db.rawQuery('''
//       SELECT id, titre, annee AS session, path, '' AS description,
//              path_online, 0 AS is_like
//       FROM fichiers_examens
//       WHERE id_examen = ?
//       ORDER BY rowid ASC
//     ''', [exam.getId()]);
//     return rows.map(_examenRowToFile).toList();
//   }

//   // ── Helpers ───────────────────────────────────────────────
//   FileEntite _groupeRowToFile(Map<String, dynamic> r) => FileEntite(
//     id:          r['id'] as int? ?? 0,
//     titre:       r['titre'] as String? ?? 'Sans titre',
//     path:        r['path'] as String? ?? '',
//     pathOnline:  '',
//     section:     r['session'] as String? ?? '',
//     description: r['description'] as String? ?? '',
//     isLike:      (r['is_like'] as int? ?? 0) == 1,
//   );

//   FileEntite _enseignementRowToFile(Map<String, dynamic> r) => FileEntite(
//     id:          0,
//     titre:       r['titre'] as String? ?? 'Sans titre',
//     path:        r['path'] as String? ?? '',
//     pathOnline:  r['path_online'] as String? ?? '',
//     section:     r['session'] as String? ?? '',
//     description: r['description'] as String? ?? '',
//     isLike:      false,
//   );

//   FileEntite _examenRowToFile(Map<String, dynamic> r) => FileEntite(
//     id:          0,
//     titre:       r['titre'] as String? ?? 'Sans titre',
//     path:        r['path'] as String? ?? '',
//     pathOnline:  r['path_online'] as String? ?? '',
//     section:     r['session'] as String? ?? '',
//     description: r['description'] as String? ?? '',
//     isLike:      false,
//   );
// }

// // ============================================================
// // OPEN FILE — marque comme récent automatiquement
// // ============================================================
// class OpenFileImpl implements OpenFileRepositories {
//   @override
//   void openFile(FileEntite fe) {
//     // Marquer comme récent de façon asynchrone (fire-and-forget)
//     FileGetAllRecentImpl.markAsRecent(
//       fe.getId().toString(),
//       _detectSource(fe),
//     );
//     OpenFilex.open(fe.getPath());
//   }

//   String _detectSource(FileEntite fe) {
//     // Heuristique sur le chemin pour déterminer la source
//     final path = fe.getPath().toLowerCase();
//     if (path.contains('/groupes/')) return 'groupe';
//     if (path.contains('/cc/') || path.contains('/sn/') || path.contains('/sr/')) return 'examen';
//     return 'enseignement';
//   }
// }

// // ============================================================
// // LIKE / DÉLIKE — persistant dans SQLite
// // ============================================================
// class LikeDeLikeImpl implements LikeDeLikeRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   Future<void> popLike(FileEntite file) async {
//     await _toggleLike(file, value: 0);
//   }

//   @override
//   Future<void> pushListLike(FileEntite file) async {
//     await _toggleLike(file, value: 1);
//   }

//   Future<void> _toggleLike(FileEntite file, {required int value}) async {
//     final db   = await _db.database;
//     final path = file.getPath();

//     // fichiers_groupes (ont un champ is_like)
//     final updated = await db.update(
//       'fichiers_groupes',
//       {'is_like': value},
//       where: 'path = ?',
//       whereArgs: [path],
//     );

//     // Si aucune ligne mise à jour, essayer fichiers_enseignement / fichiers_examens
//     // (nécessite d'ajouter la colonne is_like — migration à prévoir)
//     if (updated == 0) {
//       // Tentative silencieuse — ne pas crasher si la colonne n'existe pas encore
//       try {
//         await db.execute(
//           'UPDATE fichiers_enseignement SET is_like = ? WHERE path = ?',
//           [value, path],
//         );
//       } catch (_) {}
//       try {
//         await db.execute(
//           'UPDATE fichiers_examens SET is_like = ? WHERE path = ?',
//           [value, path],
//         );
//       } catch (_) {}
//     }
//   }
// }

// // ============================================================
// // AUTRES IMPLÉMENTATIONS (update, delete, export, add)
// // ============================================================
// class FileUpdateImpl implements FileUpdateRepositories {
//   @override
//   Future<bool> update(FileEntite fe) async => true;
// }

// class FileAddImpl implements FileAddRepositories {
//   @override
//   Future<bool> addFile(List<String> fe) async => true;
// }

// class FileDeleteImpl implements FileDeleteRepositories {
//   final SgcpDatabase _db = SgcpDatabase.instance;

//   @override
//   Future<bool> deleteFile(FileEntite fe) async {
//     try {
//       final db = await _db.database;
//       // Supprimer de fichiers_groupes si présent
//       await db.delete('fichiers_groupes', where: 'path = ?', whereArgs: [fe.getPath()]);
//       // Supprimer le fichier physique si local
//       final f = File(fe.getPath());
//       if (await f.exists()) await f.delete();
//       return true;
//     } catch (_) {
//       return false;
//     }
//   }
// }

// class ExporrtFileImpl implements ExportFileRepositories {
//   @override
//   Future<bool> exportFile(FileEntite fe) async => true;
// }

// class FileGetAllImpl implements FileGetAllForAttributsRepositories {
//   @override
//   Future<List<FileEntite>> getFileforAttributs(dynamic attrinuts) async => [];
// }
