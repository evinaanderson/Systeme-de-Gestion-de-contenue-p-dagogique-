import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Application/usecase/usecase_ue.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/entite/ue_entite.dart';

class UeWidget extends StatefulWidget {
  final UeEntite ue;
  final UsecaseUe usecaseUe;
  final VoidCallback? onTap;

  const UeWidget({
    super.key,
    required this.ue,
    required this.usecaseUe,
    required this.onTap,
  });
  @override
  _UeWidgetState createState() => _UeWidgetState();
}

class _UeWidgetState extends State<UeWidget> {
  @override
  Widget build(BuildContext context) {
    return (Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                  widget.ue.getImage(),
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
                      "${widget.ue.getCodeUe()}: ${widget.ue.getNomUe()}",
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.ue.getDescription(),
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
                    widget.usecaseUe.goToUpdateUePage(widget.ue);
                  } else if (value == 'expoter') {
                    widget.usecaseUe.exporterUe(widget.ue, context);
                  } else if (value == 'delete') {
                    widget.usecaseUe.deleteUe(widget.ue, context, () {});
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'expoter',
                    child: Row(
                      children: [
                        Icon(
                          Icons.file_upload,
                          color: Color.fromARGB(255, 211, 192, 16),
                        ),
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
              ),
            ],
          ),
        ),
      ),
    ));
  }
}















// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/dialog/dialog.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/dialog/snackbar.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Services/media_store_exporter.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:synergie_tech_doc/Features/User/Home/ues/ue/Application/usecase/deleteUe.dart';
// import 'dart:io';
// import 'package:synergie_tech_doc/Features/User/Home/ues/session/domain/entities/ue_entiter.dart';

                    // final tempDir = await getApplicationSupportDirectory();
                    // final file = File(
                    //   '${tempDir.path}/docs_tech/Cours_UML.pdf',
                    // );
                    // await FileExporter.exportFile(file);