import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/dialog.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/snackbar.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/repositories/cours_repositories.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';

class UsecaseCours {
  final CoursGetAllRepositories coursGetAllRepositories;

  final CoursDeleteRepositories coursDeleteRepositories;

  final CoursUpdateRepositories coursUpdateRepositories;

  final CoursOpenRepositories coursOpenRepositories;

  final CoursExportRepositories coursExportRepositories;

  final CoursAddRepositories coursAddRepositories;

  UsecaseCours({
    required this.coursDeleteRepositories,
    required this.coursExportRepositories,
    required this.coursGetAllRepositories,
    required this.coursOpenRepositories,
    required this.coursUpdateRepositories,
    required this.coursAddRepositories,
  });
  // Widget goToUpdateCoursPage(Cours cours) {
  //   return FormUpdateCoursPage(cours: cours, onPresse: (ue, context) => updateUe(ue, context));
  // }
  // =============================================================================================

  // Widget goToAddCoursPage(BuildContext context) {
  //   return FormsAddCoursPage(addUe: (chamts, context) => addUe(chamts, context));
  // }
  // =============================================================================================

  Future<List<Cours>> getAllCours(UeEntite ue) async {
    return coursGetAllRepositories.getAllCours(ue);
  }
 // ============================ Mise a jour de L'uniter d'enseignement
  Future<void> coursUpdateCours(
    Cours cours,
    BuildContext context,
  ) async {
    bool success = await coursUpdateRepositories.coursUpdateCours(cours);
    if (success) {
      CoreSnackbar.showMessage(
        context,
        "L'UE ${cours.getCodeUe()} : ${cours.getNomUe()} a été modifier avec succès",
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

  // ===================== Exporter une Uniter d'enseignement     ============================
  Future<void> coursExportCours(Cours cours, BuildContext context) async {
    // Afficher un loader si nécessaire
    String nom = "${cours.getCodeUe()} : ${cours.getNomUe()}";
    String smsValidation =
        "Le cours ${nom} a été exportée avec succès dans vos téléchargements.";
    String smsEchec =
        "Une erreur est survenue lors de la compression ou du choix du dossier.";
    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Exportation d'une Uniter d'Enseignement",
      message:
          "Vous etes sur le point de Exporter '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",
    );
    if (confirme) {
      bool valeur = await coursExportRepositories.coursExportCours(cours);
      isCorrecte(context, valeur, smsValidation, smsEchec);
    } else {
      CoreSnackbar.showMessage(
        context,
        "Exportation annuler.",
        isSuccess: false,
      );
    }
  }


  Future<void> coursAddCours(List<String> chamts, BuildContext context) async {
    if (coursAddRepositories.controleChamts(chamts)) {
      bool success = await coursAddRepositories.coursAddCours(chamts);
      operationIsCorrect(
        success,
        context,
        "Le Cours ${chamts[0]} : ${chamts[1]} a été ajouter avec succès",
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

  // ======================    Supprimer une Uniter d'enseignement    ========================
  Future<void> deleteUe(
    Cours cours,
    BuildContext context,
    VoidCallback onAction,
  ) async {
    String nom = "${cours.getCodeUe()} : ${cours.getNomUe()}";
    String smsValidation = "${nom} supprimer";
    String smsEchec = "Echec lors de la suppression";
    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Suppression d'une Uniter d'Enseignement",
      message:
          "Vous etes sur le point de supprimer '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",
    );
    if (confirme) {
      bool valeur = await coursDeleteRepositories.coursDeleteCours(cours);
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
