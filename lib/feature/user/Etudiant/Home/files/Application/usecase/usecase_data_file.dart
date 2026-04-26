import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/repositories/file_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Presentation/Pages/forms_update_file_page.dart';
// // import 'package:open_filex/open_filex.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Domain/Entite/file_entiter.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Domain/repositories/file_repositories.dart';
// // import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Domain/repositories/file_service_repositories.dart';
// import 'package:systeme_de_gestion_des_contenus_pedagogiques/feature/user/Home/files/Presentation/Pages/forms_update_file_page.dart';

class UsecaseDataFile {
  FileGetAllForAttributsRepositories fileGetAllForRepositories;
  // FileServiceRepositories fileServiceRepositories;
  // FileAllForSection fileAllForSection;
    // required this.fileAllForSection,
    // required this.fileServiceRepositories,


  FileAddRepositories fileAddRepositories;
  FileLikeRepositories fileLikeRepositories;
  FileDeleteRepositories fileDeleteRepositories;
  FileUpdateRepositories fileUpdateRepositories;
  ExportFileRepositories exportFileRepositories;
  OpenFileRepositories openFileRepositories;
  LikeDeLikeRepositories likeDeLikeRepositories;
  FileGetAllRecentRepositories fileGetAllRecentRepositories;


  UsecaseDataFile({
    required this.fileGetAllForRepositories,
    required this.exportFileRepositories,
    required this.fileAddRepositories,
    required this.fileDeleteRepositories,
    required this.fileLikeRepositories,
    required this.fileUpdateRepositories,
    required this.likeDeLikeRepositories,
    required this.openFileRepositories,
    required this.fileGetAllRecentRepositories,
  });

  void openFile(FileEntite file) {
    openFileRepositories.openFile(file);
  }

  void likeFile(FileEntite file) {
    if (file.getIsLike()) {
      likeDeLikeRepositories.pushListLike(file);
      file.setIsLike();
      return;
    }
    likeDeLikeRepositories.popLike(file);
    file.setIsLike();
  }

  void exportFile(FileEntite file) {}
  Future<void> deleteFile(FileEntite file) async {}
  void modifier(FileEntite file) {}

  Widget goToModifier(FileEntite file) {
    return FormsUpdateFilePage(
      file: file,
      modifierFile: (file) => modifierFile(file),
    );
  }

  Future<void> modifierFile(FileEntite file) async {
    await fileUpdateRepositories.update(file);
    return;
  }
  Future<List<FileEntite>> getAllRecent() async{
    return await fileGetAllRecentRepositories.getAllRecent();
  }
  Future<List<FileEntite>> getAllFavorite() async {
    return await fileLikeRepositories.getAllFileForLike();
  }

  List<FileEntite> filterFilesByType(List<FileEntite> files, String type) {
    switch (type.toLowerCase()) {
      case 'document':
        return files.where((f) => f.getPath().endsWith('.pdf') || f.getPath().endsWith('.docx')).toList();
      case 'audio':
        return files.where((f) => f.getPath().endsWith('.mp3') || f.getPath().endsWith('.wav')).toList();
      case 'video':
        return files.where((f) => f.getPath().endsWith('.mp4') || f.getPath().endsWith('.mov')).toList();
      case 'archive':
        return files.where((f) => f.getPath().endsWith('.zip') || f.getPath().endsWith('.rar')).toList();
      case 'autre':
        return files.where((f) => !f.getPath().endsWith('.pdf') &&
                                    !f.getPath().endsWith('.docx') &&
                                    !f.getPath().endsWith('.mp3') &&
                                    !f.getPath().endsWith('.wav') &&
                                    !f.getPath().endsWith('.mp4') &&
                                    !f.getPath().endsWith('.mov') &&
                                    !f.getPath().endsWith('.zip') &&
                                    !f.getPath().endsWith('.rar')).toList();
      default:
        return files;
    }
  }
}


                //   String nom = widget.file.getTitre();
                //   bool confirme = await CoreDialog.showConfirmationDialog(
                //     context: context,
                //     title: "Suppression d'une section",
                //     message:
                //         "Vous etes sur le point de supprimer '${nom}'. \nCliquez sur Annuler pour annuler ou Confirmer pour supprimer.",
                //   );
                //   if (confirme) {
                //     await widget.usecaseFile.deleteFile(widget.file);
                //     // if (widget.usecaseFile.onDelete != null) {
                //     //   widget.usecaseFile.onDelete!(widget.file);
                //     // }
                //     CoreSnackbar.showMessage(
                //       context,
                //       "$nom supprimer",
                //       isSuccess: true,
                //     );
                //   } else {
                //     CoreSnackbar.showMessage(
                //       context,
                //       "suppression annulee",
                //       isSuccess: false,
                //     );
                //   }
                // }
