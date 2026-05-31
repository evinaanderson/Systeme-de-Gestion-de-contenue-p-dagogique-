// ═══════════════════════════════════════════════════════════════════
// PAGE 4 — Sélection du niveau + saisie du matricule
// Modifications :
//   • Toujours liste scrollable
//   • Problème clavier résolu :
//       - resizeToAvoidBottomInset: true  → le Scaffold recule quand le clavier
//         monte, évitant le RenderFlex overflow
//       - SingleChildScrollView autour du contenu → tout reste accessible
//       - GestureDetector + FocusScope.unfocus() → ferme le clavier en
//         tapant hors du champ
//       - Le champ matricule n'est plus désactivé ; on déplace le focus
//         automatiquement vers le champ après sélection du niveau
// ═══════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';
import 'package:sgcp/feature/user/user/Application/utils/validators.dart';

class UserChooseNiveauPage extends StatefulWidget {
  final Widget Function(Map<String, Object?> configurations) onAction;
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
  NiveauModelIntegraation? selectedNiveau;
  final TextEditingController matriculeController = TextEditingController();

  // FocusNode pour déplacer le focus automatiquement après sélection du niveau
  final FocusNode _matriculeFocus = FocusNode();

  @override
  void dispose() {
    matriculeController.dispose();
    _matriculeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      // Ferme le clavier quand on tape ailleurs
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // ← Clé principale : le Scaffold se redimensionne quand le clavier monte
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.surface, colors.secondary, colors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // SingleChildScrollView : tout le contenu reste accessible
            // même quand le clavier occupe la moitié de l'écran
            SafeArea(
              child: SingleChildScrollView(
                // reverse: true pousse le contenu vers le haut quand le
                // clavier apparaît, gardant le champ actif visible
                reverse: false,
                padding: EdgeInsets.only(
                  top: 32,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 32,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/images/logos/logo2.svg',
                      width: 200,
                      height: 200,
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: Container(
                        width: 320,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(25),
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
                            const Text(
                              "Veuillez sélectionner le niveau",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 25),

                            // Toujours liste scrollable
                            widget.niveaux.isEmpty
                                ? _buildEmpty(theme)
                                : _buildListeScrollable(theme, colors),

                            const SizedBox(height: 20),

                            // ── Champ matricule ──────────────────────────
                            // Toujours actif ; un hint explique l'ordre
                            TextFormField(
                              controller: matriculeController,
                              focusNode: _matriculeFocus,
                              // Désactivé uniquement si aucun niveau n'est sélectionné
                              enabled: selectedNiveau != null,
                              validator: (v) =>
                                  Validators.validateMatricule(v ?? ''),
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) =>
                                  FocusScope.of(context).unfocus(),
                              decoration: InputDecoration(
                                labelText: 'Matricule',
                                prefixIcon: const Icon(Icons.key),
                                hintText: selectedNiveau == null
                                    ? 'Sélectionnez d\'abord votre niveau'
                                    : 'Entrez votre matricule',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: selectedNiveau == null,
                                fillColor: selectedNiveau == null
                                    ? colors.onSurface.withOpacity(0.06)
                                    : null,
                              ),
                            ),

                            const SizedBox(height: 30),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Précédent"),
                                ),
                                ElevatedButton(
                                  onPressed: selectedNiveau == null ? null : _onSuivant,
                                  style: ElevatedButton.styleFrom(
                                    disabledBackgroundColor: colors.primary.withOpacity(0.3),
                                    disabledForegroundColor: colors.onPrimary.withOpacity(0.5),
                                  ),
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(Icons.school_outlined,
              size: 48,
              color: theme.colorScheme.onSurface.withOpacity(0.3)),
          const SizedBox(height: 12),
          Text(
            "Aucun niveau enregistré\npour le moment.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildListeScrollable(ThemeData theme, ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${widget.niveaux.length} niveau(x) disponible(s)",
          style: theme.textTheme.bodySmall
              ?.copyWith(color: colors.onSurface.withOpacity(0.5)),
        ),
        const SizedBox(height: 8),
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: colors.outline.withOpacity(0.3)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: ListView.separated(
              itemCount: widget.niveaux.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: colors.outline.withOpacity(0.2)),
              itemBuilder: (context, index) {
                final niv = widget.niveaux[index];
                final isSelected = selectedNiveau?.id == niv.id;
                return InkWell(
                  onTap: () {
                    setState(() => selectedNiveau = niv);
                    // Déplace automatiquement le focus sur le champ matricule
                    Future.delayed(
                      const Duration(milliseconds: 100),
                      () => FocusScope.of(context)
                          .requestFocus(_matriculeFocus),
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    color: isSelected
                        ? colors.primary.withOpacity(0.12)
                        : Colors.transparent,
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: isSelected
                              ? colors.primary
                              : colors.onSurface.withOpacity(0.4),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            niv.nom,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? colors.primary
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle,
                              size: 18, color: colors.primary),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (selectedNiveau != null) ...[
          const SizedBox(height: 10),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.school, size: 16, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedNiveau!.nom,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _onSuivant() async {
    if (selectedNiveau == null) return;
    FocusScope.of(context).unfocus(); // ferme le clavier avant la navigation
    final conf = {
      ...widget.configurations,
      'niveau': selectedNiveau!,
      'matricule': matriculeController.text.trim(),
    };
    if (!mounted) return;
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.onAction(conf),
      ),
    );
  }
}















































// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:sgcp/feature/user/Integration/infrastructure/model/niveau_model_integraation.dart';
// import 'package:sgcp/feature/user/user/Application/utils/validators.dart';

// class UserChooseNiveauPage extends StatefulWidget {
//   final Widget Function(Map<String, Object?> configurations) onAction;

//   final Map<String, Object?> configurations;

//   final List<NiveauModelIntegraation> niveaux;

//   const UserChooseNiveauPage({
//     super.key,
//     required this.niveaux,
//     required this.configurations,
//     required this.onAction,
//   });

//   @override
//   State<UserChooseNiveauPage> createState() => _UserChooseNiveauPageState();
// }

// class _UserChooseNiveauPageState extends State<UserChooseNiveauPage> {
//   NiveauModelIntegraation? selectedNiveau;
//   final TextEditingController matriculeController = TextEditingController();

//   static const int _seuilScrollable = 4;

//   @override
//   Widget build(BuildContext context) {
//     final bool listeExhaustive = widget.niveaux.length > _seuilScrollable;
//     final theme = Theme.of(context);
//     final colors = theme.colorScheme;
//     return Scaffold(
//       // Fond de la page
//       body: Stack(
//         children: [
//           // Background décoratif
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [colors.surface, colors.secondary, colors.primary],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//           ),

//           /// carte flottante
//           Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   child: SvgPicture.asset(
//                     'assets/images/logos/logo2.svg',
//                     width: 200,
//                     height: 200,
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//                 Container(
//                   width: 320,
//                   padding: const EdgeInsets.all(20),

//                   decoration: BoxDecoration(
//                     color: theme.colorScheme.surface,
//                     borderRadius: BorderRadius.circular(25),

//                     // Ombre = effet flottant
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.2),
//                         blurRadius: 20,
//                         offset: const Offset(0, 10),
//                       ),
//                     ],
//                   ),

//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       ///  Titre
//                       const Text(
//                         "Veuillez sélectionner le niveau",
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),

//                       const SizedBox(height: 25),

//                         // ── Choix du widget selon la taille ───
//                         widget.niveaux.isEmpty
//                             ? _buildEmpty(theme)
//                             : listeExhaustive
//                                 ? _buildListeScrollable(theme, colors)
//                                 : _buildDropdown(theme, colors),

//                       // /// 🎓 ComboBox avec décor
//                       // Container(
//                       //   padding: const EdgeInsets.symmetric(horizontal: 12),
//                       //   decoration: BoxDecoration(
//                       //     borderRadius: BorderRadius.circular(15),
//                       //     gradient: LinearGradient(
//                       //       colors: [
//                       //         Color(0xFFE3F2FD),
//                       //         colors.surfaceVariant,
//                       //         colors.secondary,
//                       //       ],
//                       //     ),
//                       //   ),
//                       //   child: DropdownButtonFormField<NiveauModelIntegraation>(
//                       //     value: selectedNiveau,
//                       //     decoration: const InputDecoration(
//                       //       border: InputBorder.none,
//                       //     ),
//                       //     hint: Text(
//                       //       "Votre niveau",
//                       //       style: theme.textTheme.bodyMedium,
//                       //     ),
//                       //     items: widget.niveaux.map((u) {
//                       //       return DropdownMenuItem(
//                       //         value: u,
//                       //         child: Text(u.nom),
//                       //       );
//                       //     }).toList(),
//                       //     onChanged: (value) {
//                       //       setState(() {
//                       //         selectedNiveau = value;
//                       //       });
//                       //     },
//                       //   ),
//                       // ),

//                       const SizedBox(height: 20),

//                       /// =========================
//                       /// MATRICULE
//                       /// =========================
//                       TextFormField(
//                         controller: matriculeController,
//                         enabled:
//                             selectedNiveau !=
//                             null, // ← bloqué tant que niveau non sélectionné
//                         validator: (value) =>
//                             Validators.validateMatricule(value ?? ""),
//                         decoration: InputDecoration(
//                           labelText: 'Matricule',
//                           prefixIcon: const Icon(Icons.key),
//                           hintText: selectedNiveau == null
//                               ? 'Sélectionnez d\'abord votre niveau'
//                               : 'Entrez votre matricule',
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           filled: selectedNiveau == null,
//                           fillColor: selectedNiveau == null
//                               ? Colors.grey.withOpacity(0.15)
//                               : null,
//                         ),
//                       ),

//                       const SizedBox(height: 30),

//                       /// 🔘 Boutons
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           ElevatedButton(
//                             onPressed: () {
//                               Navigator.pop(context);
//                             },
//                             child: const Text("Précédent"),
//                           ),

//                           ElevatedButton(
//                             onPressed: selectedNiveau == null
//                                 ? null
//                                 : _onSuivant,
//                             child: const Text("Suivant"),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmpty(ThemeData theme) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 24),
//       child: Column(
//         children: [
//           Icon(
//             Icons.school_outlined,
//             size: 48,
//             color: theme.colorScheme.onSurface.withOpacity(0.3),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             "Aucune université enregistrée\npour le moment.",
//             textAlign: TextAlign.center,
//             style: theme.textTheme.bodyMedium?.copyWith(
//               color: theme.colorScheme.onSurface.withOpacity(0.5),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//   // ============================================================
//   // WIDGET — Liste scrollable (liste exhaustive > _seuilScrollable)
//   // ============================================================
//   Widget _buildListeScrollable(ThemeData theme, ColorScheme colors) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Indicateur visuel que la liste est scrollable
//         Text(
//           "${widget.niveaux.length} universités disponibles",
//           style: theme.textTheme.bodySmall?.copyWith(
//             color: colors.onSurface.withOpacity(0.5),
//           ),
//         ),

//         const SizedBox(height: 8),

//         // Liste scrollable avec hauteur fixe
//         Container(
//           height: 220, // hauteur fixe → scroll activé
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(15),
//             border: Border.all(
//               color: colors.outline.withOpacity(0.3),
//             ),
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(15),
//             child: ListView.separated(
//               itemCount: widget.niveaux.length,
//               separatorBuilder: (_, __) => Divider(
//                 height: 1,
//                 color: colors.outline.withOpacity(0.2),
//               ),
//               itemBuilder: (context, index) {
//                 final uni = widget.niveaux[index];
//                 final isSelected = selectedNiveau?.id == uni.id;

//                 return InkWell(
//                   onTap: () => setState(() => selectedNiveau = uni),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 12,
//                     ),
//                     color: isSelected
//                         ? colors.primary.withOpacity(0.12)
//                         : Colors.transparent,
//                     child: Row(
//                       children: [
//                         // Icône sélection
//                         Icon(
//                           isSelected
//                               ? Icons.radio_button_checked
//                               : Icons.radio_button_unchecked,
//                           size: 20,
//                           color: isSelected
//                               ? colors.primary
//                               : colors.onSurface.withOpacity(0.4),
//                         ),
//                         const SizedBox(width: 12),
//                         // Nom université
//                         Expanded(
//                           child: Text(
//                             uni.nom,
//                             style: theme.textTheme.bodyMedium?.copyWith(
//                               fontWeight: isSelected
//                                   ? FontWeight.bold
//                                   : FontWeight.normal,
//                               color: isSelected
//                                   ? colors.primary
//                                   : colors.onSurface,
//                             ),
//                           ),
//                         ),
//                         // Coche si sélectionné
//                         if (isSelected)
//                           Icon(
//                             Icons.check_circle,
//                             size: 18,
//                             color: colors.primary,
//                           ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ),

//         // Afficher la sélection en cours
//         if (selectedNiveau != null) ...[
//           const SizedBox(height: 10),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             decoration: BoxDecoration(
//               color: colors.primary.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Row(
//               children: [
//                 Icon(Icons.school, size: 16, color: colors.primary),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     selectedNiveau!.nom,
//                     style: theme.textTheme.bodySmall?.copyWith(
//                       color: colors.primary,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//     // ============================================================
//   // WIDGET — Dropdown (liste courte ≤ _seuilScrollable)
//   // ============================================================
//   Widget _buildDropdown(ThemeData theme, ColorScheme colors) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         gradient: LinearGradient(
//           colors: [
//             const Color(0xFFE3F2FD),
//             colors.surfaceVariant,
//             colors.secondary,
//           ],
//         ),
//       ),
//       child: DropdownButtonFormField<NiveauModelIntegraation>(
//         dropdownColor: theme.colorScheme.surface,
//         decoration: const InputDecoration(border: InputBorder.none),
//         hint: Text(
//           "Choisir une université",
//           style: theme.textTheme.bodyMedium,
//         ),
//         value: selectedNiveau,
//         items: widget.niveaux.map((u) {
//           return DropdownMenuItem(value: u, child: Text(u.nom));
//         }).toList(),
//         onChanged: (value) => setState(() => selectedNiveau = value),
//       ),
//     );
//   }

//   // ============================================================
//   // ACTION — Bouton Suivant
//   // ============================================================
//   Future<void> _onSuivant() async {
//     if (selectedNiveau == null) return;

//     final conf = {
//       ...widget.configurations,
//       'niveau': selectedNiveau!,
//       'matricule': matriculeController.text
//           .trim(),
//     };

//     if (!mounted) return;

//     Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (_, __, ___) =>
//                 widget.onAction(conf),
//           ),
//         );
//   }
// }
