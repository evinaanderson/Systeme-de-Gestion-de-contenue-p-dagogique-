// ============================================================
// groupe_widget.dart — SGCP v5
// Ajout : action "Modifier" dans le menu contextuel
//         → ouvre FormsUpdateGroupe avec les valeurs du groupe
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';

class GroupeWidget extends StatelessWidget {
  final GroupesEntiter groupe;
  final UsecaseGroupe  usecaseGroupe;
  final VoidCallback?  onTap;
  /// Appelé après modification ou suppression pour rafraîchir la liste parente
  final VoidCallback?  onRefresh;

  const GroupeWidget({
    super.key,
    required this.groupe,
    required this.usecaseGroupe,
    this.onTap,
    this.onRefresh,
  });

  // ── Image : chemin absolu ou asset ──────────────────────
  Widget _buildImage(String imagePath) {
    const double size = 52;
    const radius      = BorderRadius.all(Radius.circular(10));

    if (imagePath.startsWith('/') || imagePath.startsWith('file://')) {
      final file = imagePath.startsWith('file://')
          ? File(imagePath.replaceFirst('file://', ''))
          : File(imagePath);
      return ClipRRect(
        borderRadius: radius,
        child: Image.file(
          file,
          width:        size,
          height:       size,
          fit:          BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultImage(size, radius),
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        imagePath.isNotEmpty
            ? imagePath
            : 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
        width:        size,
        height:       size,
        fit:          BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultImage(size, radius),
      ),
    );
  }

  Widget _defaultImage(double size, BorderRadius radius) => ClipRRect(
    borderRadius: radius,
    child: Image.asset(
      'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
      width:  size,
      height: size,
      fit:    BoxFit.cover,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final imagePath = groupe.getImage();

    return Card(
      elevation: 3,
      margin:    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape:     RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap:        onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // ── Image ──────────────────────────────────
              _buildImage(imagePath),
              const SizedBox(width: 12),

              // ── Texte ──────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      groupe.getTitre(),
                      maxLines:  1,
                      overflow:  TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (groupe.getDescription().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        groupe.getDescription(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.folder_outlined,
                            size: 13, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Text(
                          '${groupe.getNombreSousGroupe()} sous-groupe(s)',
                          style: TextStyle(
                            fontSize: 11,
                            color:    Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Menu ───────────────────────────────────
              PopupMenuButton<String>(
                onSelected: (value) => _onMenuSelected(value, context),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'modifier',
                    child: _MenuRow(Icons.edit_outlined,  Colors.blue,   'Modifier'),
                  ),
                  PopupMenuItem(
                    value: 'export',
                    child: _MenuRow(Icons.upload_outlined, Colors.orange, 'Exporter'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: _MenuRow(Icons.delete_outline,  Colors.red,    'Supprimer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onMenuSelected(String value, BuildContext context) async {
    switch (value) {
      case 'modifier':
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => usecaseGroupe.goToUpdateGroupePage(groupe),
          ),
        );
        if (result == true) onRefresh?.call();
        break;

      case 'export':
        await usecaseGroupe.exporterGroupe(groupe, context);
        break;

      case 'delete':
        await usecaseGroupe.deleteGroupe(groupe, context);
        onRefresh?.call();
        break;
    }
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   label;
  const _MenuRow(this.icon, this.color, this.label);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 8),
      Text(label),
    ],
  );
}
























// // ============================================================
// // groupe_widget.dart — SGCP v4
// // Correction :
// //   - L'image du groupe peut être :
// //       1. Un chemin absolu local (/data/user/0/...) → Image.file()
// //       2. Un asset Flutter (assets/...) → Image.asset()
// //   - Jamais Image.asset() sur un chemin absolu → erreur "Unable to load asset"
// // ============================================================

// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:sgcp/feature/user/Home/groupe/Application/usecase/usecase_groupe.dart';
// import 'package:sgcp/feature/user/Home/groupe/Domain/Entite/groupes_entiter.dart';

// class GroupeWidget extends StatelessWidget {
//   final GroupesEntiter groupe;
//   final UsecaseGroupe  usecaseGroupe;
//   final VoidCallback?  onTap;

//   const GroupeWidget({
//     super.key,
//     required this.groupe,
//     required this.usecaseGroupe,
//     this.onTap,
//   });

//   // ── Choix du widget image selon le type de chemin ─────────
//   Widget _buildImage(String imagePath) {
//     const double size = 52;
//     const radius      = BorderRadius.all(Radius.circular(10));

//     // Chemin absolu → fichier local
//     if (imagePath.startsWith('/') || imagePath.startsWith('file://')) {
//       final file = imagePath.startsWith('file://')
//           ? File(imagePath.replaceFirst('file://', ''))
//           : File(imagePath);

//       return ClipRRect(
//         borderRadius: radius,
//         child: Image.file(
//           file,
//           width:  size,
//           height: size,
//           fit:    BoxFit.cover,
//           errorBuilder: (_, __, ___) => _defaultImage(size, radius),
//         ),
//       );
//     }

//     // Asset Flutter (assets/...)
//     return ClipRRect(
//       borderRadius: radius,
//       child: Image.asset(
//         imagePath.isNotEmpty
//             ? imagePath
//             : 'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
//         width:  size,
//         height: size,
//         fit:    BoxFit.cover,
//         errorBuilder: (_, __, ___) => _defaultImage(size, radius),
//       ),
//     );
//   }

//   Widget _defaultImage(double size, BorderRadius radius) {
//     return ClipRRect(
//       borderRadius: radius,
//       child: Image.asset(
//         'assets/images/default/Etudiant/DefaultGroupe/Groupe.jpeg',
//         width:  size,
//         height: size,
//         fit:    BoxFit.cover,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final imagePath = groupe.getImage();

//     return Card(
//       elevation: 3,
//       margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(14),
//         onTap: onTap,
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: Row(
//             children: [

//               // ── Image ──────────────────────────────────────
//               _buildImage(imagePath),

//               const SizedBox(width: 12),

//               // ── Texte ──────────────────────────────────────
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       groupe.getTitre(),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     if (groupe.getDescription().isNotEmpty) ...[
//                       const SizedBox(height: 3),
//                       Text(
//                         groupe.getDescription(),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: Theme.of(context).textTheme.bodySmall,
//                       ),
//                     ],
//                     const SizedBox(height: 4),
//                     // Badge nombre de sous-groupes
//                     Row(
//                       children: [
//                         Icon(Icons.folder_outlined,
//                             size: 13, color: Colors.grey.shade500),
//                         const SizedBox(width: 4),
//                         Text(
//                           "${groupe.getNombreSousGroupe()} sous-groupe(s)",
//                           style: TextStyle(
//                             fontSize: 11,
//                             color: Colors.grey.shade500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               // ── Menu ───────────────────────────────────────
//               PopupMenuButton<String>(
//                 onSelected: (value) {
//                   switch (value) {
//                     case 'export':
//                       usecaseGroupe.exporterGroupe(groupe, context,);
//                       break;
//                     case 'delete':
//                       _confirmDelete(context);
//                       break;
//                   }
//                 },
//                 itemBuilder: (_) => const [
//                   PopupMenuItem(
//                     value: 'export',
//                     child: Row(children: [
//                       Icon(Icons.upload_outlined, color: Colors.orange, size: 18),
//                       SizedBox(width: 8),
//                       Text('Exporter'),
//                     ]),
//                   ),
//                   PopupMenuItem(
//                     value: 'delete',
//                     child: Row(children: [
//                       Icon(Icons.delete_outline, color: Colors.red, size: 18),
//                       SizedBox(width: 8),
//                       Text('Supprimer'),
//                     ]),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _confirmDelete(BuildContext context) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Supprimer le groupe ?"),
//         content: Text(
//           '« ${groupe.getTitre()} » et tous ses sous-groupes seront supprimés.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text("Annuler"),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text("Supprimer",
//                 style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//     if (ok == true) usecaseGroupe.deleteGroupe(groupe, context);
//   }
// }
