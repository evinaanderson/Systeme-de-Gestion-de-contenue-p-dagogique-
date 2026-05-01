import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Integration/Domaine/Repositories/integration_repositories.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/universite_model_integration.dart';


class UserChooseThemePage extends StatefulWidget {
  final List<String> polices;
  final UniversityRepositories universityRepositories;
  final isDark = false;

  final  Function(List<UniversiteModelIntegration> , Map<String, dynamic>) onAction;

  const UserChooseThemePage({
    super.key,
    required this.polices,
    required this.onAction,
    required this.universityRepositories,
  });

  @override
  State<UserChooseThemePage> createState() => _UserChooseThemePageState();
}

class _UserChooseThemePageState extends State<UserChooseThemePage> {
  bool isDark = false;
  Map<String, dynamic> configurations = {};
  List<UniversiteModelIntegration> universites = [];
  String? selectedFont = "Poppins";

  @override
  void initState(){
    super.initState();
    loadingUniversites();
  }

  Future<void> loadingUniversites() async {
    final data = await widget.universityRepositories.getAllUniversities();
    setState(() {
      universites = data;
    });
  }

  // final List<String> police = ["Poppins", "BitcountSingle", "Ordinaire"];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      // 🔵 Fond de la page
      // backgroundColor: Colors.grey[200],

      body: Stack(
        children: [
          /// Background décoratif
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
          Container(
            child: Image.asset(
              'assets/images/logos/logo2.png',
              width: 100,
              height: 100,

              ),
          ),
          /// Carte flottante
          Center(
            child: Container(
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
                  /// Titre
                  const Text(
                    "Configuration du therme",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 25),

                  SwitchListTile(
                    title: const Text("Mode sombre"),
                    value: isDark,
                    onChanged: (value) {
                      setState(() {
                        isDark = value;
                      });
                    },
                  ),

                  /// ComboBox avec décor
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                      ),
                    ),
                    child: DropdownButtonFormField<String>(
                      value: selectedFont,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                      ),
                      hint: const Text("Choisir une Police d'ecriture"),
                      items: widget.polices.map((u) {
                        return DropdownMenuItem(value: u, child: Text(u));
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedFont = value;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Boutons
                  ElevatedButton(
                    onPressed: selectedFont == null
                        ? null
                        : () async {
                            configurations = {'Police': selectedFont!};
                            final universites = await widget.universityRepositories.getAllUniversities();
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) =>
                                    widget.onAction(universites, configurations),
                              ),
                            );
                          },
                    child: const Text("Suivant"),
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
