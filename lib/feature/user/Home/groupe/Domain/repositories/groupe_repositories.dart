// ============================================================
// groupe_repositories.dart — SGCP v2
// Ajout :
//   - SousGroupeRepositories (update, delete, getById)
//   - FichierGroupeRepositories (add, delete, update)
// ============================================================

import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';

// ── Groupe ────────────────────────────────────────────────────
abstract class GroupeUpdateRepositories {
  Future<bool> updateGroupe(GroupesEntiter ge);
  bool controleChamts(GroupesEntiter ge);
}

abstract class GroupeGetAllRepositories {
  Future<List<GroupesEntiter>> getAllGroupe();
  /// Retourne les sous-groupes d'un groupe sous forme de GroupesEntiter
  /// (rétrocompatibilité avec les pages existantes)
  Future<List<GroupesEntiter>> getAllSousGroupe(GroupesEntiter ge);
  /// Retourne les sous-groupes typés SousGroupeEntiter
  Future<List<SousGroupeEntiter>> getSousGroupesTyped(int idGroupe);
}

abstract class GroupeAddRepositories {
  Future<bool> addGroupe(List<String> chamts);
  bool controleChamts(List<String> chamts);
}

abstract class GroupeDeleteRepositories {
  Future<bool> deleteGroupe(int id);
}

abstract class GroupeExportRepositories {
  Future<bool> exporterGroupe(GroupesEntiter ge);
}

// ── Sous-groupe ───────────────────────────────────────────────
abstract class SousGroupeRepositories {
  Future<bool>               updateSousGroupe(SousGroupeEntiter se);
  Future<bool>               deleteSousGroupe(int id);
  Future<SousGroupeEntiter?> getSousGroupeById(int id);
}

// ── Fichiers d'un sous-groupe ─────────────────────────────────
abstract class FichierGroupeRepositories {
  Future<bool>          addFichier({
    required int    idSousGroupe,
    required String sourcePath,
    required String titre,
    String description,
    String session,
  });
  Future<bool>          updateFichier(FileEntite fe);
  Future<bool>          deleteFichier(int id);
}
