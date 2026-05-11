import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/dialog.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/snackbar.dart';
import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
// import 'dart:io';

import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';


class SectionWidget extends StatefulWidget {
  final Cours section;
  final UsecaseCours usecaseCours;
  // final Function(int id) onDelete;
  final VoidCallback? onTap;

  SectionWidget({
    super.key,
    required this.section,
    required this.usecaseCours,
    // required this.onDelete,
    this.onTap,

  });

  @override
  _SectionWidgetState createState() => _SectionWidgetState();



}

class _SectionWidgetState extends State<SectionWidget> {

  @override
  Widget build(BuildContext context) {
    final cours = widget.section;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onTap,

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// =========================
              /// 🧩 ROW 1 : INFOS UE
              /// =========================
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// Infos UE
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${cours.getDate().year}-${cours.getDate().month}-${cours.getDate().day}",
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              // backgroundImage: AssetImage(
                              //   // cours.getImageEnseignant(),
                              // ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              cours.getNomEnseignant() + " " + cours.getPrenomEnseignant(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),

                  /// Status
                  _buildStatus(cours.getStatus()),

                  const SizedBox(width: 6),

                  /// Effectif
                  Row(
                    children: const [
                      Icon(Icons.group, size: 18, color: Colors.grey),
                      SizedBox(width: 4),
                      Text("35", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// =========================
              /// 🧩 ROW 2 : IMAGE + PROGRESS
              /// =========================
              Row(
                children: [

                  /// Image cours
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      cours.getImage(),
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// Progression
                  Expanded(
                    child: Column(
                      children: [
                        _buildProgress("Progression", 0.8, Colors.blue),
                        _buildProgress("Absentéisme", 0.0, Colors.red),
                        _buildProgress("Révision", 0.1, Colors.orange),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// =========================
              /// 🧩 ROW 3 : ACTIONS
              /// =========================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [

                  _buildIcon(Icons.verified, Colors.green, () {
                    CoreSnackbar.showMessage(context, "Certification...");
                  }),

                  _buildIcon(Icons.message, Colors.blue, () {
                    CoreSnackbar.showMessage(context, "Message...");
                  }),

                  _buildIcon(Icons.qr_code_scanner, Colors.black, () {
                    CoreSnackbar.showMessage(context, "Scanner QR...");
                  }),

                  _buildIcon(Icons.file_upload, Colors.orange, () {
                    CoreSnackbar.showMessage(context, "Export...");
                  }),

                  _buildIcon(Icons.delete, Colors.red, () async {
                    await _confirmDelete(context);
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// =========================
  /// 🎯 STATUS
  /// =========================
  Widget _buildStatus(int status) {
    final isDone = status != 0;

    final color = isDone ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isDone ? "Terminé" : "En cours",
        style: TextStyle(
          color: color,
          fontSize: 12,
        ),
      ),
    );
  }

  /// =========================
  /// 📊 PROGRESS
  /// =========================
  Widget _buildProgress(String title, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12)),
              Text("${(value * 100).toInt()}%"),
            ],
          ),

          const SizedBox(height: 3),

          LinearProgressIndicator(
            value: value,
          ),
        ],
      ),
    );
  }

  /// =========================
  /// 🔘 ICON BUTTON
  /// =========================
  Widget _buildIcon(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
    );
  }

  /// =========================
  /// ⚠️ DELETE
  /// =========================
  Future<void> _confirmDelete(BuildContext context) async {
    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Suppression",
      message: "Supprimer ce cours ?",
    );

    if (confirme) {
      CoreSnackbar.showMessage(context, "Cours supprimé", isSuccess: true);
    } else {
      CoreSnackbar.showMessage(context, "Suppression annulée", isSuccess: false);
    }
  }
}






















// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/dialog.dart';
// import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/snackbar.dart';
// import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
// import 'dart:io';

// import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';


// class SectionWidget extends StatefulWidget {
//   final Cours section;
//   final UsecaseCours usecaseCours;
//   // final Function(int id) onDelete;
//   final VoidCallback? onTap;

//   SectionWidget({
//     super.key,
//     required this.section,
//     required this.usecaseCours,
//     // required this.onDelete,
//     this.onTap,

//   });

//   @override
//   _SectionWidgetState createState() => _SectionWidgetState();



// }

// class _SectionWidgetState extends State<SectionWidget>{

//   @override
//   Widget build(BuildContext context) {
//     return (Card(
//       elevation: 3,
//       margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(14),
//         onTap: widget.onTap,
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: Column(
//             children:[

//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // IMAGE
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: Image.asset(
//                       widget.section.getImage(),
//                       width: 50,
//                       height: 50,
//                       fit: BoxFit.cover,
//                     ),
//                   ),

//                   const SizedBox(width: 8),

//                   // TEXTE
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           widget.section.getNom() + ":  "+ widget.section.getTitre(),
//                           maxLines: 2,
//                           textAlign: TextAlign.center,
//                           overflow: TextOverflow.ellipsis,
//                           style: Theme.of(context)
//                               .textTheme
//                               .titleMedium
//                               ?.copyWith(fontWeight: FontWeight.w600),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           widget.section.getDescription(),
//                           maxLines: 2,
//                           textAlign: TextAlign.center,
//                           overflow: TextOverflow.ellipsis,
//                           style: Theme.of(context).textTheme.bodySmall,
//                         ),
//                       ],
//                     ),
//                   ),
//                   // MENU
//                   PopupMenuButton<String>(
//                     onSelected: (value) async {
//                       if (value == 'edit') {

//                       } else if (value == 'expoter') {
//                           final tempDir = await getApplicationSupportDirectory();
//                           final directory = Directory('${tempDir.path}/docs_tech/');
//                           // await FileExporter.folderZipper(directory);

//                         } else if (value == 'delete') {
//                           String nom = widget.section.getNom() + ": " + widget.section.getTitre();
//                           bool confirme = await CoreDialog.showConfirmationDialog(context: context, title: "Suppression d'une section", message: "Vous etes sur le point de supprimer '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",);
//                           if (confirme) {
//                             // await widget.deleteSection.execute(widget.section.getId());
//                             // if (widget.onDelete != null) {
//                             //   widget.onDelete!(widget.section.getId());
//                             // }
//                             CoreSnackbar.showMessage(context, "${nom} supprimer", isSuccess: true);
//                           }else{
//                             CoreSnackbar.showMessage(context, "suppression annulee", isSuccess: false);
//                           }
//                         }
//                     },
//                     itemBuilder: (context) => [
//                       const PopupMenuItem(
//                         value: 'expoter',
//                         child: Row(
//                           children: [
//                             Icon(Icons.file_upload, color: Color.fromARGB(255, 211, 192, 16)),
//                             SizedBox(width: 8),
//                             Text('Exporter'),
//                           ],
//                         ),
//                       ),
//                       const PopupMenuItem(
//                         value: 'edit',
//                         child: Row(
//                           children: [
//                             Icon(Icons.edit, color: Colors.blue),
//                             SizedBox(width: 8),
//                             Text('Modifier'),
//                           ],
//                         ),
//                       ),
//                       const PopupMenuItem(
//                         value: 'delete',
//                         child: Row(
//                           children: [
//                             Icon(Icons.delete, color: Colors.red),
//                             SizedBox(width: 8),
//                             Text('Supprimer'),
//                           ],
//                         ),
//                       ),
//                     ],
//                   )
//                 ],
//               ),
//               Row(
//                 children: [
//                   Container(
//                     width: 30,
//                     height: 30,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(12),
//                       image: DecorationImage(
//                         image: AssetImage(
//                           infosProfil.photo.isNotEmpty
//                               ? infosProfil.photo
//                               : 'assets/images/default_user.png',
//                         ),
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   ),
//                   Text(
//                     '${widget.section.enseignant.nom}'
//                   ),
//                   IconButton(
//                     onPressed: () {},
//                     icon: Icon(
//                       Icons.message,
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () {},
//                     icon: Icon(
//                       Icons.message
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: onPressed,
//                     icon: icon
//                   ),
//                 ],
//               )
//           ],
//           )
//         ),
//       ),
//     ));
//   }