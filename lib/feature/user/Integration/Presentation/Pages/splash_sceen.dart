import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sgcp/feature/user/Configuration/Themes/controllers/theme_manager.dart';
import 'package:sgcp/feature/user/Connection/Presentation/Pages/user_inscrption.dart';

class SplashSceen extends StatefulWidget {
  const SplashSceen({super.key});

  @override
  State<SplashSceen> createState() => _SplashSceenState();
}

class _SplashSceenState extends State<SplashSceen> {


@override
void initState(){
	super.initState();
	loadAnimation();
}

onLoaded(){
  final controller = AppearanceController();
	Navigator.of(context).pushReplacement(
		MaterialPageRoute(
			builder: (context) => SignUpPage(controller: controller),
		)
	);
}

Future<Timer> loadAnimation() async {
	return Timer(
		const Duration(seconds: 3),
		onLoaded,
	);
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body:Center(
        child: Lottie.asset(
          "assets/images/lotties/ai animation Flow 1.json",
          repeat: false
        ),
      )
    );
  }
}