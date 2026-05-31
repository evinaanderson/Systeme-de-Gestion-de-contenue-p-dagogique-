import 'dart:convert';
import 'dart:io';

import "package:flutter/material.dart";
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_connection.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Home/Cours/injection_cours.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Home/Examens/injection_usecase_examens.dart';
import 'package:sgcp/feature/user/Home/files/Presentation/Pages/accueil_file_page.dart';
import 'package:sgcp/feature/user/Home/files/injection_dependence_file.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';
import 'package:sgcp/feature/user/Home/groupe/injection_dependence_groupe.dart';
import 'package:sgcp/feature/user/Home/ue/Presentation/Pages/acueil_ue_page.dart';
import 'package:sgcp/feature/user/Home/ue/injection_dependence_ue.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/loarding_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/splash_sceen.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_faculter_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_filliere_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_niveau_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_choose_universities_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/user_validation_contrat_page.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';
import 'package:sgcp/feature/user/Core/Domaine/Entite/floating_boutons_Item_entiter.dart';
import 'package:sgcp/feature/user/user/Controllers/injection_user_usercase.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_account.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_path.dart';
import 'package:sgcp/feature/user/user/Domain/entite/app_state.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/acadenic_accounts_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/firestore_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_app_state_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_storage_service.dart';

class NavigationIntegrationFlowControllers {
  final UniversityRepositories universityRepositories;
  final FaculterRepositories faculterRepositories;
  final FilliereRepositories filliereRepositories;
  final NiveauRepositories niveauRepositories;
  final FirestoreService firestoreService; // ← NOUVEAU

  NavigationIntegrationFlowControllers({
    required this.faculterRepositories,
    required this.filliereRepositories,
    required this.niveauRepositories,
    required this.universityRepositories,
    required this.firestoreService, // ← NOUVEAU
  });

  // ===========================================================================
  //   BUILD ACADEMIC PATH
  // ===========================================================================

  AcademicPath buildAcademicPath(Map<String, Object?> config) {
    final universite = config['universite'] as UniversiteModelIntegration;
    final faculte = config['faculte'] as FaculterModelIntegretion;
    final filiere = config['filliere'] as FilliereModelIntegration;
    final niveau = config['niveau'] as NiveauModelIntegraation;
    final matricule = config['matricule'] as String;

    return AcademicPath(
      universiteId: universite.id.toString(),
      universiteNom: universite.nom,
      universiteCode: universite.code,
      faculteId: faculte.id.toString(),
      faculteNom: faculte.nom,
      faculteCode: faculte.code,
      // ── Département : porté par FilliereModelIntegration ──
      departementId: filiere.departementId,
      departementNom: filiere.departementNom,
      departementCode: filiere.codeDep,
      filiereId: filiere.id.toString(),
      filiereNom: filiere.nom,
      filiereCode: filiere.codeFil,
      // ── Cycle : porté par NiveauModelIntegraation ──────────
      cycleId: niveau.cycleId,
      cycleNom: niveau.cycleNom,
      cycleCode: niveau.codecycle,
      niveauId: niveau.id.toString(),
      niveauNom: niveau.nom,
      niveauCode: niveau.codeNiveau,
      matricule: matricule,
    );
  }

  // ===========================================================================
  //   LOGIN
  // ===========================================================================

  static Widget login() {
    InjectionUsecaseUser.init();
    final usecaseUser = InjectionUsecaseUser.usecaseUser;
    return LoginPage(usecaseUser: usecaseUser);
  }

  // ===========================================================================
  //   SIGNUP
  // ===========================================================================

  static Widget signUp() {
    InjectionUsecaseUser.init();
    final usecaseUser = InjectionUsecaseUser.usecaseUser;
    final controller = AppearanceController();
    return SignUpPage(controller: controller, usecaseUser: usecaseUser);
  }

  // ===========================================================================
  //   LOADING PAGE → après validation RGPD
  // ===========================================================================
  Widget goLoadingPage(Map<String, Object?> configurations) {
    // Retourner une page intermédiaire qui attend la sauvegarde
    return _SavingPage(
      configurations: configurations,
      onSaved: () =>
          LoadingPage(onAction: (config) => finish(selectedIndex: 0)),
      saveConfiguration: _saveAcademicConfiguration,
    );
  }

  // ===========================================================================
  //   SAVE CONFIGURATION — local + Firestore
  // ===========================================================================

  Future<void> _saveAcademicConfiguration(Map<String, Object?> config) async {
    try {
      // 1 - Construire le AcademicPath
      final academicPath = buildAcademicPath(config);

      print(
        "==============================   code le l'universite enregistrer dana la base de donnees : ${academicPath.universiteCode}",
      );

      // 2 - Construire le AcademicAccount (actif)
      final account = AcademicAccount(
        academicPath: academicPath,
        isActive: true,
      );

      // 3 - Sauvegarder localement dans academic_accounts.json
      await AcademicAccountsService.addOrUpdateAccount(account);
      debugPrint(
        ">>> [saveConfiguration] Compte académique sauvegardé localement",
      );

      // 4 - Récupérer l'UID de l'utilisateur connecté
      final user = await LocalStorageService.getUser();
      if (user == null) {
        debugPrint(
          ">>> [saveConfiguration] ⚠️ Utilisateur local introuvable, pas de sync Firestore",
        );
        return;
      }

      // 5 - Charger TOUS les comptes locaux et les envoyer sur Firestore
      final allAccounts = await AcademicAccountsService.loadAccounts();
      await firestoreService.saveAcademicAccounts(user.uid, allAccounts);
      debugPrint(
        ">>> [saveConfiguration] ✅ ${allAccounts.length} compte(s) sauvegardé(s) sur Firestore",
      );

      // 6 - Mettre à jour l'AppState
      await LocalAppStateService.save(
        AppState(
          isRegistered: true,
          academicConfigured: true,
          documentsSynced: false,
        ),
      );
      debugPrint(
        ">>> [saveConfiguration] ✅ AppState mis à jour : academicConfigured = true",
      );
    } catch (e) {
      debugPrint(">>> [saveConfiguration] ❌ Erreur : $e");
      // En cas d'erreur Firestore, on sauvegarde quand même l'état local
      await LocalAppStateService.save(
        AppState(
          isRegistered: true,
          academicConfigured: true, // local OK même si Firestore a échoué
          documentsSynced: false,
        ),
      );
    }
  }

  // ===========================================================================
  //   FLOW UNIVERSITÉ → FACULTÉ → FILIÈRE → NIVEAU → VALIDATION
  // ===========================================================================

  Widget goUniversityIntegration(
    List<UniversiteModelIntegration> universites,
    Map<String, Object?> config,
  ) {
    return UserChooseUniversitiesPage(
      configurations: config,
      universites: universites,
      faculterRepositories: faculterRepositories,
      onAction: (faculters, config) => goFaculterIntegration(faculters, config),
    );
  }

  Widget goFaculterIntegration(
    List<FaculterModelIntegretion> faculters,
    Map<String, Object?> config,
  ) {
    return UserChooseFaculterPage(
      configurations: config,
      facultes: faculters,
      filliereRepositories: filliereRepositories,
      onAction: (filliers, config) => goFiliereIntegration(filliers, config),
    );
  }

  Widget goFiliereIntegration(
    List<FilliereModelIntegration> fillieres,
    Map<String, Object?> config,
  ) {
    return UserChooseFillierePage(
      configurations: config,
      fillieres: fillieres,
      niveauRepositories: niveauRepositories,
      onAction: (niveaux, config) => goNiveauIntegration(niveaux, config),
    );
  }

  Widget goNiveauIntegration(
    List<NiveauModelIntegraation> niveaux,
    Map<String, Object?> config,
  ) {
    return UserChooseNiveauPage(
      configurations: config,
      niveaux: niveaux,
      onAction: (config) => goValidationIntegration(config),
    );
  }

  Widget goValidationIntegration(Map<String, Object?> config) {
    return UserValidationContratPage(
      configurations: config,
      rgpd: [
        "Conditions d'utilisation ...",
        "Politique de confidentialité ...",
      ],
      onAction: (config) => goLoadingPage(config),
    );
  }

  // ===========================================================================
  //   FINISH — page d'accueil
  // ===========================================================================

  static Widget finish({int? selectedIndex}) {
    selectedIndex ??= 0;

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
        },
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
        },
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
      selectedIndex: selectedIndex,
    );
  }

  // ===========================================================================
  //   NAVIGATION VERS LES FICHIERS
  // ===========================================================================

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
}

class _SavingPage extends StatefulWidget {
  final Map<String, Object?> configurations;
  final Widget Function() onSaved;
  final Future<void> Function(Map<String, Object?>) saveConfiguration;

  const _SavingPage({
    required this.configurations,
    required this.onSaved,
    required this.saveConfiguration,
  });

  @override
  State<_SavingPage> createState() => _SavingPageState();
}

class _SavingPageState extends State<_SavingPage> {
  @override
  void initState() {
    super.initState();
    _save();
  }

  Future<void> _save() async {
    // ← AWAIT : on attend que le compte soit réellement écrit
    await widget.saveConfiguration(widget.configurations);

    if (!mounted) return;
    // Maintenant que le compte est sauvegardé, on navigue vers LoadingPage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => widget.onSaved()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Écran de transition minimaliste pendant la sauvegarde (~500ms)
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              "Enregistrement du parcours...",
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
