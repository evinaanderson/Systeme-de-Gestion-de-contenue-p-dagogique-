import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Integration/core/injection_dependences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sgcp/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  
  // ThemeData _currentTheme = _lightTheme;
  // @override
  // void initState() {
  //   super.initState();
  //   _loadTheme();
  // }

  // // Nos themes
  // static final _lightTheme = ThemeData(brightness: Brightness.light, primarySwatch: Colors.blue);
  // static final _darkTheme = ThemeData(brightness: Brightness.dark);
  // static final _blueTheme = ThemeData(scaffoldBackgroundColor: Colors.blue.shade50, primarySwatch: Colors.indigo);

  // // Chargement des themes
  // void _loadTheme() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     String? themeName = prefs.getString('theme_choice');
  //     if (themeName == 'dark') _currentTheme = _darkTheme;
  //     if (themeName == 'blue') _currentTheme = _blueTheme;
  //   });
  // }

  // Sauvegarde et initialisations des themes
  // void _setTheme(String name, ThemeData theme) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setString('theme_choice', name);
  //   setState(() {
  //     _currentTheme = theme;
  //   });
  // }

  // @override
  // Widget build(BuildContext context) {
  //   return MaterialApp(
  //     debugShowCheckedModeBanner: false,
  //     title: 'Integration App',
  //     theme: _currentTheme, //ThemeData(primarySwatch: Colors.green),
  //     // PAGE DE DÉPART : Theme Page
  //     home: Scaffold(
  //       appBar: AppBar(
  //         title: const Text(" config theme"),
  //       ),
  //       body: Center(
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             ElevatedButton(onPressed: () => _setTheme('light', _lightTheme), child: const Text("Mode Claire")),
  //             ElevatedButton(onPressed: () => _setTheme('dark', _darkTheme), child: const Text("Mode Sombre")),
  //             ElevatedButton(onPressed: () => _setTheme('blue', _blueTheme), child: const Text("Mode blue")),
  //           ],),
  //       ),
  //     )//AppInjection.navigationFlow.goThemeIntegration(),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Integration App',
      theme: ThemeData(primarySwatch: Colors.green),
      // PAGE DE DÉPART : Theme Page
      home: Scaffold(
        body: AppInjection.navigationFlow.goThemeIntegration(),
      ),
    );
  }
}
