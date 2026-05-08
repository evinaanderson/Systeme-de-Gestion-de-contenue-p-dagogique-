import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Domaine/colors/app_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/splash_sceen.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAuth.instance.useAuthEmulator('192.168.1.151', 9099);

  FirebaseFirestore.instance.useFirestoreEmulator('192.168.1.151', 8080,);

  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
  final isLoggedIn = FirebaseAuth.instance.currentUser != null;

  runApp(MyApp(isFirstLaunch: isFirstLaunch, isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isFirstLaunch;
  final bool isLoggedIn;

  const MyApp({
    super.key,
    required this.isFirstLaunch,
    required this.isLoggedIn,
  });

  get NavigationIntegrationFlowController => null;

  Widget getHome() {
    final controller = AppearanceController();
    controller.load();
    if (isFirstLaunch) {
      return SplashSceen();
    } else if (isLoggedIn) {
      return NavigationIntegrationFlowControllers.finish();
    } else {
      return NavigationIntegrationFlowControllers.signUp();//SignUpPage(controller: controller);
    }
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
              home:
                  getHome(), //SplashSceen(),// firstRun ? const RegisterPage() : const LoginPage(),//SplashSceen(),//SignUpPage(controller: controller),//const AppearancePage(),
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
