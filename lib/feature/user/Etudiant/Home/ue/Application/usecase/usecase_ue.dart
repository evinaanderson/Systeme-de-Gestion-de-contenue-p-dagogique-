import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Dialog/dialog.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Presentation/Widgets/Dialog/snackbar.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Presentation/Pages/form_add_ue_page.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/repositories/ue_export_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/repositories/ue_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Presentation/Pages/form_update_page.dart';

class UsecaseUe {
  final UeUpdateRepositories updateRepositories;
  final UeAddRepositories addRepositories;
  final UeDeleteRepositories deleteRepositories;
  final UeReadRepositories readRepositories;
  final UeExportRepositories exportRepositories;
  final UserRepositories userRepositories;

  UsecaseUe({
    required this.updateRepositories,
    required this.addRepositories,
    required this.deleteRepositories,
    required this.readRepositories,
    required this.exportRepositories,
    required this.userRepositories
  });

  Widget goToUpdateUePage(UeEntite ue) {
    return FormUpdatePage(
      ue: ue, 
      onPresse: (UeEntite ue,BuildContext context) => updateUe(ue, context));
  }
  // =============================================================================================

  Widget goToAddUePage(BuildContext context) {
    return FormsAddUePage(addUe: (chamts, context) => addUe(chamts, context));
  }
  // =============================================================================================

  Future<List<UeEntite>> getAllUeSemestre1() async {
    return await readRepositories.readAllSemestre1();
  }

  // =============================================================================================
  // ==================    Obtention des Uniters d'enseignements d'un semestre ===================
  Future<List<UeEntite>> getAllUeSemestre2() async {
    return await readRepositories.readAllSemestre2();
  }

  // =============================================================================================

  // ============================ Mise a jour de L'uniter d'enseignement
  Future<void> updateUe(UeEntite ue, BuildContext context) async {
    bool success = await updateRepositories.update(ue);
    if (success) {
      CoreSnackbar.showMessage(
        context,
        "L'UE ${ue.getCodeUe()} : ${ue.getNomUe()} a été modifier avec succès",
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

  // =================    Ajouter une Uniter d'enseignement   ==================================
  Future<void> addUe(List<String> chamts, BuildContext context) async {
    if (addRepositories.controleChamts(chamts)) {
      bool success = await addRepositories.add(chamts);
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
  // =============================================================================================

  // ===================== Exporter une Uniter d'enseignement     ============================
  Future<void> exporterUe(UeEntite ue, BuildContext context) async {
    // Afficher un loader si nécessaire
    String nom = "${ue.getCodeUe()} : ${ue.getNomUe()}";
    String smsValidation =
        "L'UE ${nom} a été exportée avec succès dans vos téléchargements.";
    String smsEchec =
        "Une erreur est survenue lors de la compression ou du choix du dossier.";
    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Exportation d'une Uniter d'Enseignement",
      message:
          "Vous etes sur le point de Exporter '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",
    );
    if (confirme) {
      bool valeur = await exportRepositories.exportFile(ue);
      isCorrecte(context, valeur, smsValidation, smsEchec);
    } else {
      CoreSnackbar.showMessage(
        context,
        "Exportation annuler.",
        isSuccess: false,
      );
    }
  }
  // =============================================================================================

  // ======================    Supprimer une Uniter d'enseignement    ========================
  Future<void> deleteUe(
    UeEntite ue,
    BuildContext context,
    VoidCallback onAction,
  ) async {
    String nom = "${ue.getCodeUe()} : ${ue.getNomUe()}";
    String smsValidation = "${nom} supprimer";
    String smsEchec = "Echec lors de la suppression";
    final id = ue.getId();
    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Suppression d'une Uniter d'Enseignement",
      message:
          "Vous etes sur le point de supprimer '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",
    );
    if (confirme) {
      bool valeur = await deleteRepositories.delete(id);
      isCorrecte(context, valeur, smsValidation, smsEchec);
      // onAction(id);
    } else {
      CoreSnackbar.showMessage(
        context,
        "suppression annulee",
        isSuccess: false,
      );
    }
  }
  // =============================================================================================

  // =========================    Obtentions des information du profile   ========================
  Future<Map<String, dynamic>> getInfosProfile() async {
    return await userRepositories.getInfosProfile();
  }
  // =============================================================================================

  // ========================     Obtentions des information du compte    ========================
  Future<Map<String, dynamic>> getInfosCompte() {
    return userRepositories.getInfosCompte();
  }
  // =============================================================================================

  // ========================    Obtentions des comptes        ===================================
  Future<List<Map<String, String>>> getAllCompte() async {
    return userRepositories.getAllCompte();
  }

  // =============================================================================================

// =============================================================================================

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
