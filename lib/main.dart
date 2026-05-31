import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:sgcp/core/data/sgcp_database_local.dart';

import 'package:sgcp/feature/user/Configuration/Themes/Domaine/colors/app_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';

// import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';

import 'package:sgcp/feature/user/Integration/Presentation/Pages/loarding_page.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/splash_sceen.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';

// import 'package:sgcp/feature/user/Integration/infrastructure/implementaion/integration_get_all_universiter.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';
import 'package:sgcp/feature/user/Search/infrastructure/services/search_service.dart';

import 'package:sgcp/feature/user/user/Domain/entite/app_state.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_app_state_service.dart';

import 'package:provider/provider.dart';
import 'package:sgcp/feature/user/Search/Application/controller/search_controller.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Firebase Emulator a la maison
  await FirebaseAuth.instance.useAuthEmulator('192.168.1.151', 9099);

  await SgcpDatabase.instance.database;

  FirebaseFirestore.instance.useFirestoreEmulator('192.168.1.151', 8080);

  FirebaseStorage.instance.useStorageEmulator('192.168.1.151', 9199);

  // Firebase Emulator chez tesla
  // await FirebaseAuth.instance.useAuthEmulator('192.168.100.254', 9099);

  // await SgcpDatabase.instance.database;

  // FirebaseFirestore.instance.useFirestoreEmulator('192.168.100.254', 8080);

  // FirebaseStorage.instance.useStorageEmulator('192.168.100.254', 9199);

  final state = await LocalAppStateService.load();
  final service = SearchServiceApp();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SearchControllerApp(service)),
      ],

      child: MyApp(state: state),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AppState? state;

  const MyApp({super.key, required this.state});

  Future<Widget> getHome() async {
    // Premier lancement
    if (state == null) {
      return const SplashSceen();
    }

    // Utilisateur inscrit MAIS académie pas configurée
    if (state!.isRegistered && !state!.academicConfigured) {
      // ✅ Initialiser les dépendances d'abord
      AppInjection.init();

      final List<UniversiteModelIntegration> universites = await AppInjection
          .navigationFlow
          .universityRepositories
          .getAllUniversities();

      return AppInjection.navigationFlow.goUniversityIntegration(
        universites,
        {},
      );
    }

    // Utilisateur non inscrit
    if (!state!.isRegistered) {
      return NavigationIntegrationFlowControllers.signUp();
    }

    // Documents non synchronisés
    if (!state!.documentsSynced) {
      return LoadingPage(
        onAction: (_) => NavigationIntegrationFlowControllers.finish(),
      );
    }

    // Accueil
    return NavigationIntegrationFlowControllers.finish();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppearanceController();
    controller.load();

    return ValueListenableBuilder(
      valueListenable: controller.theme,
      builder: (context, themeValue, _) {
        return ValueListenableBuilder(
          valueListenable: controller.font,
          builder: (context, fontValue, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,

              theme: _getTheme(themeValue, fontValue),

              home: FutureBuilder<Widget>(
                future: getHome(),

                builder: (context, snapshot) {
                  // Chargement
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SplashSceen();
                  }

                  // Erreur
                  if (snapshot.hasError) {
                    return Scaffold(
                      body: Center(child: Text("Erreur : ${snapshot.error}")),
                    );
                  }

                  // Widget final
                  return snapshot.data ?? const SplashSceen();
                },
              ),
            );
          },
        );
      },
    );
  }

  ThemeData _getTheme(String theme, String font) {
    ThemeData base;

    switch (theme) {
      case 'bleu':
        base = AppThemes.blueWater;
        break;

      case 'rouge':
        base = AppThemes.redFire;
        break;

      case 'vert':
        base = AppThemes.greenForest;
        break;

      case 'orange':
        base = AppThemes.yellowBleach;
        break;

      case 'purple':
        base = AppThemes.purpleTop;
        break;

      case 'nuit':
        base = AppThemes.dark;
        break;

      case 'light':
        base = AppThemes.light;
        break;

      default:
        base = AppThemes.light;
    }

    return base.copyWith(textTheme: base.textTheme.apply(fontFamily: font));
  }
}
