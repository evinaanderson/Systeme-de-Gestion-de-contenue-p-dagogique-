import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';

class UserChooseFillierePage extends StatefulWidget {
  final Function(
    List<NiveauModelIntegraation> niveaux,
    Map<String, Object?> configurations,
  )
  onAction;

  final Map<String, Object?> configurations;
  final NiveauRepositories niveauRepositories;
  final List<FilliereModelIntegration> fillieres;

  const UserChooseFillierePage({
    super.key,
    required this.fillieres,
    required this.configurations,
    required this.onAction,
    required this.niveauRepositories,
  });

  @override
  State<UserChooseFillierePage> createState() => _UserChooseFillierePageState();
}

class _UserChooseFillierePageState extends State<UserChooseFillierePage> {

  FilliereModelIntegration? selectedFiliere;

  @override
  Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
    return Scaffold(
      // Fond de la page

      body: Stack(
        children: [
          // Background décoratif
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.surface,
                  colors.secondary,
                  colors.primary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Carte flottante
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  child: SvgPicture.asset(
                    'assets/images/logos/logo2.svg',
                    width: 200,
                    height: 200,

                    ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: 320,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(25),

                    //  Ombre = effet flottant
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// 🏷 Titre
                      const Text(
                        "Veuillez sélectionner la filiere",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 25),

                      /// 🎓 ComboBox avec décor
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: LinearGradient(
                            colors: [Color(0xFFE3F2FD), colors.surfaceVariant, colors.secondary,],
                          ),
                        ),
                        child: DropdownButtonFormField<FilliereModelIntegration>(
                          value: selectedFiliere,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                          ),
                          hint: Text(
                            "Choisir une filiere",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                          items: widget.fillieres.map((u) {
                            return DropdownMenuItem(
                              value: u,
                              child: Text(u.description),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedFiliere = value;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 30),

                      /// 🔘 Boutons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text("Précédent"),
                          ),

                          ElevatedButton(
                            onPressed: selectedFiliere == null
                                ? null
                                : () async {
                                    final niveaux = await widget.niveauRepositories
                                        .getAllNiveau(selectedFiliere!.id);
                                    final conf = {
                                      ...widget.configurations,
                                      'filliere': selectedFiliere!,
                                    };
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (_, __, ___) =>
                                            widget.onAction(niveaux, conf),
                                      ),
                                    );
                                  },
                            child: const Text("Suivant"),
                          ),
                        ],
                      ),
                    ],
                  ),
            ),])
          ),
        ],
      ),
    );
  }
}
