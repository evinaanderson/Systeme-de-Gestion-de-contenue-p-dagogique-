import 'package:flutter/material.dart';
import 'package:sgcp/feature/user/Etudiant/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/repositories/file_repositories.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Presentation/Pages/forms_update_file_page.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/Entite/groupes_entiter.dart';

class UsecaseDataFile {

  final FileGetAllForAttributsRepositories fileGetAllForRepositories;
  final FileAddRepositories fileAddRepositories;
  final FileLikeRepositories fileLikeRepositories;
  final FileDeleteRepositories fileDeleteRepositories;
  final OpenFileRepositories openFileRepositories;
  final ExportFileRepositories exportFileRepositories;
  final FileUpdateRepositories fileUpdateRepositories;
  final LikeDeLikeRepositories likeDeLikeRepositories;
  final FileGetAllRecentRepositories fileGetAllRecentRepositories;
  final GetAllFile fileGetAll;

  UsecaseDataFile({
    required this.fileGetAllForRepositories,
    required this.fileAddRepositories,
    required this.fileLikeRepositories,
    required this.fileDeleteRepositories,
    required this.openFileRepositories,
    required this.exportFileRepositories,
    required this.fileUpdateRepositories,
    required this.likeDeLikeRepositories,
    required this.fileGetAllRecentRepositories, 
    required this.fileGetAll,
  });

  void openFile(FileEntite file) {
    openFileRepositories.openFile(file);
  }
//=====================   optenir tout les fichier celon la caegories     ===================

  Future<List<FileEntite>> getAllFileForSousGroupe(GroupesEntiter ge) async {
    return fileGetAll.getAllFileForSousGroupe(ge);
  }

  Future<List<FileEntite>> getAllFileForExamens(ExamensEntiter exam) async {
      return fileGetAll.getAllFileForExamens(exam);
  }

  Future<List<FileEntite>> getAllFileFo(Cours cour) async {
    return fileGetAll.getAllFileForCours(cour);
  }

//===========================================================================================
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

  Future<List<FileEntite>> getAllRecent() async {
    return await fileGetAllRecentRepositories.getAllRecent();
  }

  Future<List<FileEntite>> getAllFavorite() async {
    return await fileLikeRepositories.getAllFileForLike();
  }

  List<FileEntite> filterFilesByType(List<FileEntite> files, String type) {
    switch (type.toLowerCase()) {
      case 'document':
        return files
            .where(
              (f) =>
                  f.getPath().endsWith('.pdf') || f.getPath().endsWith('.docx'),
            )
            .toList();
      case 'audio':
        return files
            .where(
              (f) =>
                  f.getPath().endsWith('.mp3') || f.getPath().endsWith('.wav'),
            )
            .toList();
      case 'image':
        return files
            .where(
              (f) =>
                  f.getPath().endsWith('.jpeg') || f.getPath().endsWith('.png'),
            )
            .toList();
      case 'video':
        return files
            .where(
              (f) =>
                  f.getPath().endsWith('.mp4') || f.getPath().endsWith('.mov'),
            )
            .toList();
      case 'archive':
        return files
            .where(
              (f) =>
                  f.getPath().endsWith('.zip') || f.getPath().endsWith('.rar'),
            )
            .toList();
      case 'autre':
        return files
            .where(
              (f) =>
                  !f.getPath().endsWith('.pdf') &&
                  !f.getPath().endsWith('.docx') &&
                  !f.getPath().endsWith('.mp3') &&
                  !f.getPath().endsWith('.wav') &&
                  !f.getPath().endsWith('.mp4') &&
                  !f.getPath().endsWith('.mov') &&
                  !f.getPath().endsWith('.zip') &&
                  !f.getPath().endsWith('.rar'),
            )
            .toList();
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
