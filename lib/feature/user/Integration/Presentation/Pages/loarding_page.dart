// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// // import 'package:synergie_tech_doc/Features/User/Core/Services/document_initializer.dart';
// // import 'package:synergie_tech_doc/Features/User/Home/ues/ue/Presentation/page/AccueilUePage.dart';
// // import 'package:synergie_tech_doc/Features/User/Core/Tools/fonts.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/ues/ue/Presentation/Pages/acueil_ue_page.dart';

// class LoadingPage extends StatefulWidget {
//   final bool isFirstLaunch;
//   final Duration duration;

//   const LoadingPage({
//     super.key,
//     this.duration = const Duration(seconds: 5),
//     this.isFirstLaunch = false,
//   });

//   @override
//   State<LoadingPage> createState() => _LoadingPageState();
// }

// class _LoadingPageState extends State<LoadingPage> with SingleTickerProviderStateMixin {

//   late AnimationController _controller;

  

//   final List<String> _quotes = [
//     "Ne jugez pas chaque jour š€ la recolte que vous faites mais aux graines que vous plantez.",
//     "Le succes commence par une dšŠcision.",
//     "Tout ce que l'esprit de l'homme peut concevoir et croire, il peut l'accomplir.",
//     "Chaque ligne de code est un pas vers l'excellence.",
//     "La seule facon de faire du bon travail est d'aimer ce que vous faites.",
//     "La discipline bat la motivation.",
//     "Le succššs n'est pas la cles du bonheur. Le bonheur est la cles du succes.",
//     "Reserver grand. Commencer petit. Agir maintenant.",
//   ];
  
//   final List<String> _images = [
//     "assets/images/albert-einstein-great.jpg",
//     "assets/images/tp.jpeg",
//     "assets/images/albert.jpeg",
//     "assets/images/alb.jpeg",
//     "assets/images/Poo.jpeg",
//   ];

//   int _currentQuoteIndex = 0;
//   Timer? _quoteTimer;

//   @override
//   void initState() {
//     super.initState();

//     _initializerApp();

//     _controller = AnimationController(
//       vsync: this,
//       duration: widget.duration,
//     );

//     _controller.forward(); // dšŠmarre la barre

//     // 9è3 Quand l¡¯animation se termine ¡ú ouvrir page principale
//     _controller.addStatusListener((status) {
//       if (status == AnimationStatus.completed) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => AcueilUePage()),
//         );
//       }
//     });

//     // 9è3 Citations toutes les 5 secondes
//     _quoteTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
//       if (!mounted) return;
//       setState(() {
//         _currentQuoteIndex =
//             (_currentQuoteIndex + 1) % _images.length;
//       });
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     _quoteTimer?.cancel();
//     super.dispose();
//   }

//   Future<void> _initializerApp() async {
//     final prefs = await SharedPreferences.getInstance();
//     if(widget.isFirstLaunch){
//       await DocumentInitializer.copyDocumentsToInternalStorage();
//       await prefs.setBool('firstLaunch', false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [


//               AnimatedSwitcher(
//                 duration: const Duration(milliseconds: 500),
//                 child: Column(
//                 children: [
//                   Image.asset(
//                     _images[_currentQuoteIndex],
//                     // key: ValueKey(_currentQuoteIndex),
//                     height: 305,
//                     width: 305,
//                     ),

//                   Text(
//                     "BrainForge Synergy",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 37,
//                       fontFamily: 'Poppins',
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   Text(
//                     _quotes[_currentQuoteIndex],
//                     key: ValueKey(_currentQuoteIndex),
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontStyle: FontStyle.italic,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ] 
//                 )
//               ),

//               const SizedBox(height: 24),

//               AnimatedBuilder(
//                 animation: _controller,
//                 builder: (context, child) {
//                   return LinearProgressIndicator(
//                     value: _controller.value,
//                     minHeight: 6,
//                   );
//                 },
//               ),
//               const SizedBox(height: 24),

//               const CircularProgressIndicator(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }