import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/dialog.dart';
import 'package:sgcp/feature/user/Core/Presentation/Widgets/Dialog/snackbar.dart';
import 'package:sgcp/feature/user/Home/Cours/Application/usecase_cours.dart';
import 'dart:io';

import 'package:sgcp/feature/user/Home/Cours/Domain/Entite/cours_entiter.dart';

class AnciensCours extends StatefulWidget {
  final Cours section;
  final UsecaseCours usecaseCours;
  final VoidCallback? onTap;

  const AnciensCours({
    super.key,
    required this.section,
    required this.usecaseCours,
    this.onTap,
  });

  @override
  State<AnciensCours> createState() => _AnciensCoursState();
}

class _AnciensCoursState extends State<AnciensCours> {
  @override
  Widget build(BuildContext context) {
    final cours = widget.section;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            children: [

              /// =========================
              /// 🧩 ROW 1 : ENSEIGNANT + DATE
              /// =========================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Row(
                    children: [
                      // CircleAvatar(
                      //   radius: 18,
                      //   backgroundImage:
                      //       // AssetImage(cours.getImageEnseignant()),
                      // ),
                      const SizedBox(width: 6),
                      Text(
                        "${cours.getNomEnseignant()} ${cours.getPrenomEnseignant()}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                   _buildStatus(cours.getStatus()),

                  Text(
                    "${cours.getDate().day}/${cours.getDate().month}/${cours.getDate().year}",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// =========================
              /// 🧩 ROW 2 : IMAGE + INFOS
              /// =========================
              Row(
                children: [

                  /// IMAGE DU COURS (IMPORTANT ✔️)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      cours.getImage(),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// TEXTE
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          "${cours.getCodeUe()} : ${cours.getNomUe()}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          cours.getDescription(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  /// STATUS
              /// =========================
              /// 🧩 ROW 3 : ACTIONS
              /// =========================
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [

                      IconButton(
                        icon: const Icon(
                          Icons.file_upload,
                          color: Color.fromARGB(255, 211, 192, 16),
                        ),
                        onPressed: () async {
                          final tempDir =
                              await getApplicationSupportDirectory();
                          final directory =
                              Directory('${tempDir.path}/docs_tech/');
                          // export ici
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await _confirmDelete(context);
                        },
                      ),
                    ],
                  ),
                 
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
          fontSize: 11,
        ),
      ),
    );
  }

  /// =========================
  /// ⚠️ DELETE
  /// =========================
  Future<void> _confirmDelete(BuildContext context) async {
    final cours = widget.section;

    bool confirme = await CoreDialog.showConfirmationDialog(
      context: context,
      title: "Suppression",
      message:
          "Supprimer ${cours.getNomUe()} ?",
    );

    if (confirme) {
      CoreSnackbar.showMessage(
        context,
        "Cours supprimé",
        isSuccess: true,
      );
    } else {
      CoreSnackbar.showMessage(
        context,
        "Suppression annulée",
        isSuccess: false,
      );
    }
  }
}