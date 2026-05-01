import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';
// import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Domaine/colors/app_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Pages/splash_sceen.dart';
// import 'package:sgcp/feature/user/Configuration/parametre_page.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppearanceController().load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppearanceController();

    return ValueListenableBuilder(
      valueListenable: controller.theme,
      builder: (context, themeValue, _) {
        return ValueListenableBuilder(
          valueListenable: controller.font,
          builder: (context, fontValue, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _getTheme(themeValue, fontValue),
              // home: const AppearancePage(),home:
              home: SplashSceen(),//SignUpPage(controller: controller),//const AppearancePage(),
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

    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: font),
    );
  }
}

