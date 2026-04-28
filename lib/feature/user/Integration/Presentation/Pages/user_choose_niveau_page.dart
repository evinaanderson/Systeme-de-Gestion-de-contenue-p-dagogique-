import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';

class UserChooseNiveauPage extends StatefulWidget {
  final Widget Function(Map<String, Object?>  configurations) onAction;

  final Map<String, Object?> configurations;

  final List<NiveauModelIntegraation> niveaux;

  const UserChooseNiveauPage({
    super.key,
    required this.niveaux,
    required this.configurations,
    required this.onAction,
  });

  @override
  State<UserChooseNiveauPage> createState() => _UserChooseNiveauPageState();
}

class _UserChooseNiveauPageState extends State<UserChooseNiveauPage> {
  // final List<String> niveau = [
  //   "Licence 1",
  //   "Licence 2",
  //   "Licence 3",
  //   "Master 1",
  //   "Master 2",
  // ];
  NiveauModelIntegraation? selectedNiveau;

  @override
  Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
    return Scaffold(
      // 🔵 Fond de la page

      body: Stack(
        children: [
          /// 🎨 Background décoratif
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

          /// 💎 Carte flottante
          Center(
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),

                // 👇 Ombre = effet flottant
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
                    "Veuillez sélectionner le niveau",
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
                    child: DropdownButtonFormField<NiveauModelIntegraation>(
                      value: selectedNiveau,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                      hint: const Text("Votre niveau"),
                      items: widget.niveaux.map((u) {
                        return DropdownMenuItem(value: u, child: Text(u.nom));
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedNiveau = value;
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
                        onPressed: selectedNiveau == null
                            ? null
                            : () {
                                final conf = {
                                  ...widget.configurations,
                                  'niveau': selectedNiveau!,
                                };
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) => widget.onAction(conf),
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
