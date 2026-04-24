import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sgcp/feature/user/Home/Core/Presentation/Widgets/Dialog/dialog.dart';
import 'package:sgcp/feature/user/Home/Core/Presentation/Widgets/Dialog/snackbar.dart';
import 'package:sgcp/feature/user/Home/ues/DossierUe/Cours/Application/usecase_cours.dart';
import 'dart:io';

import 'package:sgcp/feature/user/Home/ues/DossierUe/Cours/Domain/Entite/cours_entiter.dart';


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

class _SectionWidgetState extends State<SectionWidget>{

  @override
  Widget build(BuildContext context) {
    return (Card(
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // IMAGE
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  widget.section.getImage(),
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(width: 12),

              // TEXTE
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.section.getNom() + ":  "+ widget.section.getTitre(),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.section.getDescription(),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              // MENU
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {

                  } else if (value == 'expoter') {
                      final tempDir = await getApplicationSupportDirectory();
                      final directory = Directory('${tempDir.path}/docs_tech/');
                      // await FileExporter.folderZipper(directory);

                    } else if (value == 'delete') {
                      String nom = widget.section.getNom() + ": " + widget.section.getTitre();
                      bool confirme = await CoreDialog.showConfirmationDialog(context: context, title: "Suppression d'une section", message: "Vous etes sur le point de supprimer '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",);
                      if (confirme) {
                        // await widget.deleteSection.execute(widget.section.getId());
                        // if (widget.onDelete != null) {
                        //   widget.onDelete!(widget.section.getId());
                        // }
                        CoreSnackbar.showMessage(context, "${nom} supprimer", isSuccess: true);
                      }else{
                        CoreSnackbar.showMessage(context, "suppression annulee", isSuccess: false);
                      }
                    }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'expoter',
                    child: Row(
                      children: [
                        Icon(Icons.file_upload, color: Color.fromARGB(255, 211, 192, 16)),
                        SizedBox(width: 8),
                        Text('Exporter'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Modifier'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Supprimer'),
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    ));
  }


































// import 'package:synergie_tech_doc/Features/User/Home/ues/session/domain/entities/section_entiter.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/ues/DossierUe/Cours/Domain/Entite/cours_entiter.dart';
// // import 'package:synergie_tech_doc/features/ue/domain/repositories/sectionRepositories.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/dialog/dialog.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/dialog/snackbar.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Services/media_store_exporter.dart';
// import 'package:synergie_tech_doc/Features/User/Home/ues/session/Application/usecase/deleteSection.dart';
}