import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
class UserValidationContratPage extends StatefulWidget {
  final Widget Function(Map<String, dynamic> configurations) onAction;

  final Map<String, dynamic> configurations;

  final List<String> rgpd;

  // this.rgpd = ["en fin de pouvoir utiliser l'applicatio accepter les conditions d'utilisation","en fin de pouvoir utiliser l'applicatio accepter les conditions d'utilisation"]

  const UserValidationContratPage({
    super.key,
    required this.onAction,
    required this.configurations,
    required this.rgpd,
  });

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
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
    return Scaffold(
      // Fond de la page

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

          /// Carte flottante
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children:[
                Container(
                    child: SvgPicture.asset(
                    'assets/images/logos/logo2.svg',
                    width: 150,
                    height: 150,
                    ),
                ),
                const SizedBox(height: 30),
                Container(
                  width: 320,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color:  theme.colorScheme.surface,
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

                      ///  ComboBox avec décor
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          gradient: LinearGradient(
                            colors: [Color(0xFFE3F2FD),colors.surfaceVariant, colors.secondary,],
                          ),
                        ),
                        child: Column(
                          // =============================   Conditions d'utilisation   ====================
                          children: [
                            CheckboxListTile(
                              title: const Text(
                                "Accepter conditions d'utilisation",
                                maxLines: 1,
                              ),
                              
                              value: acceptUserTerms,
                              onChanged: (value) {
                                setState(() {
                                  acceptUserTerms = value!;
                                });
                              },
                            ),
                            ExpansionTile(
                              title: Text(
                                widget.rgpd[0],
                                
                              ),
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
                                  child: Text(widget.rgpd[0]),
                                ),
                              ],
                            ),
                            //  =========================== Politique de Confidentialiter   ===================
                            CheckboxListTile(
                              title: const Text(
                                "Accepter Politique de Confidentialiter",
                                maxLines: 1,
                              ),
                              value: acceptPolitqueConf,
                              onChanged: (value) {
                                setState(() {
                                  acceptPolitqueConf = value!;
                                });
                              },
                            ),
                            ExpansionTile(
                              title: Text(
                                widget.rgpd[1],
                              ),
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
                                  child: Text(widget.rgpd[1]),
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
                            onPressed: !(acceptUserTerms && acceptPolitqueConf)
                                ? null
                                : () {
                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                        builder: (c) =>
                                            widget.onAction(widget.configurations),
                                      ),
                                      (route) => false,
                                    );
                                  },
                            child: const Text("Terminer"),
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
