// ============================================================
// sgcp_database.dart — v3 FINAL
// Corrections :
//   1. Table universites : colonnes supplémentaires (campus_principal, etc.)
//      → supprimées du schéma SQLite (on ne stocke que l'essentiel)
//      Le LoadingService passe TOUTES les colonnes Firestore telles quelles,
//      mais SQLite n'accepte que les colonnes déclarées.
//      Solution : upsertUniversite filtre les colonnes connues.
//   2. groupes : pas de FOREIGN KEY sur id_user
//   3. Version incrémentée à 3 avec migration propre
//   4. upsertUniversite, upsertFaculte, etc. utilisent des maps filtrées
//      pour n'insérer QUE les colonnes qui existent dans le schéma.
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SgcpDatabase {
  static final SgcpDatabase instance = SgcpDatabase._init();
  static Database? _database;
  SgcpDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sgcp.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  // ============================================================
  // MIGRATIONS
  // ============================================================
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE ues     ADD COLUMN folder_local TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE cours   ADD COLUMN folder_local TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE examens ADD COLUMN folder_local TEXT');
      } catch (_) {}
    }
    if (oldVersion < 3) {
      // Nouvelles colonnes sur ues
      try {
        await db.execute('ALTER TABLE ues ADD COLUMN local_image_path TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE ues ADD COLUMN last_updated_at TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE ues ADD COLUMN folder_path TEXT');
      } catch (_) {}
      // Supprimer la FK id_user sur groupes (SQLite ne supporte pas DROP CONSTRAINT)
      // On recrée la table sans FK
      try {
        await db.execute('ALTER TABLE groupes RENAME TO groupes_old');
        await db.execute('''
          CREATE TABLE groupes (
            id                 INTEGER PRIMARY KEY AUTOINCREMENT,
            titre              TEXT NOT NULL,
            description        TEXT,
            image              TEXT,
            path               TEXT,
            number_sous_groupe INTEGER NOT NULL DEFAULT 0,
            id_user            TEXT NOT NULL,
            created_at         TEXT NOT NULL DEFAULT ""
          )
        ''');
        await db.execute('''
          INSERT INTO groupes (id, titre, description, image, path, number_sous_groupe, id_user, created_at)
          SELECT id, titre, description, image, path, number_sous_groupe, id_user, created_at
          FROM groupes_old
        ''');
        await db.execute('DROP TABLE groupes_old');
      } catch (_) {}
    }
  }

  // ============================================================
  // CRÉATION DES TABLES (installation fraîche)
  // ============================================================
  Future<void> _createTables(Database db, int version) async {
    final b = db.batch();

    b.execute('''CREATE TABLE universites (
      id          TEXT PRIMARY KEY,
      nom         TEXT NOT NULL,
      description TEXT,
      code        TEXT
    )''');

    b.execute('''CREATE TABLE facultes (
      id            TEXT PRIMARY KEY,
      nom_faculte   TEXT NOT NULL,
      description   TEXT,
      code          TEXT,
      id_universite TEXT NOT NULL,
      FOREIGN KEY (id_universite) REFERENCES universites(id)
    )''');

    b.execute('''CREATE TABLE departements (
      id              TEXT PRIMARY KEY,
      nom_departement TEXT NOT NULL,
      description     TEXT,
      code            TEXT,
      id_faculte      TEXT NOT NULL,
      id_enseignant   TEXT,
      FOREIGN KEY (id_faculte) REFERENCES facultes(id)
    )''');

    b.execute('''CREATE TABLE filieres (
      id             TEXT PRIMARY KEY,
      nom_filiere    TEXT NOT NULL,
      description    TEXT,
      code           TEXT,
      id_enseignant  TEXT,
      id_departement TEXT NOT NULL,
      FOREIGN KEY (id_departement) REFERENCES departements(id)
    )''');

    b.execute('''CREATE TABLE cycles (
      id         TEXT PRIMARY KEY,
      libelle    TEXT NOT NULL,
      code       TEXT,
      id_filiere TEXT NOT NULL,
      FOREIGN KEY (id_filiere) REFERENCES filieres(id)
    )''');

    b.execute('''CREATE TABLE niveaux (
      id       TEXT PRIMARY KEY,
      libelle  TEXT NOT NULL,
      code     TEXT,
      id_cycle TEXT NOT NULL,
      FOREIGN KEY (id_cycle) REFERENCES cycles(id)
    )''');

    b.execute('''CREATE TABLE semestres (
      id        TEXT PRIMARY KEY,
      libelle   TEXT NOT NULL,
      code      TEXT,
      id_niveau TEXT NOT NULL,
      FOREIGN KEY (id_niveau) REFERENCES niveaux(id)
    )''');

    b.execute('''CREATE TABLE modules (
      id            TEXT PRIMARY KEY,
      libelle       TEXT NOT NULL,
      nombre_credit INTEGER NOT NULL DEFAULT 0
    )''');

    b.execute('''CREATE TABLE ues (
      id                  TEXT PRIMARY KEY,
      code_ue             TEXT NOT NULL UNIQUE,
      nom_ue              TEXT NOT NULL,
      semestre            TEXT,
      description         TEXT,
      online_image_path   TEXT,
      local_image_path    TEXT,
      folder_path_online  TEXT,
      folder_path         TEXT,
      folder_local        TEXT,
      last_updated_at     TEXT,
      id_module           TEXT,
      id_semestre         TEXT,
      FOREIGN KEY (id_module)   REFERENCES modules(id),
      FOREIGN KEY (id_semestre) REFERENCES semestres(id)
    )''');

    b.execute('''CREATE TABLE users (
      id           TEXT PRIMARY KEY,
      nom          TEXT NOT NULL,
      prenom       TEXT NOT NULL,
      email        TEXT NOT NULL UNIQUE,
      password     TEXT NOT NULL,
      device_id    TEXT,
      online_photo TEXT,
      local_photo  TEXT,
      role         TEXT NOT NULL
    )''');

    b.execute('''CREATE TABLE enseignants (
      id          TEXT PRIMARY KEY,
      matricule   TEXT NOT NULL UNIQUE,
      numero_tel  TEXT,
      specialiter TEXT,
      status      INTEGER NOT NULL DEFAULT 1,
      id_user     TEXT NOT NULL UNIQUE,
      FOREIGN KEY (id_user) REFERENCES users(id)
    )''');

    b.execute('''CREATE TABLE etudiants (
      id        TEXT PRIMARY KEY,
      matricule TEXT NOT NULL UNIQUE,
      id_user   TEXT NOT NULL UNIQUE,
      FOREIGN KEY (id_user) REFERENCES users(id)
    )''');

    b.execute('''CREATE TABLE enregistrements (
      id          INTEGER PRIMARY KEY AUTOINCREMENT,
      id_etudiant TEXT NOT NULL,
      id_niveau   TEXT NOT NULL,
      annee       TEXT NOT NULL,
      FOREIGN KEY (id_etudiant) REFERENCES etudiants(id),
      FOREIGN KEY (id_niveau)   REFERENCES niveaux(id)
    )''');

    b.execute('''CREATE TABLE cours (
      id                  TEXT PRIMARY KEY,
      description         TEXT,
      online_image_path   TEXT,
      local_image_path    TEXT,
      annee               TEXT NOT NULL,
      status              TEXT NOT NULL DEFAULT "non certifier",
      etat                TEXT NOT NULL DEFAULT "en cour",
      code_ue             TEXT NOT NULL,
      id_enseignant       TEXT NOT NULL,
      folder_path         TEXT,
      folder_path_online  TEXT,
      folder_local        TEXT,
      date                TEXT,
      UNIQUE (annee, code_ue, id_enseignant),
      FOREIGN KEY (code_ue)       REFERENCES ues(code_ue),
      FOREIGN KEY (id_enseignant) REFERENCES enseignants(id)
    )''');

    b.execute('''CREATE TABLE chapitres (
      id       TEXT PRIMARY KEY,
      titre    TEXT NOT NULL,
      ordre    INTEGER NOT NULL DEFAULT 0,
      id_cours TEXT NOT NULL,
      FOREIGN KEY (id_cours) REFERENCES cours(id)
    )''');

    b.execute('''CREATE TABLE fichiers_enseignement (
      id            TEXT PRIMARY KEY,
      titre         TEXT,
      session       TEXT,
      path          TEXT,
      path_online   TEXT,
      description   TEXT,
      status        INTEGER NOT NULL DEFAULT 1,
      id_chapitre   TEXT NOT NULL,
      id_enseignant TEXT NOT NULL,
      FOREIGN KEY (id_chapitre) REFERENCES chapitres(id)
    )''');

    b.execute('''CREATE TABLE presences (
      id          INTEGER PRIMARY KEY AUTOINCREMENT,
      id_etudiant TEXT NOT NULL,
      id_cours    TEXT NOT NULL,
      date        TEXT NOT NULL,
      FOREIGN KEY (id_etudiant) REFERENCES etudiants(id),
      FOREIGN KEY (id_cours)    REFERENCES cours(id)
    )''');

    b.execute('''CREATE TABLE examens (
      id                  TEXT PRIMARY KEY,
      titre               TEXT NOT NULL,
      folder_path         TEXT,
      folder_path_online  TEXT,
      folder_local        TEXT,
      type_examen         TEXT NOT NULL,
      code_ue             TEXT NOT NULL,
      id_enseignant       TEXT NOT NULL,
      annee               TEXT,
      description         TEXT,
      FOREIGN KEY (code_ue)       REFERENCES ues(code_ue),
      FOREIGN KEY (id_enseignant) REFERENCES enseignants(id)
    )''');

    b.execute('''CREATE TABLE fichiers_examens (
      id           TEXT PRIMARY KEY,
      titre        TEXT,
      status       INTEGER NOT NULL DEFAULT 1,
      type_fichier TEXT,
      annee        TEXT,
      path         TEXT,
      path_online  TEXT,
      id_examen    TEXT NOT NULL,
      FOREIGN KEY (id_examen) REFERENCES examens(id)
    )''');

    // ⚠️ PAS de FOREIGN KEY sur id_user : vient de Firebase Auth
    b.execute('''CREATE TABLE groupes (
      id                 INTEGER PRIMARY KEY AUTOINCREMENT,
      titre              TEXT NOT NULL,
      description        TEXT,
      image              TEXT,
      path               TEXT,
      number_sous_groupe INTEGER NOT NULL DEFAULT 0,
      id_user            TEXT NOT NULL,
      created_at         TEXT NOT NULL DEFAULT ""
    )''');

    b.execute('''CREATE TABLE sous_groupes (
      id                 INTEGER PRIMARY KEY AUTOINCREMENT,
      libelle            TEXT NOT NULL,
      image              TEXT,
      folder             TEXT,
      description        TEXT,
      id_groupe          INTEGER NOT NULL,
      FOREIGN KEY (id_groupe) REFERENCES groupes(id)
    )''');

    b.execute('''CREATE TABLE fichiers_groupes (
      id             INTEGER PRIMARY KEY AUTOINCREMENT,
      titre          TEXT NOT NULL,
      session        TEXT,
      path           TEXT,
      description    TEXT,
      is_like        INTEGER NOT NULL DEFAULT 0,
      id_sous_groupe INTEGER NOT NULL,
      FOREIGN KEY (id_sous_groupe) REFERENCES sous_groupes(id)
    )''');

    b.execute('''CREATE TABLE forums (
      id          TEXT PRIMARY KEY,
      titre       TEXT NOT NULL,
      description TEXT,
      id_cours    TEXT NOT NULL,
      id_user     TEXT NOT NULL,
      created_at  TEXT NOT NULL DEFAULT "",
      status      TEXT NOT NULL DEFAULT "ouvert",
      FOREIGN KEY (id_cours) REFERENCES cours(id),
      FOREIGN KEY (id_user)  REFERENCES users(id)
    )''');

    b.execute('''CREATE TABLE messages (
      id         TEXT PRIMARY KEY,
      contenu    TEXT NOT NULL,
      id_user    TEXT NOT NULL,
      id_forum   TEXT NOT NULL,
      id_parent  TEXT,
      created_at TEXT NOT NULL DEFAULT "",
      likes      INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (id_user)   REFERENCES users(id),
      FOREIGN KEY (id_forum)  REFERENCES forums(id),
      FOREIGN KEY (id_parent) REFERENCES messages(id)
    )''');

    b.execute('''CREATE TABLE IF NOT EXISTS recents_fichiers (
      file_id   TEXT NOT NULL,
      source    TEXT NOT NULL,
      opened_at TEXT NOT NULL,
      PRIMARY KEY (file_id, source)
    )''');

    await b.commit();
  }

  // ============================================================
  // COLONNES CONNUES PAR TABLE — pour filtrer les données Firestore
  // Firestore peut envoyer des champs supplémentaires (campus_principal,
  // recteur, etc.) que SQLite ne connaît pas → on filtre.
  // ============================================================
  static const _universitesCols = {'id', 'nom', 'description', 'code'};
  static const _facultesCols = {
    'id',
    'nom_faculte',
    'description',
    'code',
    'id_universite',
  };
  static const _deptCols = {
    'id',
    'nom_departement',
    'description',
    'code',
    'id_faculte',
    'id_enseignant',
  };
  static const _filiereCols = {
    'id',
    'nom_filiere',
    'description',
    'code',
    'id_enseignant',
    'id_departement',
  };
  static const _cycleCols = {'id', 'libelle', 'code', 'id_filiere'};
  static const _niveauCols = {'id', 'libelle', 'code', 'id_cycle'};
  static const _semestreCols = {'id', 'libelle', 'code', 'id_niveau'};
  static const _moduleCols = {'id', 'libelle', 'nombre_credit'};

  /// Garde uniquement les clés présentes dans [allowed].
  Map<String, dynamic> _filter(
    Map<String, dynamic> data,
    Set<String> allowed,
  ) => Map.fromEntries(data.entries.where((e) => allowed.contains(e.key)));

  // ============================================================
  // UPSERT — données filtrées pour éviter "no column named X"
  // ============================================================

  Future<void> upsertUniversite(Map<String, dynamic> data) async {
    final db = await database;
    // Renommer nom_universite → nom si nécessaire
    final mapped = <String, dynamic>{};
    if (data.containsKey('nom_universite'))
      mapped['nom'] = data['nom_universite'];
    mapped.addAll(data);
    await db.insert(
      'universites',
      _filter(mapped, _universitesCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertFaculte(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'facultes',
      _filter(data, _facultesCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertDepartement(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'departements',
      _filter(data, _deptCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertFiliere(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'filieres',
      _filter(data, _filiereCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertCycle(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'cycles',
      _filter(data, _cycleCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertNiveau(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'niveaux',
      _filter(data, _niveauCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertSemestre(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'semestres',
      _filter(data, _semestreCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertModule(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'modules',
      _filter(data, _moduleCols),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertUe(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('ues', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> upsertCours(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'cours',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertChapitre(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'chapitres',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertFichierEnseignement(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'fichiers_enseignement',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertExamen(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'examens',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertFichierExamen(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'fichiers_examens',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertUser(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'users',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertEnseignant(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'enseignants',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ============================================================
  // MISES À JOUR CIBLÉES
  // ============================================================

  Future<void> updateUeLocalImagePath(
    String onlineImagePath,
    String localImagePath,
  ) async {
    final db = await database;
    await db.update(
      'ues',
      {'local_image_path': localImagePath},
      where: 'online_image_path = ?',
      whereArgs: [onlineImagePath],
    );
  }

  Future<void> updateUeFolderLocal(String codeUe, String folderLocal) async {
    final db = await database;
    await db.update(
      'ues',
      {'folder_local': folderLocal},
      where: 'code_ue = ?',
      whereArgs: [codeUe],
    );
  }

  Future<void> updateCoursFolderLocal(
    String coursId,
    String folderLocal,
  ) async {
    final db = await database;
    await db.update(
      'cours',
      {'folder_local': folderLocal},
      where: 'id = ?',
      whereArgs: [coursId],
    );
  }

  Future<void> updateExamenFolderLocal(
    String examenId,
    String folderLocal,
  ) async {
    final db = await database;
    await db.update(
      'examens',
      {'folder_local': folderLocal},
      where: 'id = ?',
      whereArgs: [examenId],
    );
  }

  // ============================================================
  // REQUÊTES GÉNÉRIQUES
  // ============================================================

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<Object?>? args,
  ]) async {
    final db = await database;
    return db.rawQuery(sql, args);
  }

  Future<int> rawUpdate(String sql, [List<Object?>? args]) async {
    final db = await database;
    return db.rawUpdate(sql, args);
  }

  Future<int> rawDelete(String sql, [List<Object?>? args]) async {
    final db = await database;
    return db.rawDelete(sql, args);
  }

  Future<int> rawInsert(String sql, [List<Object?>? args]) async {
    final db = await database;
    return db.rawInsert(sql, args);
  }

  Future<void> execute(String sql, [List<Object?>? args]) async {
    final db = await database;
    await db.execute(sql, args);
  }

  // ============================================================
  // COURS
  // ============================================================
  Future<List<Map<String, dynamic>>> getCoursByEnseignant(
    String idEnseignant,
  ) async {
    final db = await database;
    return db.rawQuery(
      '''SELECT c.*, u.nom_ue FROM cours c
       INNER JOIN ues u ON c.code_ue = u.code_ue
       WHERE c.id_enseignant = ? ORDER BY c.date DESC''',
      [idEnseignant],
    );
  }

  Future<List<Map<String, dynamic>>> searchCours(String query) async {
    final db = await database;
    return db.rawQuery(
      '''SELECT c.*, u.nom_ue FROM cours c
       INNER JOIN ues u ON c.code_ue = u.code_ue
       WHERE u.nom_ue LIKE ? OR c.description LIKE ?
       ORDER BY c.date DESC''',
      ['%$query%', '%$query%'],
    );
  }

  Future<List<Map<String, dynamic>>> getChapitresByCours(String idCours) async {
    final db = await database;
    return db.query(
      'chapitres',
      where: 'id_cours = ?',
      whereArgs: [idCours],
      orderBy: 'ordre ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getFichiersByChapitre(
    String idChapitre,
  ) async {
    final db = await database;
    return db.query(
      'fichiers_enseignement',
      where: 'id_chapitre = ?',
      whereArgs: [idChapitre],
    );
  }

  Future<List<Map<String, dynamic>>> getExamensByEnseignant(
    String idEnseignant,
  ) async {
    final db = await database;
    return db.rawQuery(
      '''SELECT ex.*, u.nom_ue FROM examens ex
       INNER JOIN ues u ON ex.code_ue = u.code_ue
       WHERE ex.id_enseignant = ? ORDER BY ex.annee DESC''',
      [idEnseignant],
    );
  }

  // ============================================================
  // GROUPES
  // ============================================================
  Future<int> insertGroupe(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(
      'groupes',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateGroupe(Map<String, dynamic> data, int id) async {
    final db = await database;
    return db.update('groupes', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteGroupe(int id) async {
    final db = await database;
    return db.delete('groupes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllGroupesByUser(String idUser) async {
    final db = await database;
    return db.query(
      'groupes',
      where: 'id_user = ?',
      whereArgs: [idUser],
      orderBy: 'created_at DESC',
    );
  }

  Future<Map<String, dynamic>?> getGroupeById(int id) async {
    final db = await database;
    final r = await db.query(
      'groupes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return r.isNotEmpty ? r.first : null;
  }

  // ============================================================
  // SOUS-GROUPES
  // ============================================================
  Future<int> insertSousGroupe(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(
      'sous_groupes',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateSousGroupe(Map<String, dynamic> data, int id) async {
    final db = await database;
    return db.update('sous_groupes', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSousGroupe(int id) async {
    final db = await database;
    return db.delete('sous_groupes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getSousGroupesByGroupe(
    int idGroupe,
  ) async {
    final db = await database;
    return db.query(
      'sous_groupes',
      where: 'id_groupe = ?',
      whereArgs: [idGroupe],
    );
  }

  // ============================================================
  // FICHIERS GROUPES
  // ============================================================
  Future<int> insertFichierGroupe(Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(
      'fichiers_groupes',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateFichierGroupe(Map<String, dynamic> data, int id) async {
    final db = await database;
    return db.update(
      'fichiers_groupes',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteFichierGroupe(int id) async {
    final db = await database;
    return db.delete('fichiers_groupes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getFichiersGroupesBySousGroupe(
    int idSousGroupe,
  ) async {
    final db = await database;
    return db.query(
      'fichiers_groupes',
      where: 'id_sous_groupe = ?',
      whereArgs: [idSousGroupe],
    );
  }

  Future<int> toggleLikeFichierGroupe(int id, bool currentLike) async {
    final db = await database;
    return db.update(
      'fichiers_groupes',
      {'is_like': currentLike ? 0 : 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============================================================
  // FORUMS / MESSAGES
  // ============================================================
  Future<List<Map<String, dynamic>>> getForumsByCours(String idCours) async {
    final db = await database;
    return db.rawQuery(
      '''SELECT f.*, u.nom, u.prenom FROM forums f
       INNER JOIN users u ON f.id_user = u.id
       WHERE f.id_cours = ? ORDER BY f.created_at DESC''',
      [idCours],
    );
  }

  Future<List<Map<String, dynamic>>> getMessagesByForum(String idForum) async {
    final db = await database;
    return db.rawQuery(
      '''SELECT m.*, u.nom, u.prenom, u.local_photo FROM messages m
       INNER JOIN users u ON m.id_user = u.id
       WHERE m.id_forum = ? AND m.id_parent IS NULL
       ORDER BY m.created_at ASC''',
      [idForum],
    );
  }

  Future<List<Map<String, dynamic>>> getReplies(String idParent) async {
    final db = await database;
    return db.rawQuery(
      '''SELECT m.*, u.nom, u.prenom, u.local_photo FROM messages m
       INNER JOIN users u ON m.id_user = u.id
       WHERE m.id_parent = ? ORDER BY m.created_at ASC''',
      [idParent],
    );
  }

  // ============================================================
  // GÉNÉRIQUES
  // ============================================================
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> update(
    String table,
    Map<String, dynamic> data,
    String where,
    List<dynamic> whereArgs,
  ) async {
    final db = await database;
    return db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table,
    String where,
    List<dynamic> whereArgs,
  ) async {
    final db = await database;
    return db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}

// // ============================================================
// // sgcp_database.dart — v2
// // Modifications :
// //   - ues, cours, examens : ajout de folder_local (chemin absolu local)
// //   - groupes / sous_groupes / fichiers_groupes : LOCAL ONLY (inchangés)
// //   - Ajout méthodes CRUD pour groupes/sous_groupes/fichiers_groupes
// //   - Ajout méthode upsertFromFirestore pour chaque entité synchronisée
// // ============================================================

// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';

// class SgcpDatabase {
//   static final SgcpDatabase instance = SgcpDatabase._init();
//   static Database? _database;
//   SgcpDatabase._init();

//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDatabase();
//     return _database!;
//   }

//   Future<Database> _initDatabase() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, 'sgcp.db');
//     return openDatabase(
//       path,
//       version: 2,
//       onCreate: _createTables,
//       onUpgrade: _onUpgrade,
//       onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
//     );
//   }

//   // ============================================================
//   // MIGRATION
//   // ============================================================
//   Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
//     if (oldVersion < 2) {
//       // Ajout de folder_local sur les tables existantes
//       await db.execute('ALTER TABLE ues     ADD COLUMN folder_local TEXT');
//       await db.execute('ALTER TABLE cours   ADD COLUMN folder_local TEXT');
//       await db.execute('ALTER TABLE examens ADD COLUMN folder_local TEXT');
//     }
//   }

//   // ============================================================
//   // CRÉATION DES TABLES
//   // ============================================================
//   Future<void> _createTables(Database db, int version) async {
//     final batch = db.batch();

//     // ── Universités ───────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE universites (
//         id          TEXT PRIMARY KEY,
//         nom         TEXT NOT NULL,
//         description TEXT,
//         code        TEXT
//       )
//     ''');

//     // ── Facultés ──────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE facultes (
//         id            TEXT PRIMARY KEY,
//         nom_faculte   TEXT NOT NULL,
//         description   TEXT,
//         code          TEXT,
//         id_universite TEXT NOT NULL,
//         FOREIGN KEY (id_universite) REFERENCES universites(id)
//       )
//     ''');

//     // ── Départements ──────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE departements (
//         id              TEXT PRIMARY KEY,
//         nom_departement TEXT NOT NULL,
//         description     TEXT,
//         code            TEXT,
//         id_faculte      TEXT NOT NULL,
//         id_enseignant   TEXT,
//         FOREIGN KEY (id_faculte) REFERENCES facultes(id)
//       )
//     ''');

//     // ── Filières ──────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE filieres (
//         id             TEXT PRIMARY KEY,
//         nom_filiere    TEXT NOT NULL,
//         description    TEXT,
//         code           TEXT,
//         id_enseignant  TEXT,
//         id_departement TEXT NOT NULL,
//         FOREIGN KEY (id_departement) REFERENCES departements(id)
//       )
//     ''');

//     // ── Cycles ────────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE cycles (
//         id         TEXT PRIMARY KEY,
//         libelle    TEXT NOT NULL,
//         code       TEXT,
//         id_filiere TEXT NOT NULL,
//         FOREIGN KEY (id_filiere) REFERENCES filieres(id)
//       )
//     ''');

//     // ── Niveaux ───────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE niveaux (
//         id       TEXT PRIMARY KEY,
//         libelle  TEXT NOT NULL,
//         code     TEXT,
//         id_cycle TEXT NOT NULL,
//         FOREIGN KEY (id_cycle) REFERENCES cycles(id)
//       )
//     ''');

//     // ── Semestres ─────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE semestres (
//         id        TEXT PRIMARY KEY,
//         libelle   TEXT NOT NULL,
//         code      TEXT,
//         id_niveau TEXT NOT NULL,
//         FOREIGN KEY (id_niveau) REFERENCES niveaux(id)
//       )
//     ''');

//     // ── Modules ───────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE modules (
//         id            TEXT PRIMARY KEY,
//         libelle       TEXT NOT NULL,
//         nombre_credit INTEGER NOT NULL DEFAULT 0
//       )
//     ''');

//     // ── UEs ───────────────────────────────────────────────────
//     // folder_local : chemin absolu local après téléchargement
//     //   ex: /data/user/0/.../files/uni_ebolowa/FS/DI/TIC/LICENCE/NIVEAU_3/ues/TIC213
//     batch.execute('''
//       CREATE TABLE ues (
//         id                  TEXT PRIMARY KEY,
//         code_ue             TEXT NOT NULL UNIQUE,
//         nom_ue              TEXT NOT NULL,
//         semestre            TEXT,
//         description         TEXT,
//         online_image_path   TEXT,
//         folder_path_online  TEXT,
//         folder_path         TEXT,
//         id_module           TEXT,
//         id_semestre         TEXT,
//         local_image_path    TEXT,
//         last_updated_at     TEXT,
//         FOREIGN KEY (id_module)   REFERENCES modules(id),
//         FOREIGN KEY (id_semestre) REFERENCES semestres(id)
//       )
//     ''');

//     // ── Users ─────────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE users (
//         id           TEXT PRIMARY KEY,
//         nom          TEXT NOT NULL,
//         prenom       TEXT NOT NULL,
//         email        TEXT NOT NULL UNIQUE,
//         password     TEXT NOT NULL,
//         device_id    TEXT,
//         online_photo TEXT,
//         local_photo  TEXT,
//         role         TEXT NOT NULL
//       )
//     ''');

//     // ── Enseignants ───────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE enseignants (
//         id          TEXT PRIMARY KEY,
//         matricule   TEXT NOT NULL UNIQUE,
//         numero_tel  TEXT,
//         specialiter TEXT,
//         status      INTEGER NOT NULL DEFAULT 1,
//         id_user     TEXT NOT NULL UNIQUE,
//         FOREIGN KEY (id_user) REFERENCES users(id)
//       )
//     ''');

//     // ── Étudiants ─────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE etudiants (
//         id        TEXT PRIMARY KEY,
//         matricule TEXT NOT NULL UNIQUE,
//         id_user   TEXT NOT NULL UNIQUE,
//         FOREIGN KEY (id_user) REFERENCES users(id)
//       )
//     ''');

//     // ── Enregistrements ───────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE enregistrements (
//         id          INTEGER PRIMARY KEY AUTOINCREMENT,
//         id_etudiant TEXT NOT NULL,
//         id_niveau   TEXT NOT NULL,
//         annee       TEXT NOT NULL,
//         FOREIGN KEY (id_etudiant) REFERENCES etudiants(id),
//         FOREIGN KEY (id_niveau)   REFERENCES niveaux(id)
//       )
//     ''');

//     // ── Cours ─────────────────────────────────────────────────
//     // folder_local : chemin absolu local du dossier du cours
//     //   ex: /data/.../files/uni_maroua/FS/DI/IA/MASTER/NIVEAU_1/cours/INF301/2025
//     batch.execute('''
//       CREATE TABLE cours (
//         id                  TEXT PRIMARY KEY,
//         description         TEXT,
//         online_image_path   TEXT,
//         local_image_path    TEXT,
//         annee               TEXT NOT NULL,
//         status              TEXT NOT NULL DEFAULT "non certifier",
//         etat                TEXT NOT NULL DEFAULT "en cour",
//         code_ue             TEXT NOT NULL,
//         id_enseignant       TEXT NOT NULL,
//         folder_path         TEXT,
//         folder_path_online  TEXT,
//         folder_local        TEXT,
//         date                TEXT,
//         UNIQUE (annee, code_ue, id_enseignant),
//         FOREIGN KEY (code_ue)       REFERENCES ues(code_ue),
//         FOREIGN KEY (id_enseignant) REFERENCES enseignants(id)
//       )
//     ''');

//     // ── Chapitres ─────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE chapitres (
//         id       TEXT PRIMARY KEY,
//         titre    TEXT NOT NULL,
//         ordre    INTEGER NOT NULL DEFAULT 0,
//         id_cours TEXT NOT NULL,
//         FOREIGN KEY (id_cours) REFERENCES cours(id)
//       )
//     ''');

//     // ── Fichiers Enseignement ─────────────────────────────────
//     batch.execute('''
//       CREATE TABLE fichiers_enseignement (
//         id            TEXT PRIMARY KEY,
//         titre         TEXT,
//         session       TEXT,
//         path          TEXT,
//         path_online   TEXT,
//         description   TEXT,
//         status        INTEGER NOT NULL DEFAULT 1,
//         id_chapitre   TEXT NOT NULL,
//         id_enseignant TEXT NOT NULL,
//         FOREIGN KEY (id_chapitre) REFERENCES chapitres(id)
//       )
//     ''');

//     // ── Présences ─────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE presences (
//         id          INTEGER PRIMARY KEY AUTOINCREMENT,
//         id_etudiant TEXT NOT NULL,
//         id_cours    TEXT NOT NULL,
//         date        TEXT NOT NULL,
//         FOREIGN KEY (id_etudiant) REFERENCES etudiants(id),
//         FOREIGN KEY (id_cours)    REFERENCES cours(id)
//       )
//     ''');

//     // ── Examens ───────────────────────────────────────────────
//     // folder_local : chemin absolu local du dossier de l'examen
//     batch.execute('''
//       CREATE TABLE examens (
//         id                  TEXT PRIMARY KEY,
//         titre               TEXT NOT NULL,
//         folder_path         TEXT,
//         folder_path_online  TEXT,
//         folder_local        TEXT,
//         type_examen         TEXT NOT NULL,
//         code_ue             TEXT NOT NULL,
//         id_enseignant       TEXT NOT NULL,
//         annee               TEXT,
//         description         TEXT,
//         FOREIGN KEY (code_ue)       REFERENCES ues(code_ue),
//         FOREIGN KEY (id_enseignant) REFERENCES enseignants(id)
//       )
//     ''');

//     // ── Fichiers Examens ──────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE fichiers_examens (
//         id           TEXT PRIMARY KEY,
//         titre        TEXT,
//         status       INTEGER NOT NULL DEFAULT 1,
//         type_fichier TEXT,
//         annee        TEXT,
//         path         TEXT,
//         path_online  TEXT,
//         id_examen    TEXT NOT NULL,
//         FOREIGN KEY (id_examen) REFERENCES examens(id)
//       )
//     ''');

//     // ── Groupes (LOCAL ONLY) ──────────────────────────────────
//     batch.execute('''
//       CREATE TABLE groupes (
//         id                 INTEGER PRIMARY KEY AUTOINCREMENT,
//         titre              TEXT NOT NULL,
//         description        TEXT,
//         image              TEXT,
//         path               TEXT,
//         number_sous_groupe INTEGER NOT NULL DEFAULT 0,
//         id_user            TEXT NOT NULL,
//         created_at         TEXT NOT NULL DEFAULT "",
//         FOREIGN KEY (id_user) REFERENCES users(id)
//       )
//     ''');

//     // ── Sous-groupes (LOCAL ONLY) ─────────────────────────────
//     batch.execute('''
//       CREATE TABLE sous_groupes (
//         id        INTEGER PRIMARY KEY AUTOINCREMENT,
//         libelle   TEXT NOT NULL,
//         image     TEXT,
//         folder    TEXT,
//         id_groupe INTEGER NOT NULL,
//         FOREIGN KEY (id_groupe) REFERENCES groupes(id)
//       )
//     ''');

//     // ── Fichiers Groupes (LOCAL ONLY) ─────────────────────────
//     batch.execute('''
//       CREATE TABLE fichiers_groupes (
//         id             INTEGER PRIMARY KEY AUTOINCREMENT,
//         titre          TEXT NOT NULL,
//         session        TEXT,
//         path           TEXT,
//         description    TEXT,
//         is_like        INTEGER NOT NULL DEFAULT 0,
//         id_sous_groupe INTEGER NOT NULL,
//         FOREIGN KEY (id_sous_groupe) REFERENCES sous_groupes(id)
//       )
//     ''');

//     // ── Forums ────────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE forums (
//         id          TEXT PRIMARY KEY,
//         titre       TEXT NOT NULL,
//         description TEXT,
//         id_cours    TEXT NOT NULL,
//         id_user     TEXT NOT NULL,
//         created_at  TEXT NOT NULL DEFAULT "",
//         status      TEXT NOT NULL DEFAULT "ouvert",
//         FOREIGN KEY (id_cours) REFERENCES cours(id),
//         FOREIGN KEY (id_user)  REFERENCES users(id)
//       )
//     ''');

//     // ── Messages ──────────────────────────────────────────────
//     batch.execute('''
//       CREATE TABLE messages (
//         id         TEXT PRIMARY KEY,
//         contenu    TEXT NOT NULL,
//         id_user    TEXT NOT NULL,
//         id_forum   TEXT NOT NULL,
//         id_parent  TEXT,
//         created_at TEXT NOT NULL DEFAULT "",
//         likes      INTEGER NOT NULL DEFAULT 0,
//         FOREIGN KEY (id_user)   REFERENCES users(id),
//         FOREIGN KEY (id_forum)  REFERENCES forums(id),
//         FOREIGN KEY (id_parent) REFERENCES messages(id)
//       )
//     ''');

//     await batch.commit();
//   }

//   // ============================================================
//   // UPSERT — Synchronisation depuis Firestore / Storage
//   // Utilisé par le LoadingService pour insérer ou mettre à jour
//   // ============================================================

//   Future<void> upsertUe(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('ues', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertCours(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('cours', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertChapitre(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('chapitres', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertFichierEnseignement(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('fichiers_enseignement', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertExamen(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('examens', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertFichierExamen(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('fichiers_examens', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertUniversite(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('universites', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertFaculte(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('facultes', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertDepartement(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('departements', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertFiliere(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('filieres', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertCycle(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('cycles', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertNiveau(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('niveaux', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertSemestre(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('semestres', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertModule(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('modules', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertUser(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('users', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<void> upsertEnseignant(Map<String, dynamic> data) async {
//     final db = await database;
//     await db.insert('enseignants', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   // Mettre à jour folder_local d'une UE après téléchargement
//   Future<void> updateUeFolderLocal(String codeUe, String folderLocal) async {
//     final db = await database;
//     await db.update(
//       'ues',
//       {'folder_local': folderLocal},
//       where: 'code_ue = ?',
//       whereArgs: [codeUe],
//     );
//   }

//   // Mettre à jour folder_local d'un cours après téléchargement
//   Future<void> updateCoursFolderLocal(String coursId, String folderLocal) async {
//     final db = await database;
//     await db.update(
//       'cours',
//       {'folder_local': folderLocal},
//       where: 'id = ?',
//       whereArgs: [coursId],
//     );
//   }

//   // Mettre à jour folder_local d'un examen après téléchargement
//   Future<void> updateExamenFolderLocal(String examenId, String folderLocal) async {
//     final db = await database;
//     await db.update(
//       'examens',
//       {'folder_local': folderLocal},
//       where: 'id = ?',
//       whereArgs: [examenId],
//     );
//   }

//   // ============================================================
//   // REQUÊTES — Cours
//   // ============================================================
//   Future<List<Map<String, dynamic>>> getCoursByEnseignant(String idEnseignant) async {
//     final db = await database;
//     return db.rawQuery(
//       '''SELECT c.*, u.nom_ue FROM cours c
//          INNER JOIN ues u ON c.code_ue = u.code_ue
//          WHERE c.id_enseignant = ?
//          ORDER BY c.date DESC''',
//       [idEnseignant],
//     );
//   }

//   Future<List<Map<String, dynamic>>> searchCours(String query) async {
//     final db = await database;
//     return db.rawQuery(
//       '''SELECT c.*, u.nom_ue FROM cours c
//          INNER JOIN ues u ON c.code_ue = u.code_ue
//          WHERE u.nom_ue LIKE ? OR c.description LIKE ?
//          ORDER BY c.date DESC''',
//       ['%$query%', '%$query%'],
//     );
//   }

//   // ============================================================
//   // REQUÊTES — Chapitres
//   // ============================================================
//   Future<List<Map<String, dynamic>>> getChapitresByCours(String idCours) async {
//     final db = await database;
//     return db.query('chapitres',
//         where: 'id_cours = ?', whereArgs: [idCours], orderBy: 'ordre ASC');
//   }

//   Future<List<Map<String, dynamic>>> getFichiersByChapitre(String idChapitre) async {
//     final db = await database;
//     return db.query('fichiers_enseignement',
//         where: 'id_chapitre = ?', whereArgs: [idChapitre]);
//   }

//   // ============================================================
//   // REQUÊTES — Examens
//   // ============================================================
//   Future<List<Map<String, dynamic>>> getExamensByEnseignant(String idEnseignant) async {
//     final db = await database;
//     return db.rawQuery(
//       '''SELECT ex.*, u.nom_ue FROM examens ex
//          INNER JOIN ues u ON ex.code_ue = u.code_ue
//          WHERE ex.id_enseignant = ?
//          ORDER BY ex.annee DESC''',
//       [idEnseignant],
//     );
//   }

//   // ============================================================
//   // GROUPES — LOCAL ONLY
//   // ============================================================

//   Future<int> insertGroupe(Map<String, dynamic> data) async {
//     final db = await database;
//     return db.insert('groupes', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<int> updateGroupe(Map<String, dynamic> data, int id) async {
//     final db = await database;
//     return db.update('groupes', data, where: 'id = ?', whereArgs: [id]);
//   }

//   Future<int> deleteGroupe(int id) async {
//     final db = await database;
//     return db.delete('groupes', where: 'id = ?', whereArgs: [id]);
//   }

//   Future<List<Map<String, dynamic>>> getAllGroupesByUser(String idUser) async {
//     final db = await database;
//     return db.query('groupes',
//         where: 'id_user = ?', whereArgs: [idUser], orderBy: 'created_at DESC');
//   }

//   Future<Map<String, dynamic>?> getGroupeById(int id) async {
//     final db = await database;
//     final result = await db.query('groupes', where: 'id = ?', whereArgs: [id], limit: 1);
//     return result.isNotEmpty ? result.first : null;
//   }

//   // ============================================================
//   // SOUS-GROUPES — LOCAL ONLY
//   // ============================================================

//   Future<int> insertSousGroupe(Map<String, dynamic> data) async {
//     final db = await database;
//     return db.insert('sous_groupes', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<int> updateSousGroupe(Map<String, dynamic> data, int id) async {
//     final db = await database;
//     return db.update('sous_groupes', data, where: 'id = ?', whereArgs: [id]);
//   }

//   Future<int> deleteSousGroupe(int id) async {
//     final db = await database;
//     return db.delete('sous_groupes', where: 'id = ?', whereArgs: [id]);
//   }

//   Future<List<Map<String, dynamic>>> getSousGroupesByGroupe(int idGroupe) async {
//     final db = await database;
//     return db.query('sous_groupes', where: 'id_groupe = ?', whereArgs: [idGroupe]);
//   }

//   // ============================================================
//   // FICHIERS GROUPES — LOCAL ONLY
//   // ============================================================

//   Future<int> insertFichierGroupe(Map<String, dynamic> data) async {
//     final db = await database;
//     return db.insert('fichiers_groupes', data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<int> updateFichierGroupe(Map<String, dynamic> data, int id) async {
//     final db = await database;
//     return db.update('fichiers_groupes', data, where: 'id = ?', whereArgs: [id]);
//   }

//   Future<int> deleteFichierGroupe(int id) async {
//     final db = await database;
//     return db.delete('fichiers_groupes', where: 'id = ?', whereArgs: [id]);
//   }

//   Future<List<Map<String, dynamic>>> getFichiersGroupesBySousGroupe(int idSousGroupe) async {
//     final db = await database;
//     return db.query('fichiers_groupes',
//         where: 'id_sous_groupe = ?', whereArgs: [idSousGroupe]);
//   }

//   Future<int> toggleLikeFichierGroupe(int id, bool currentLike) async {
//     final db = await database;
//     return db.update('fichiers_groupes', {'is_like': currentLike ? 0 : 1},
//         where: 'id = ?', whereArgs: [id]);
//   }
//   Future<void> updateUeLocalImagePath(
//     String onlineImagePath,
//     String localImagePath,
//   ) async {
//     final db = await database;

//     await db.update(
//       'ues',
//       {
//         'local_image_path': localImagePath,
//       },
//       where: 'online_image_path = ?',
//       whereArgs: [onlineImagePath],
//     );
//   }

//   // ============================================================
//   // FORUMS / MESSAGES
//   // ============================================================
//   Future<List<Map<String, dynamic>>> getForumsByCours(String idCours) async {
//     final db = await database;
//     return db.rawQuery(
//       '''SELECT f.*, u.nom, u.prenom FROM forums f
//          INNER JOIN users u ON f.id_user = u.id
//          WHERE f.id_cours = ?
//          ORDER BY f.created_at DESC''',
//       [idCours],
//     );
//   }

//   Future<List<Map<String, dynamic>>> getMessagesByForum(String idForum) async {
//     final db = await database;
//     return db.rawQuery(
//       '''SELECT m.*, u.nom, u.prenom, u.local_photo FROM messages m
//          INNER JOIN users u ON m.id_user = u.id
//          WHERE m.id_forum = ? AND m.id_parent IS NULL
//          ORDER BY m.created_at ASC''',
//       [idForum],
//     );
//   }

//   Future<List<Map<String, dynamic>>> getReplies(String idParent) async {
//     final db = await database;
//     return db.rawQuery(
//       '''SELECT m.*, u.nom, u.prenom, u.local_photo FROM messages m
//          INNER JOIN users u ON m.id_user = u.id
//          WHERE m.id_parent = ?
//          ORDER BY m.created_at ASC''',
//       [idParent],
//     );
//   }

//   // ============================================================
//   // GENERIQUES
//   // ============================================================
//   Future<int> insert(String table, Map<String, dynamic> data) async {
//     final db = await database;
//     return db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
//   }

//   Future<int> update(String table, Map<String, dynamic> data,
//       String where, List<dynamic> whereArgs) async {
//     final db = await database;
//     return db.update(table, data, where: where, whereArgs: whereArgs);
//   }

//   Future<int> delete(String table, String where, List<dynamic> whereArgs) async {
//     final db = await database;
//     return db.delete(table, where: where, whereArgs: whereArgs);
//   }

//   Future<void> close() async {
//     final db = await database;
//     db.close();
//   }
//   // ============================================================
//   // RAW SQL
//   // ============================================================

//   Future<List<Map<String, dynamic>>> rawQuery(
//     String sql, [
//     List<Object?>? arguments,
//   ]) async {
//     final db = await database;
//     return db.rawQuery(sql, arguments);
//   }

//   Future<int> rawUpdate(
//     String sql, [
//     List<Object?>? arguments,
//   ]) async {
//     final db = await database;
//     return db.rawUpdate(sql, arguments);
//   }

//   Future<int> rawDelete(
//     String sql, [
//     List<Object?>? arguments,
//   ]) async {
//     final db = await database;
//     return db.rawDelete(sql, arguments);
//   }

//   Future<int> rawInsert(
//     String sql, [
//     List<Object?>? arguments,
//   ]) async {
//     final db = await database;
//     return db.rawInsert(sql, arguments);
//   }

//   Future<void> execute(
//     String sql, [
//     List<Object?>? arguments,
//   ]) async {
//     final db = await database;
//     await db.execute(sql, arguments);
//   }
// }
