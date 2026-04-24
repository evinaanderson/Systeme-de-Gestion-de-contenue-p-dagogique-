import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:synergie_tech_doc/Features/User/LoadPage.dart';

class UserValidationContratPage extends StatefulWidget {

  final Widget Function(Map<String, dynamic> configurations) onAction;

  final Map<String, dynamic> configurations;

  final List<String> rgpd;

  // this.rgpd = ["en fin de pouvoir utiliser l'applicatio accepter les conditions d'utilisation","en fin de pouvoir utiliser l'applicatio accepter les conditions d'utilisation"]

  const UserValidationContratPage({super.key, required this.onAction, required this.configurations, required this.rgpd});

  @override
  State<UserValidationContratPage> createState() =>
      _UserValidationContratPageState();
}

class _UserValidationContratPageState extends State<UserValidationContratPage> {
  bool acceptUserTerms = false;
  bool acceptPolitqueConf = false;
  bool _isExpanded = false;

  String? selectedFiliere;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fond de la page
      backgroundColor: Colors.grey[200],

      body: Stack(
        children: [
          /// Background décoratif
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
              //  Conditions general d'utilisation
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Titre
                  const Text(
                    "condition et politique d'utilisation",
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
                    child: Column(
                      // =============================   Conditions d'utilisation   ====================
                      children: [
                        CheckboxListTile(
                          title: const Text(
                            "Accepter conditions d'utilisation",
                          ),
                          value: acceptUserTerms,
                          onChanged: (value) {
                            setState(() {
                              acceptUserTerms = value!;
                            });
                          },
                        ),
                        ExpansionTile(
                          title: Text("condition d'utilisation"),
                          onExpansionChanged: (bool expanded) {
                            setState(() {
                              _isExpanded = expanded;
                            });
                          },
                          trailing: Icon(
                            _isExpanded
                                ? Icons.arrow_drop_up
                                : Icons.arrow_drop_up,
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                 widget.rgpd[0],
                              ),
                            ),
                          ],
                        ),
                        //  =========================== Politique de Confidentialiter   ===================
                        CheckboxListTile(
                          title: const Text(
                            "Accepter Politique de Confidentialiter",
                          ),
                          value: acceptPolitqueConf,
                          onChanged: (value) {
                            setState(() {
                              acceptPolitqueConf = value!;
                            });
                          },
                        ),
                        ExpansionTile(
                          title: Text("Politique de Confidentialiter"),
                          onExpansionChanged: (bool expanded) {
                            setState(() {
                              _isExpanded = expanded;
                            });
                          },
                          trailing: Icon(
                            _isExpanded
                                ? Icons.arrow_drop_up
                                : Icons.arrow_drop_up,
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                widget.rgpd[1]
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  //  =====================  Les Bouttons ==============================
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
                        onPressed:
                            !(acceptUserTerms && acceptPolitqueConf)
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) => widget.onAction(widget.configurations),
                                  ),
                                );
                              },
                        child: const Text("Terminer"),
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
