import 'dart:io';
import 'dart:convert';

import "package:flutter/material.dart";
import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/Cours/injection_cours.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Home/files/Presentation/Pages/accueil_file_page.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/ue/Presentation/Pages/acueil_ue_page.dart';
import 'package:sgcp/feature/user/Home/ue/injection_dependence_ue.dart';
import 'package:sgcp/feature/user/user/injection_user_usercase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sgcp/feature/user/Home/Examens/injection_usecase_examens.dart';
import 'package:sgcp/feature/user/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
import 'package:sgcp/feature/user/Home/files/injection_dependence_file.dart';
import 'package:sgcp/feature/user/Home/groupe/injection_dependence_groupe.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_faculter_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_filliere_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_niveau_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_theme_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_universities_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_validation_contrat_page.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';

class NavigationIntegrationFlowControllers {
  final UniversityRepositories universityRepositories;
  final FaculterRepositories faculterRepositories;
  final FilliereRepositories filliereRepositories;
  final NiveauRepositories niveauRepositories;
  NavigationIntegrationFlowControllers({
    required this.faculterRepositories,
    required this.filliereRepositories,
    required this.niveauRepositories,
    required this.universityRepositories,
  });

  // Widget goThemeIntegration() {
  //   return UserChooseThemePage(
  //     polices: ["Poppins", "Roboto", "Arial"],
  //     universityRepositories: universityRepositories,
  //     onAction: (universites, config) =>
  //         goUniversityIntegration(universites, config),
  //   );
  // }

  /// =======================     aller a Université   ============================
  Widget goUniversityIntegration(
    List<UniversiteModelIntegration> universites,
    Map<String, Object?> config,
  ) {
    // final universites = await universityRepositories.getAllUniversities();
    // final universites = await universityRepositories.getAllUniversities();

    return UserChooseUniversitiesPage(
      configurations: config,
      universites: universites,
      faculterRepositories: faculterRepositories,
      onAction: (faculters, config) => goFaculterIntegration(faculters, config),
    );
  }
  //============================================================================

  /// ======================      aller a Faculté      ==========================
  Widget goFaculterIntegration(
    List<FaculterModelIntegretion> faculters,
    Map<String, Object?> config,
  ) {
    // final faculte = config['faculte'] as FaculterModelIntegretion;
    // final id = faculte.getId();
    // final facultes = await faculterRepositories.getAllFaculter(id);
    return UserChooseFaculterPage(
      configurations: config,
      facultes: faculters,
      filliereRepositories: filliereRepositories,
      onAction: (filliers, config) => goFiliereIntegration(filliers, config),
    );
  }
  //============================================================================

  /// ======================      aller a Filière      =========================
  Widget goFiliereIntegration(
    List<FilliereModelIntegration> fillieres,
    Map<String, Object?> config,
  ) {
    // final filliere = config['filliere'] as FilliereModelIntegration;
    // final id = filliere.getId();
    // final fillieres = await filliereRepositories.getAlFilliere(id);
    return UserChooseFillierePage(
      configurations: config,
      fillieres: fillieres,
      niveauRepositories: niveauRepositories,
      onAction: (niveaux, config) => goNiveauIntegration(niveaux, config),
    );
  }
  //============================================================================

  ///  =======================     aller a Niveau   ============================
  Widget goNiveauIntegration(
    List<NiveauModelIntegraation> niveaux,
    Map<String, Object?> config,
  ) {
    // final niveau = config['niveau'] as ;
    // final id = niveau.getId();
    // final niveaux = await niveauRepositories.getAllNiveau(id);
    return UserChooseNiveauPage(
      configurations: config,
      niveaux: niveaux,
      onAction: (config) => goValidationIntegration(config),
    );
  }
  //============================================================================

  /// =======================     aller a Validation RGPD   ====================
  Widget goValidationIntegration(Map<String, Object?> config) {
    return UserValidationContratPage(
      configurations: config,
      rgpd: [
        "Conditions d'utilisation ...",
        "Politique de confidentialité ...",
      ],
      onAction: (config) => finish(selectedIndex: 0),
    );
  }
  //============================================================================

  /// =====================     allergpdr a AceuilUe   =============================
  static Widget finish({int? selectedIndex}) {
    selectedIndex ??= 0;
    // ------------    injection des dependences pour accueil     --------------
    InjectionUsecaseUe.init();
    InjectionUsecaseFile.init();
    InjectionUsecaseGroupe.init();
    InjectionUsecaseUser.init();
    InjectionUsecaseCours.init();
    InjectionUsecaseExamens.init();
    final usercaseExamens = InjectionUsecaseExamens.usecaseExamens;
    final usecaseCours = InjectionUsecaseCours.usecaseCours;
    final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
    final usecaseGroupe = InjectionUsecaseGroupe.usecaseGroupe;
    final usecaseUe = InjectionUsecaseUe.usecaseUe;
    final usecaseUser = InjectionUsecaseUser.usecaseUser;

    final floatingButtonsItems = [
      FloatingBoutonsItemEntiter(
        icon: Icons.calendar_today,
        label: "Semestre 1",
        onPressed: (context) {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => usecaseUe.goToAddUePage(context),
            ),
          );
        }, //=> usecaseUe.goToAddUePage(context),
      ),
      FloatingBoutonsItemEntiter(
        icon: Icons.calendar_month,
        label: "Semestre 2",
        onPressed: (context) {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => usecaseUe.goToAddUePage(context),
            ),
          );
        }, //=> usecaseUe.goToAddUePage(context),
      ),
      FloatingBoutonsItemEntiter(
        icon: Icons.inventory,
        label: "Groupes",
        onPressed: (context) {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => usecaseGroupe.goToAddGroupePage(),
            ),
          );
        },
      ),
      FloatingBoutonsItemEntiter(
        icon: Icons.history,
        label: "Recents",
        onPressed: (context) {},
      ),
      FloatingBoutonsItemEntiter(
        icon: Icons.favorite_sharp,
        label: "favorie",
        onPressed: (context) {},
      ),
    ];

    return AcueilUePage(
      items: floatingButtonsItems,
      usecaseFile: usecaseFile,
      usecaseGroupe: usecaseGroupe,
      usecaseUe: usecaseUe,
      usercaseExamens: usercaseExamens,
      usecaseUser: usecaseUser,
      usecaseCours: usecaseCours,
      selectedIndex: selectedIndex!,
    );
  }
  //============================================================================

  //=========================     aller a Validation RGPD   ====================
  Future<void> saveConfiguration(Map<String, Object?> config) async {
    final prefs = await SharedPreferences.getInstance();

    //------- marquer premier lancement terminé
    await prefs.setBool('isFirstLaunch', false);

    //------- convertir en JSON
    final jsonString = jsonEncode(config);

    //------- écrire le fichier local
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/userIntegration.json');

    await file.writeAsString(jsonString);

    print("CONFIGURATION SAUVEGARDEE ✔️");
  }

  //============================================================================

  //=============  aller a la page des fichier depuis sousGrupe    ==============
  Widget goFileOfSousGroupe(GroupesEntiter ge) {
    InjectionUsecaseUe.init();
    InjectionUsecaseFile.init();
    final usecaseUe = InjectionUsecaseUe.usecaseUe;
    final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
    return FilePage(
      usecaseUe: usecaseUe,
      usecaseDataFile: usecaseFile,
      fetchFiles: () => usecaseFile.getAllFileForSousGroupe(ge),
    );
  }

  Widget goFileCours(Cours c) {
    InjectionUsecaseUe.init();
    InjectionUsecaseFile.init();
    final usecaseUe = InjectionUsecaseUe.usecaseUe;
    final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
    return FilePage(
      usecaseUe: usecaseUe,
      usecaseDataFile: usecaseFile,
      fetchFiles: () => usecaseFile.getAllFileForCours(c),
    );
  }

  Widget goFileExamens(ExamensEntiter exam) {
    InjectionUsecaseUe.init();
    InjectionUsecaseFile.init();
    final usecaseUe = InjectionUsecaseUe.usecaseUe;
    final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
    return FilePage(
      usecaseUe: usecaseUe,
      usecaseDataFile: usecaseFile,
      fetchFiles: () => usecaseFile.getAllFileForExamens(exam),
    );
  }

  // Widget goFileTp(GroupesEntiter ge) {
  //   InjectionUsecaseUe.init();
  //   InjectionUsecaseFile.init();
  //   final usecaseUe = InjectionUsecaseUe.usecaseUe;
  //   final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
  //   return FilePage(
  //     usecaseUe: usecaseUe,
  //     ge: ge,
  //     isGroupe: true,
  //     usecaseDataFile: usecaseFile,
  //   );
  // }

  // Widget goFileSN(GroupesEntiter ge) {
  //   InjectionUsecaseUe.init();
  //   InjectionUsecaseFile.init();
  //   final usecaseUe = InjectionUsecaseUe.usecaseUe;
  //   final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
  //   return FilePage(
  //     usecaseUe: usecaseUe,
  //     ge: ge,
  //     isGroupe: true,
  //     usecaseDataFile: usecaseFile,
  //   );
  // }

  // Widget goFileSR(GroupesEntiter ge) {
  //   InjectionUsecaseUe.init();
  //   InjectionUsecaseFile.init();
  //   final usecaseUe = InjectionUsecaseUe.usecaseUe;
  //   final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
  //   return FilePage(
  //     usecaseUe: usecaseUe,
  //     ge: ge,
  //     isGroupe: true,
  //     usecaseDataFile: usecaseFile,
  //   );
  // }

  // Widget goFileR(GroupesEntiter ge) {
  //   InjectionUsecaseUe.init();
  //   InjectionUsecaseFile.init();
  //   final usecaseUe = InjectionUsecaseUe.usecaseUe;
  //   final usecaseFile = InjectionUsecaseFile.usecaseDataFile;
  //   return FilePage(
  //     usecaseUe: usecaseUe,
  //     ge: ge,
  //     isGroupe: true,
  //     usecaseDataFile: usecaseFile,
  //   );
  // }
}


                      // ElevatedButton(
                      //   onPressed: () {
                      //     Navigator.pop(context);
                      //   },
                      //   child: const Text("Précédent"),
                      // ),

                      // ElevatedButton(
                      //   onPressed: selectedFaculte == null
                      //       ? null
                      //       : () {
                      //           Navigator.push(
                      //             context, 
                      //             PageRouteBuilder(
                      //               pageBuilder: (_, __, ___) => FiliereConfigPage(faculter:  selectedFaculte),
                      //             )
                      //           );
                      //         },
                      //   child: const Text("Suivant"),
                      // ),