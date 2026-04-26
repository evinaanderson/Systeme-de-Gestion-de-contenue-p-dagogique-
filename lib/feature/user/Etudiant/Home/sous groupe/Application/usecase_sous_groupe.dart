import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Dialog/dialog.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Dialog/snackbar.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/repositories/groupe_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Presentation/Pages/forms_add_groupe.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Presentation/Pages/forms_update_groupe.dart';

class UsecaseSousGroupe {
  final GroupeUpdateRepositories updateRepositories;
  final GroupeAddRepositories addRepositories;
  final GroupeDeleteRepositories deleteRepositories;
  final GroupeGetAllRepositories getAllRepositories;
  final GroupeExportRepositories exportRepositories;

  UsecaseSousGroupe({
    required this.updateRepositories,
    required this.addRepositories,
    required this.deleteRepositories,
    required this.getAllRepositories,
    required this.exportRepositories,
  });
  // ===================  Page de Mise a jour des Groupes     ====================
  Widget goToUpdateGroupePage(GroupesEntiter ge) {
    return FormsUpdateGroupe(ge: ge, onPresse:(ge, context) => updateGroupe(ge, context));
  }
  // =============================================================================

  // =========================   Page d'ajout d'un groupe    =====================
  Widget goToAddGroupePage() {
    return FormsAddGroupePage(addGroupe: (chamts, context) => addGroupe(chamts, context));
  }

  // ==================    Obtention des Groupe de l'utilisateur   ===============
  Future<List<GroupesEntiter>> getAllGroupe() async {
    return getAllRepositories.getAllGroupe();
  }
  // ===========================================================================

  // ==================    Obtention des Sous groupe de l'utilisateur   ===============
  Future<List<GroupesEntiter>> getAllSousGroupe(GroupesEntiter groupe) async {
    return getAllRepositories.getAllSousGroupe(groupe);
  }
  // ===========================================================================


  // =========================    Ajout d'un Groupe     ========================
  Future<void> addGroupe(List<String> chamts, BuildContext context) async {
    if (addRepositories.controleChamts(chamts)) {
      bool success = await addRepositories.addGroupe(chamts);
      operationIsCorrect(
        success,
        context,
        "L'UE ${chamts[0]} : ${chamts[1]} a été ajouter avec succès",
        "Échec lors de l'ajout",
      );
    } else {
      CoreSnackbar.showMessage(
        context,
        "Échec Chamts invalide",
        isSuccess: false,
      );
    }
  }
  // ===========================================================================

  // ===================    Mise a Jour d'un groupeq   =========================
  Future<void> updateGroupe(GroupesEntiter groupe, BuildContext context) async {
    bool success = await updateRepositories.updateGroupe(groupe);
    if (success) {
      CoreSnackbar.showMessage(
        context,
        "Le groupe ${groupe.getTitre()} a été modifier avec succès",
        isSuccess: true,
      );
    } else {
      CoreSnackbar.showMessage(
        context,
        "Échec lors de la modification",
        isSuccess: false,
      );
    }
  }

  // ==========================   Exporter Un Groupe    ========================
  Future<void> exporterGroupe(GroupesEntiter groupe, BuildContext context) async {
    
    String nom = groupe.getTitre();
    String smsValidation =
        "Le Groupe ${nom} a été exportée avec succès dans vos téléchargements.";
    String smsEchec =
        "Une erreur est survenue lors de la compression ou du choix du dossier.";
    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Exportation d'un Groupe",
      message:
          "Vous etes sur le point de Exporter '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",
    );
    if (confirme) {
      bool valeur = await exportRepositories.exporterGroupe(groupe);
      isCorrecte(context, valeur, smsValidation, smsEchec);
    } else {
      CoreSnackbar.showMessage(
        context,
        "Exportation annuler.",
        isSuccess: false,
      );
    }
  }
  // ===========================================================================

  // ===========================   Supprimer un Groupe ===========================
  Future<void> deleteGroupe(
    GroupesEntiter groupe,
    BuildContext context,
    VoidCallback onAction,
  ) async {
    String nom = "${groupe.getTitre()}";
    final id = groupe.getId();
    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Suppression d'un Groupe",
      message:
          "Vous etes sur le point de supprimer '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",
    );
    if (confirme) {
      await deleteRepositories.deleteGroupe(id);
      // if (onAction != null) {
      //   onAction(id);
      // }
      CoreSnackbar.showMessage(context, "${nom} supprimer", isSuccess: true);
    } else {
      CoreSnackbar.showMessage(
        context,
        "suppression annulee",
        isSuccess: false,
      );
    }
  }

  // ===========================================================================

  void isCorrecte(
    BuildContext context,
    bool valeur,
    String messageValidation,
    String messageEchec,
  ) {
    if (valeur) {
      CoreSnackbar.showMessage(context, messageValidation, isSuccess: true);
      return;
    }
    CoreSnackbar.showMessage(context, messageEchec, isSuccess: false);
  }

  void operationIsCorrect(
    bool success,
    BuildContext context,
    smsValidation,
    smsEchec,
  ) {
    if (success) {
      CoreSnackbar.showMessage(context, smsValidation, isSuccess: true);
    } else {
      CoreSnackbar.showMessage(context, smsEchec, isSuccess: false);
    }
  }

}