import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lottie/lottie.dart';
import 'package:sgcp/feature/user/user/Domain/entite/app_state.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_app_state_service.dart';

class LoadingPage extends StatefulWidget {
  final Widget Function(Map<String, dynamic> configurations) onAction;

  final bool isFirstLaunch;
  final Duration duration;

  const LoadingPage({
    super.key,
    this.duration = const Duration(seconds: 5),
    this.isFirstLaunch = false,
    required this.onAction,
  });

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {

  double _progress = 0.0;
  Timer? _timer;

  Map<String, dynamic> _configurations = {};

  @override
  void initState() {
    super.initState();

    //_startFakeLoading(); // 🔹 Mode actuel
    _startFirebaseLoading(); // 🔹 Mode futur
  }

  /// 🔹 MODE ACTUEL (simulation)
  // void _startFakeLoading() {
  //   const interval = Duration(milliseconds: 100);

  //   _timer = Timer.periodic(interval, (timer) {
  //     setState(() {
  //       _progress += interval.inMilliseconds / widget.duration.inMilliseconds;
  //     });

  //     if (_progress >= 1.0) {
  //       _progress = 1.0;
  //       timer.cancel();
  //       _goToNextPage();
  //     }
  //   });
  // }

  /// 🔹 MODE FUTUR (Firebase réel)
  
  Future<void> _startFirebaseLoading() async {
    try {
      // Exemple de logique :
      // 1. Récupérer plusieurs documents Firebase
      // 2. Mettre à jour le progress en fonction du nombre de fichiers

      final totalFiles = 10;
      int loadedFiles = 0;

      for (int i = 0; i < totalFiles; i++) {
        // 🔽 Exemple Firebase
        await FirebaseFirestore.instance.collection('docs').doc('id').get();

        await Future.delayed(Duration(milliseconds: 500)); // simulation

        loadedFiles++;

        setState(() {
          _progress = loadedFiles / totalFiles;
        });
      }
      
      _goToNextPage();

    } catch (e) {
      print("Erreur chargement: $e");
    }
  }
  

  Future<void> _goToNextPage() async {
    if (!mounted) return;

    final state = await LocalAppStateService.load();

    await LocalAppStateService.save(
      AppState(
        isRegistered: true,
        academicConfigured: true,
        documentsSynced: true,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => widget.onAction(_configurations),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// 🔹 Logo
              SvgPicture.asset(
                'assets/images/logos/logo2.svg',
                width: 180,
                height: 180,
              ),

              const SizedBox(height: 16),

              /// 🔹 Animation Lottie
              Lottie.asset(
                "assets/images/lotties/Ai-powered marketing tools abstract.json",
                height: 150,
              ),

              const SizedBox(height: 16),

              /// 🔹 Texte
              Text(
                "Chargement des données en cours...",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 24),

              /// 🔹 Barre de progression (réelle)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 8,
                ),
              ),

              const SizedBox(height: 12),

              /// 🔹 Pourcentage (UX ++)
              Text(
                "${(_progress * 100).toInt()} %",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 24),

              /// 🔹 Loader secondaire
              if (_progress < 1.0)
                const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}