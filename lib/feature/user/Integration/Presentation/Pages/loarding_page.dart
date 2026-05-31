// ============================================================
// loading_page.dart — SGCP v3
// Améliorations :
//   - Si aucun document trouvé (no_academic_account), on continue
//     quand même vers la page suivante (isCompleted = true)
//   - Erreurs non-bloquantes affichées en avertissement (orange)
//     et non en erreur fatale
//   - L'utilisateur peut continuer même si certaines étapes ont échoué
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lottie/lottie.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/services/loading_service.dart';
import 'package:sgcp/feature/user/user/Domain/entite/app_state.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_app_state_service.dart';

class LoadingPage extends StatefulWidget {
  final Widget Function(Map<String, dynamic> configurations) onAction;
  final bool isFirstLaunch;

  const LoadingPage({
    super.key,
    this.isFirstLaunch = false,
    required this.onAction,
  });

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  double _progress = 0.0;
  String _statusText = "Initialisation...";

  /// true uniquement pour les erreurs fatales qui empêchent le lancement
  bool _hasFatalError = false;

  /// Avertissements non-bloquants (étapes ignorées, aucun doc, etc.)
  final List<String> _warnings = [];

  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _startLoading();
  }

  Future<void> _startLoading() async {
    setState(() {
      _hasFatalError = false;
      _warnings.clear();
      _errorMessage = '';
      _progress = 0.0;
      _statusText = "Initialisation...";
    });

    final service = LoadingService();

    service.synchronize().listen(
      (result) {
        if (!mounted) return;
        setState(() {
          _progress   = result.progress.clamp(0.0, 1.0);
          _statusText = result.currentStep;

          // "no_academic_account" → avertissement, pas erreur fatale
          if (result.error != null && result.error!.isNotEmpty) {
            if (result.error == 'no_academic_account') {
              _warnings.add("Aucun parcours académique configuré — certaines données ne sont pas disponibles.");
            } else {
              // Erreur réelle mais on laisse continuer si isCompleted
              _warnings.add(result.error!);
            }
          }
        });

        if (result.isCompleted) {
          _goToNextPage();
        }
      },
      onError: (e) {
        if (!mounted) return;
        // onError = exception non gérée dans le stream → erreur fatale
        setState(() {
          _hasFatalError = true;
          _errorMessage  = e.toString();
          _statusText    = "Une erreur critique est survenue.";
        });
      },
    );
  }

  Future<void> _goToNextPage() async {
    if (!mounted) return;

    await LocalAppStateService.save(
      AppState(
        isRegistered: true,
        academicConfigured: true,
        documentsSynced: true,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => widget.onAction({})),
    );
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

              // Logo
              SvgPicture.asset(
                'assets/images/logos/logo2.svg',
                width: 180,
                height: 180,
              ),

              const SizedBox(height: 16),

              // Animation Lottie
              Lottie.asset(
                "assets/images/lotties/Ai-powered marketing tools abstract.json",
                height: 150,
              ),

              const SizedBox(height: 16),

              // Texte statut
              Text(
                _statusText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, fontFamily: 'Poppins'),
              ),

              const SizedBox(height: 8),

              // Avertissements non-bloquants
              if (_warnings.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _warnings.map((w) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline, color: Colors.orange, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            w,
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    )).toList(),
                  ),
                ),

              // Erreur fatale (exception non capturée dans le stream)
              if (_hasFatalError)
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage,
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Barre de progression
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                ),
              ),

              const SizedBox(height: 12),

              // Pourcentage
              Text(
                "${(_progress * 100).toInt()} %",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 24),

              // Indicateur secondaire pendant le chargement
              if (_progress < 1.0 && !_hasFatalError)
                const CircularProgressIndicator(),

              // Bouton réessayer uniquement sur erreur fatale
              if (_hasFatalError)
                ElevatedButton.icon(
                  onPressed: _startLoading,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Réessayer"),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
