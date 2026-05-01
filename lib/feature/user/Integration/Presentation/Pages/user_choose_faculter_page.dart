import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/filliere_model_integration.dart';

class UserChooseFaculterPage extends StatefulWidget {
  final List<FaculterModelIntegretion> facultes;
  final Map<String, Object?> configurations;
  final FilliereRepositories filliereRepositories;
  final Function(
    List<FilliereModelIntegration> filliere,
    Map<String, Object?> configurations,
  )
  onAction;

  const UserChooseFaculterPage({
    super.key,
    required this.configurations,
    required this.onAction,
    required this.facultes,
    required this.filliereRepositories,
  });

  @override
  State<UserChooseFaculterPage> createState() => _UserChooseFaculterPageState();
}

class _UserChooseFaculterPageState extends State<UserChooseFaculterPage> {

  FaculterModelIntegretion? selectedFaculte;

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

                    // Ombre = effet flottant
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
                      // Titre
                      const Text(
                        "Veuillez sélectionner votre faculter",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 25),

                      // ComboBox avec décor
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: LinearGradient(
                            colors: [Color(0xFFE3F2FD), colors.surfaceVariant, colors.secondary,],
                          ),
                        ),
                        child: DropdownButtonFormField<FaculterModelIntegretion>(
                          value: selectedFaculte,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                          ),
                          hint: Text(
                            "Choisir une faculter",
                            style: theme.textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          items: widget.facultes.map((u) {
                          return DropdownMenuItem(value: u, child: Text(u.nom));
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedFaculte = value;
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
                            onPressed: selectedFaculte == null
                                ? null
                                : () async {
                                    final config = {
                                      ...widget.configurations,
                                      'faculte': selectedFaculte!,
                                    };
                                    final fillieres = await widget
                                        .filliereRepositories
                                        .getAlFilliere(selectedFaculte!.id);
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (_, __, ___) =>
                                            widget.onAction(fillieres,config),
                                      ),
                                    );
                                  },
                            child: const Text("Suivant"),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              ]
            )
          ),
        ],
      ),
    );
  }
}
