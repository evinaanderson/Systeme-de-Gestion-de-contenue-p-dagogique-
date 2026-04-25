import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Configuration/Theme/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_connection.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
// import 'package:sgcp/feature/user/Configuration/app_theme.dart';
// import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_connection.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sgcp/firebase_options.dart';
// import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Initialisation des dépendances
  AppInjection.init();

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  
  final ThemeManager _themeManager = ThemeManager();

  @override
  void initState() {
    super.initState();
    _themeManager.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _themeManager.removeListener(() {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SGCP App',
      theme: _themeManager.currentTheme,
      home: SignUpPage(themeManager: _themeManager),/*Scaffold(
        body: AppInjection.navigationFlow.goThemeIntegration()
      ),*/
    );
  }
}






  // @override
  // Widget build(BuildContext context) {
  //   return MaterialApp(
  //     debugShowCheckedModeBanner: false,
  //     title: 'Integration App',
  //     theme: ThemeData(primarySwatch: Colors.green),
  //     // PAGE DE DÉPART : Theme Page
  //     home: Scaffold(
  //       body: AppInjection.navigationFlow.goThemeIntegration(),
  //     ),
  //   );
  // }




  // final ThemeManager _themeManager = ThemeManager();

  // @override
  // Widget build(BuildContext context) {
  //   return ListenableBuilder(
  //     listenable: _themeManager,
  //     builder: (context, _) {
  //       return MaterialApp(
  //         theme: _themeManager.currentTheme,
  //         home: Scaffold(
  //           appBar: AppBar(title: const Text("Multi-Theme App")),
  //           body: Center(
  //             child: ElevatedButton(
  //               onPressed: () => _themeManager.setTheme(AppThemes.blueWater),
  //               child: const Text("Changer pour Blue Water"),
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }





