import 'package:sgcp/feature/user/Etudiant/Home/Cours/Domain/Entite/cours_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/Examens/Domainr/Entite/examens_Entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Domain/Entite/file_entiter.dart';
import 'package:sgcp/feature/user/Etudiant/Home/groupe/Domain/Entite/groupes_entiter.dart';

abstract class FileGetAllForAttributsRepositories {
  Future<List<FileEntite>> getFileforAttributs(dynamic attrinuts);
}

abstract class FileLikeRepositories {
  Future<List<FileEntite>> getAllFileForLike();
}

abstract class FileGetAllRecentRepositories {
  Future<List<FileEntite>> getAllRecent();
}

abstract class FileAllForSection {
  // Future<List<FileEntite>> getAllForSesction(SessionEntite se);
}

abstract class FileUpdateRepositories {
  Future<bool> update(FileEntite fe);
}

abstract class FileAddRepositories {
  Future<bool> addFile(List<String> fe);
}

abstract class FileDeleteRepositories {
  Future<bool> deleteFile(FileEntite fe);
}

abstract class ExportFileRepositories {
  Future<bool> exportFile(FileEntite fe);
}

abstract class OpenFileRepositories {
  void openFile(FileEntite fe);
}

abstract class LikeDeLikeRepositories {
  void popLike(FileEntite file);

  void pushListLike(FileEntite file);
}

abstract class GetAllFile {
  Future<List<FileEntite>> getAllFileForSousGroupe(GroupesEntiter ge);
  Future<List<FileEntite>> getAllFileForCours(Cours cour);
  Future<List<FileEntite>> getAllFileForExamens(ExamensEntiter exam);

}
