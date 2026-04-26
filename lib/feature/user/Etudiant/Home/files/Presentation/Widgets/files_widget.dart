import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Core/Service/file_get_icons_service.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Application/usecase/usecase_data_file.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/Entite/file_entiter.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Presentation/Widgets/Dialog/dialog.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Presentation/Widgets/Dialog/snackbar.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/Core/Service/file_get_icons_service.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Application/usecase/usecase_data_file.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Domain/Entite/file_entiter.dart';

// import 'package:open_filex/open_filex.dart';
class FileWidget extends StatelessWidget {
  final FileEntite file;
  final UsecaseDataFile usecaseDataFile;
  final VoidCallback? onTap;

  const FileWidget({
    super.key,
    required this.file,
    required this.usecaseDataFile,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final type = getFileType(file.getPath());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

        // 🔹 ICONE
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: getFileColor(type).withOpacity(0.1),
          child: Icon(
            getFileIcon(type),
            color: getFileColor(type),
            size: 24,
          ),
        ),

        // 🔹 TITRE
        title: Text(
          file.getTitre(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),

        // 🔹 SOUS-TITRE
        subtitle: Text(
          file.getSection(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // TRAILING CORRIGÉ
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [

            // LIKE
            IconButton(
              onPressed: () {
                usecaseDataFile.likeFile(file);
              },
              icon: Icon(
                file.getIsLike()
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: Colors.red,
              ),
            ),

            // MENU
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'open':
                    usecaseDataFile.openFile(file);
                    break;

                  case 'export':
                    usecaseDataFile.exportFile(file);
                    break;

                  case 'edit':
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => usecaseDataFile.goToModifier(file),
                      ),
                    );
                    break;

                  case 'delete':
                    usecaseDataFile.deleteFile(file);
                    break;
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'open',
                  child: Row(
                    children: [
                      Icon(Icons.file_open, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Ouvrir'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'export',
                  child: Row(
                    children: [
                      Icon(Icons.upload_file, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Exporter'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Modifier'),
                    ],
                  ),
                ),
                PopupMenuItem(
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

        // 🔹 TAP
        onTap: () {
          usecaseDataFile.openFile(file);
        },
      ),
    );
  }
}
















// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/dialog/dialog.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Presentation/Widgets/dialog/snackbar.dart';
// import 'package:synergie_tech_doc/Features/User/Home/files/Application/usecase/addFile.dart';
// import 'package:synergie_tech_doc/Features/User/Home/files/Application/usecase/deleteFile.dart';
// import 'package:synergie_tech_doc/Features/User/Home/files/Application/usecase/exportFile.dart';
// import 'package:synergie_tech_doc/Features/User/Home/files/Application/usecase/modifyFile.dart';
// import 'package:synergie_tech_doc/Features/User/Home/files/Application/usecase/openFile.dart';

// import 'package:synergie_tech_doc/Features/User/Home/ues/session/domain/entities/file_entiter.dart';
// import 'package:synergie_tech_doc/Features/User/Core/Tools/filesTools.dart';



  // final OpenFile openFile;
  // final ExportFile exportFile;
  // final AddFile addFile;
  // final DeleteFile deleteFile;
  // final ModifyFile modifyFile;
  // final Function(int id) onDelete;

    // required this.openFile,
    // required this.exportFile,
    // required this.addFile,
    // required this.deleteFile,
    // required this.modifyFile,
    // required this.onDelete