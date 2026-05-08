import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';
import 'package:sgcp/feature/user/Integration/Presentation/Controllers/navigation_integration_flow_controllers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashSceen extends StatefulWidget {
  const SplashSceen({super.key});

  @override
  State<SplashSceen> createState() => _SplashSceenState();
}

class _SplashSceenState extends State<SplashSceen> {
  @override
  void initState() {
    super.initState();
    _navigate(); //onLoaded();
  }

  // onLoaded(){
  //   final controller = AppearanceController();
  // 	Navigator.of(context).pushReplacement(
  // 		MaterialPageRoute(
  // 			builder: (context) => SignUpPage(controller: controller),
  // 		)
  // 	);
  // }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 3));

    final prefs = await SharedPreferences.getInstance();
    final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
    final user = FirebaseAuth.instance.currentUser;

    if (isFirstLaunch) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => NavigationIntegrationFlowControllers.signUp(),//SignUpPage(controller: controller);
        ),
      );
    } else if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => NavigationIntegrationFlowControllers.finish(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => NavigationIntegrationFlowControllers.signUp(),//SignUpPage(controller: AppearanceController()),
        ),
      );
    }
  }

  // Future<Timer> loadAnimation() async {
  //   return Timer(const Duration(seconds: 3), _navigate);
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Lottie.asset(
          "assets/images/lotties/ai animation Flow 1.json",
          repeat: false,
        ),
      ),
    );
  }
}
