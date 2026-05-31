// ============================================================
// usecase_groupe.dart — SGCP v5
// Ajouts/corrections :
//   1. addSousGroupe : try/catch + message d'erreur réel
//   2. updateSousGroupe : nouveau
//   3. deleteSousGroupe : nouveau
//   4. addFichierToSousGroupe : ajout d'un fichier seul à un sous-groupe existant
//   5. exporterSousGroupe : export d'un sous-groupe
//   6. exporterFichier : export d'un fichier seul
//   7. goToUpdateSousGroupePage : ouvre le formulaire avec valeurs initiales
//   8. goToUpdateGroupePage : ouvre le formulaire avec valeurs initiales
//   9. getSousGroupesTyped : retourne List<SousGroupeEntiter>
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/dialog.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/snackbar.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/repositories/groupe_repositories.dart';
import 'package:sgcp/feature/user/Home/groupe/Infrastructure/data/groupe_impl.dart';
import 'package:sgcp/feature/user/Home/groupe/Presentation/Pages/forms_add_groupe.dart';
import 'package:sgcp/feature/user/Home/groupe/Presentation/Pages/forms_update_groupe.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Domain/Entite/sous_groupe_entiter.dart';
import 'package:sgcp/feature/user/Home/files/Domain/Entite/file_entiter.dart';

// Pages formulaire (à créer — voir fichiers suivants)
// import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/Pages/forms_add_sous_groupe_page.dart';
// import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/Pages/forms_update_sous_groupe_page.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/pages/form_add_sous_groupe.dart';
import 'package:sgcp/feature/user/Home/sous%20groupe/Presentation/pages/forms_update_sous_groupe_page.dart';

class UsecaseGroupe {
  final GroupeUpdateRepositories    updateRepositories;
  final GroupeAddRepositories       addRepositories;
  final GroupeDeleteRepositories    deleteRepositories;
  final GroupeGetAllRepositories    getAllRepositories;
  final GroupeExportRepositories    exportRepositories;
  final SousGroupeRepositories      sousGroupeRepositories;
  final SousGroupeAddSqfliteImpl    sousGroupeAddSqfliteImpl;
  final FichierSousGroupeAddSqfliteImpl fichierSousGroupeAddSqfliteImpll;
  final SousGroupeExportSqfliteImpl sousGroupeExportImpl;
  final FichierExportSqfliteImpl    fichierExportImpl;

  UsecaseGroupe({
    required this.updateRepositories,
    required this.addRepositories,
    required this.deleteRepositories,
    required this.getAllRepositories,
    required this.exportRepositories,
    required this.sousGroupeRepositories,
    required this.sousGroupeAddSqfliteImpl,
    required this.fichierSousGroupeAddSqfliteImpll,
    required this.sousGroupeExportImpl,
    required this.fichierExportImpl,
  });

  // ══════════════════════════════════════════════════════════
  // GROUPE — navigation formulaires
  // ══════════════════════════════════════════════════════════

  /// Formulaire d'ajout de groupe
  Widget goToAddGroupePage() {
    return FormsAddGroupePage(
      addGroupe: (chamts, context) => addGroupe(chamts, context),
    );
  }

  /// Formulaire de MODIFICATION de groupe (valeurs pré-remplies)
  Widget goToUpdateGroupePage(GroupesEntiter ge) {
    return FormsUpdateGroupe(
      ge: ge,
      onPresse: (ge, context) => updateGroupe(ge, context),
    );
  }

  // ══════════════════════════════════════════════════════════
  // GROUPE — CRUD
  // ══════════════════════════════════════════════════════════

  Future<List<GroupesEntiter>> getAllGroupe() =>
      getAllRepositories.getAllGroupe();

  /// Rétrocompatibilité : sous-groupes sous forme de GroupesEntiter
  Future<List<GroupesEntiter>> getAllSousGroupe(GroupesEntiter groupe) =>
      getAllRepositories.getAllSousGroupe(groupe);

  /// Sous-groupes typés (pour SousGroupePage)
  Future<List<SousGroupeEntiter>> getSousGroupesTyped(int idGroupe) =>
      getAllRepositories.getSousGroupesTyped(idGroupe);

  Future<bool> addGroupe(List<String> chamts, BuildContext context) async {
    if (!addRepositories.controleChamts(chamts)) return false;
    return addRepositories.addGroupe(chamts);
  }

  Future<void> updateGroupe(GroupesEntiter groupe, BuildContext context) async {
    try {
      final success = await updateRepositories.updateGroupe(groupe);
      if (!context.mounted) return;
      if (success) {
        CoreSnackbar.showMessage(
          context,
          'Le groupe « ${groupe.getTitre()} » a été modifié.',
          isSuccess: true,
        );
      } else {
        CoreSnackbar.showMessage(
          context,
          'Échec de la modification.',
          isSuccess: false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Erreur : $e', isSuccess: false);
      }
    }
  }

  Future<void> deleteGroupe(GroupesEntiter groupe, BuildContext context) async {
    final confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title:   'Suppression d\'un Groupe',
      message:
          'Voulez-vous supprimer « ${groupe.getTitre()} » et tous ses sous-groupes ?',
    );
    if (!confirme) {
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Suppression annulée.', isSuccess: false);
      }
      return;
    }
    await deleteRepositories.deleteGroupe(groupe.getId());
    if (context.mounted) {
      CoreSnackbar.showMessage(
        context,
        '« ${groupe.getTitre()} » supprimé.',
        isSuccess: true,
      );
    }
  }

  Future<void> exporterGroupe(GroupesEntiter groupe, BuildContext context) async {
    final confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title:   'Exportation d\'un Groupe',
      message: 'Exporter « ${groupe.getTitre()} » en ZIP ?',
    );
    if (!confirme) {
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Exportation annulée.', isSuccess: false);
      }
      return;
    }
    try {
      await exportRepositories.exporterGroupe(groupe);
      if (context.mounted) {
        CoreSnackbar.showMessage(
          context,
          '« ${groupe.getTitre()} » exporté avec succès.',
          isSuccess: true,
        );
      }
    } catch (e) {
      debugPrint('exporterGroupe: $e');
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Erreur : $e', isSuccess: false);
      }
    }
  }

  // ══════════════════════════════════════════════════════════
  // SOUS-GROUPE — navigation formulaires
  // ══════════════════════════════════════════════════════════

  /// Formulaire d'ajout d'un sous-groupe
  Widget goToAddSousGroupePage(GroupesEntiter groupeEntiter) {
    return FormsAddSousGroupePage(
      usecaseGroupe:   this,
      groupesEntiter:  groupeEntiter,
    );
  }

  /// Formulaire de MODIFICATION d'un sous-groupe (valeurs pré-remplies)
  Widget goToUpdateSousGroupePage(SousGroupeEntiter se) {
    return FormsUpdateSousGroupePage(
      sousGroupe:    se,
      onSubmit:      (updated, context) => updateSousGroupe(updated, context),
    );
  }

  // ══════════════════════════════════════════════════════════
  // SOUS-GROUPE — CRUD
  // ══════════════════════════════════════════════════════════

  Future<bool> addSousGroupe({
    required List<String>  chamts,
    required String?       imageSousgroupe,
    required BuildContext  ctx,
    required List<String>? fichiersPaths,
    required GroupesEntiter groupeEntiter,
  }) async {
    try {
      final idSousGroupe = await sousGroupeAddSqfliteImpl.addSousGroupeAndReturnId(
        idGroupe:    groupeEntiter.id,
        libelle:     chamts[0],
        description: chamts.length > 1 ? chamts[1] : '',
        image:       imageSousgroupe ?? '',
      );

      if (idSousGroupe <= 0) return false;

      // Ajout des fichiers sélectionnés
      if (fichiersPaths != null && fichiersPaths.isNotEmpty) {
        for (final path in fichiersPaths) {
          final fileName = p.basenameWithoutExtension(path);
          await fichierSousGroupeAddSqfliteImpll.addFichier(
            idSousGroupe: idSousGroupe,
            sourcePath:   path,
            titre:        fileName,
          );
        }
      }
      return true;
    } catch (e) {
      debugPrint('addSousGroupe error: $e');
      if (ctx.mounted) {
        CoreSnackbar.showMessage(ctx, 'Erreur : $e', isSuccess: false);
      }
      return false;
    }
  }

  Future<void> updateSousGroupe(
    SousGroupeEntiter se,
    BuildContext context,
  ) async {
    try {
      final success = await sousGroupeRepositories.updateSousGroupe(se);
      if (!context.mounted) return;
      if (success) {
        CoreSnackbar.showMessage(
          context,
          '« ${se.libelle} » modifié.',
          isSuccess: true,
        );
      } else {
        CoreSnackbar.showMessage(
          context,
          'Échec de la modification.',
          isSuccess: false,
        );
      }
    } catch (e) {
      debugPrint('updateSousGroupe error: $e');
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Erreur : $e', isSuccess: false);
      }
    }
  }

  Future<void> deleteSousGroupe(
    SousGroupeEntiter se,
    BuildContext context,
  ) async {
    final confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title:   'Suppression d\'un Sous-Groupe',
      message:
          'Supprimer « ${se.libelle} » et tous ses fichiers ?',
    );
    if (!confirme) {
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Suppression annulée.', isSuccess: false);
      }
      return;
    }
    try {
      await sousGroupeRepositories.deleteSousGroupe(se.id);
      if (context.mounted) {
        CoreSnackbar.showMessage(
          context,
          '« ${se.libelle} » supprimé.',
          isSuccess: true,
        );
      }
    } catch (e) {
      debugPrint('deleteSousGroupe error: $e');
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Erreur : $e', isSuccess: false);
      }
    }
  }

  Future<void> exporterSousGroupe(
    SousGroupeEntiter se,
    BuildContext context,
  ) async {
    final confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title:   'Exportation d\'un Sous-Groupe',
      message: 'Exporter « ${se.libelle} » en ZIP ?',
    );
    if (!confirme) {
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Exportation annulée.', isSuccess: false);
      }
      return;
    }
    try {
      await sousGroupeExportImpl.exporterSousGroupe(se);
      if (context.mounted) {
        CoreSnackbar.showMessage(
          context,
          '« ${se.libelle} » exporté.',
          isSuccess: true,
        );
      }
    } catch (e) {
      debugPrint('exporterSousGroupe: $e');
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Erreur : $e', isSuccess: false);
      }
    }
  }

  // ══════════════════════════════════════════════════════════
  // FICHIER — dans un sous-groupe existant
  // ══════════════════════════════════════════════════════════

  /// Ajoute un ou plusieurs fichiers à un sous-groupe existant
  Future<bool> addFichiersToSousGroupe({
    required int          idSousGroupe,
    required List<String> fichiersPaths,
    required BuildContext context,
  }) async {
    try {
      for (final path in fichiersPaths) {
        final titre = p.basenameWithoutExtension(path);
        await fichierSousGroupeAddSqfliteImpll.addFichier(
          idSousGroupe: idSousGroupe,
          sourcePath:   path,
          titre:        titre,
        );
      }
      return true;
    } catch (e) {
      debugPrint('addFichiersToSousGroupe error: $e');
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Erreur : $e', isSuccess: false);
      }
      return false;
    }
  }

  Future<void> exporterFichier(FileEntite file, BuildContext context) async {
    final confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title:   'Exportation d\'un Fichier',
      message: 'Exporter « ${file.getTitre()} » ?',
    );
    if (!confirme) {
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Exportation annulée.', isSuccess: false);
      }
      return;
    }
    try {
      await fichierExportImpl.exporterFichier(file);
      if (context.mounted) {
        CoreSnackbar.showMessage(
          context,
          '« ${file.getTitre()} » exporté.',
          isSuccess: true,
        );
      }
    } catch (e) {
      debugPrint('exporterFichier: $e');
      if (context.mounted) {
        CoreSnackbar.showMessage(context, 'Erreur : $e', isSuccess: false);
      }
    }
  }

  // ══════════════════════════════════════════════════════════
  // Helpers
  // ══════════════════════════════════════════════════════════
  void isCorrecte(
    BuildContext context,
    bool valeur,
    String messageValidation,
    String messageEchec,
  ) {
    if (valeur) {
      CoreSnackbar.showMessage(context, messageValidation, isSuccess: true);
    } else {
      CoreSnackbar.showMessage(context, messageEchec, isSuccess: false);
    }
  }
}