import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Home/Examens/Application/usecase/usecase_Examen.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Home/Examens/Domainr/Entite/type_evaluation_enum.dart';

class ExamensWidget extends StatelessWidget {
  final ExamensEntiter examen;
  final UsecaseExamens usecaseExamen;
  final VoidCallback? onTap;

  const ExamensWidget({
    super.key,
    required this.examen,
    required this.usecaseExamen,
    this.onTap,
  });

  IconData _icon(TypeEvaluationEnum type) {
    switch (type) {
      case TypeEvaluationEnum.CC:
        return Icons.folder_open;
      case TypeEvaluationEnum.SN:
        return Icons.wallet;
      case TypeEvaluationEnum.SR:
        return Icons.archive;
      case TypeEvaluationEnum.TP:
        return Icons.handyman;
      case TypeEvaluationEnum.R:
        return Icons.bookmark_outline_sharp;
    }
  }

  Color _color(TypeEvaluationEnum type) {
    switch (type) {
      case TypeEvaluationEnum.TP:
        return Colors.blue;
      case TypeEvaluationEnum.CC:
        return const Color.fromARGB(255, 42, 218, 39);
      case TypeEvaluationEnum.SN:
        return const Color.fromARGB(255, 212, 230, 14);
      case TypeEvaluationEnum.SR:
        return Colors.orange;
      case TypeEvaluationEnum.R:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children:[
              Row(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        // backgroundImage: AssetImage(
                        //   examen.getPhotoEnseignant(),
                        // ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        examen.getNomEnseignant() + " " + examen.getPrenomEnseignant(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 64),
                  Text(
                    "${examen.date.day}-${examen.date.month}-${examen.date.year}    ${examen.date.hour}:${examen.date.minute}",
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              Row(
                children: [

                  // ICON
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _color(examen.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _icon(examen.type),
                      color: _color(examen.type),
                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // TEXTE CENTRÉ
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          examen.libelle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          examen.description,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                      ],
                    ),
                  ),
                  IconButton(onPressed: (){}, icon: Icon(
                    Icons.file_upload,
                      color: Color.fromARGB(255, 211, 192, 16),
                    ),
                  ),


                  // MENU 3 POINTS
                  // PopupMenuButton<String>(
                  //   onSelected: (value) async {
                  //     if (value == 'edit') {

                  //     } else if (value == 'expoter') {
                  //         // final tempDir = await getApplicationSupportDirectory();
                  //         // final file = File('${tempDir.path}/docs_tech/Cours_UML.pdf');
                  //         // await FileExporter.exportFile(file);

                  //       } else if (value == 'delete') {
                  //         // String nom = widget.ue.getCodeUe() + ": " + widget.ue.getNomUe();
                  //         // bool confirme = await CoreDialog.showConfirmationDialog(context: context, title: "Suppression d'une section", message: "Vous etes sur le point de supprimer '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",);
                  //         // if (confirme) {
                  //         //   // await widget.deleteUe.execute(widget.ue.getId());
                  //         //   // if (widget.onDelete != null) {
                  //         //   //   widget.onDelete!(widget.ue.getId());
                  //         //   }
                  //         //   CoreSnackbar .showMessage(context, "${nom} supprimer", isSuccess: true);
                  //         // }else{
                  //         //   CoreSnackbar.showMessage(context, "suppression annulee", isSuccess: false);
                  //         // }
                  //     }
                  //   },
                  //   itemBuilder: (context) => [
                  //     const PopupMenuItem(
                  //       value: 'expoter',
                  //       child: Row(
                  //         children: [
                  //           Icon(Icons.file_upload, color: Color.fromARGB(255, 211, 192, 16)),
                  //           SizedBox(width: 8),
                  //           Text('Exporter'),
                  //         ],
                  //       ),
                  //     ),
                  //     const PopupMenuItem(
                  //       value: 'edit',
                  //       child: Row(
                  //         children: [
                  //           Icon(Icons.edit, color: Colors.blue),
                  //           SizedBox(width: 8),
                  //           Text('Modifier'),
                  //         ],
                  //       ),
                  //     ),
                  //     const PopupMenuItem(
                  //       value: 'delete',
                  //       child: Row(
                  //         children: [
                  //           Icon(Icons.delete, color: Colors.red),
                  //           SizedBox(width: 8),
                  //           Text('Supprimer'),
                  //         ],
                  //       ),
                  //     ),
                  //   ],
                  // )
                ],
          ),])
        ),
      ),
    );
  }
}





