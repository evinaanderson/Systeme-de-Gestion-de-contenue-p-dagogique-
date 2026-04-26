import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Presentation/pages/config_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/Domaine/colors/app_theme.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';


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
              home: SignUpPage(controller: controller),//const AppearancePage(),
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










// import 'package:flutter/material.dart';
// import 'package:sgcp/feature/user/Configuration/Presentation/pages/config_theme.dart';
// import 'package:sgcp/feature/user/Configuration/Themes/app_theme.dart';
// import 'package:sgcp/feature/user/Configuration/Themes/theme_manager.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_connection.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
// // import 'package:sgcp/feature/user/Configuration/app_theme.dart';
// // import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_connection.dart';
// import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:sgcp/firebase_options.dart';
// // import 'package:shared_preferences/shared_preferences.dart';

// import 'package:flutter/material.dart';

// // ==============================
// // 🧠 CONTROLLER GLOBAL SIMPLE
// // ==============================
// class AppearanceController {
//   static final AppearanceController _instance =
//       AppearanceController._internal();

//   factory AppearanceController() => _instance;

//   AppearanceController._internal();

//   String theme = 'light';
//   String font = 'Roboto';
//   String language = 'fr';
// }

// void main() {
//   runApp(const MyApp());
// }

// // ==============================
// // 🚀 APP ROOT
// // ==============================
// class MyApp extends StatefulWidget {
//   const MyApp({super.key});

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   final controller = AppearanceController();

//   ThemeData _getTheme() {

//     switch (controller.theme) {
//       case 'blueWater':
//         return AppThemes.blueWater;
//       case 'redFire':
//         return AppThemes.redFire;
//       case 'greenForest':
//         return AppThemes.greenForest;
//       case 'yellowBleach':
//         return AppThemes.yellowBleach;
//       case 'purpleTop':
//         return AppThemes.purpleTop;
//       case 'dark':
//         return AppThemes.dark;
//       case 'light':
//       default:
//         return AppThemes.light;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,

//       // 🎨 THEME GLOBAL
//       theme: _getTheme(),

//       // 🏠 PAGE DE DÉPART
//       home: const HomePage(),
//     );
//   }
// }

// // ==============================
// // 🏠 HOME SIMPLE
// // ==============================
// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   final controller = AppearanceController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Accueil"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.palette),
//             onPressed: () async {
//               await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const AppearancePage(),
//                 ),
//               );

//               // 🔄 refresh après retour de la page settings
//               setState(() {});
//             },
//           )
//         ],
//       ),
//       body: Center(
//         child: Text(
//           "Thème actuel : ${controller.theme}",
//           style: const TextStyle(fontSize: 18),
//         ),
//       ),
//     );
//   }
// }


















// // void main() async {
// //   WidgetsFlutterBinding.ensureInitialized();

// //   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
// //   // Initialisation des dépendances
// //   AppInjection.init();AppInjection.navigationFlow.goThemeIntegration(),

// //   runApp(MyApp());
// // }

// // class MyApp extends StatefulWidget {
// //   const MyApp({super.key});

// //   @override
// //   State<MyApp> createState() => _MyAppState();
// // }

// // class _MyAppState extends State<MyApp> {
  
// //   final ThemeManager _themeManager = ThemeManager();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _themeManager.addListener(() {
// //       setState(() {});
// //     });
// //   }

// //   @override
// //   void dispose() {
// //     _themeManager.removeListener(() {});
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'SGCP App',
// //       theme: _themeManager.currentTheme,
// //       home: SignUpPage(themeManager: _themeManager),/*Scaffold(
// //         body: AppInjection.navigationFlow.goThemeIntegration()
// //       ),*/
// //     );
// //   }
// // }






//   // @override
//   // Widget build(BuildContext context) {
//   //   return MaterialApp(
//   //     debugShowCheckedModeBanner: false,
//   //     title: 'Integration App',
//   //     theme: ThemeData(primarySwatch: Colors.green),
//   //     // PAGE DE DÉPART : Theme Page
//   //     home: Scaffold(
//   //       body: AppInjection.navigationFlow.goThemeIntegration(),
//   //     ),
//   //   );
//   // }




//   // final ThemeManager _themeManager = ThemeManager();

//   // @override
//   // Widget build(BuildContext context) {
//   //   return ListenableBuilder(
//   //     listenable: _themeManager,
//   //     builder: (context, _) {
//   //       return MaterialApp(
//   //         theme: _themeManager.currentTheme,
//   //         home: Scaffold(
//   //           appBar: AppBar(title: const Text("Multi-Theme App")),
//   //           body: Center(
//   //             child: ElevatedButton(
//   //               onPressed: () => _themeManager.setTheme(AppThemes.blueWater),
//   //               child: const Text("Changer pour Blue Water"),
//   //             ),
//   //           ),
//   //         ),
//   //       );
//   //     },
//   //   );
//   // }





