import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/faculter_model_integretion.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';

class UserChooseUniversitiesPage extends StatefulWidget {
  final Function(List<FaculterModelIntegretion> faculters, Map<String, Object?> ) onAction;

  final Map<String, Object?>  configurations;

  final List<UniversiteModelIntegration> universites;
  final FaculterRepositories faculterRepositories;

  const UserChooseUniversitiesPage({
    super.key,
    required this.onAction,
    required this.universites,
    required this.configurations,
    required this.faculterRepositories
  });

  @override
  State<UserChooseUniversitiesPage> createState() =>
      _UserChooseUniversitiesPageState();
}

class _UserChooseUniversitiesPageState
    extends State<UserChooseUniversitiesPage> {
  UniversiteModelIntegration? selectedUniversity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fond de la page
      backgroundColor: Colors.grey[200],

      body: Stack(
        children: [
          // Background color de la page universitie
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 163, 221, 62),
                  Color.fromARGB(255, 5, 194, 27),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          /// Carte flottante
          Center(
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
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
                  /// 🏷 Titre
                  const Text(
                    "Veuillez sélectionner l'université",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 25),

                  /// 🎓 ComboBox avec décor
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                      ),
                    ),
                    child: DropdownButtonFormField<UniversiteModelIntegration>(
                      value: selectedUniversity,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                      hint: const Text(
                        "Choisir une université",
                        maxLines: 2,
                        overflow: TextOverflow.visible,
                      ),
                      items: widget.universites.map((u) {
                        return DropdownMenuItem(
        
                          value: u,
                          child: Text(u.nom)
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedUniversity = value;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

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
                        onPressed: selectedUniversity == null
                            ? null
                            : () async{
                                final faculters = await widget.faculterRepositories.getAllFaculter(selectedUniversity!.id);
                                final config = {
                                  ...widget.configurations,
                                  'universite': selectedUniversity!,
                                };
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        widget.onAction(faculters, config),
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
          ),
        ],
      ),
    );
  }
}
