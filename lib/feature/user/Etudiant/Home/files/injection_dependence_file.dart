
import 'package:sgcp/feature/user/Etudiant/Home/files/Application/usecase/usecase_data_file.dart';
import 'package:sgcp/feature/user/Etudiant/Home/files/Infrastructure/data/file_data_impl.dart';

class InjectionUsecaseFile {
  static late UsecaseDataFile usecaseDataFile;

  static void init() {
    final fileGetAllRepo = FileGetAllImpl();
    final fileLikeRepo = FileGetAllLikeImple();
    final fileAddRepo = FileAddImpl();
    final fileDeleteRepo = FileDeleteImpl();
    final fileUpdateRepo = FileUpdateImpl();
    final fileExportRepo = ExporrtFileImpl();
    final openFileRepo = OpenFileImpl();
    final likeDeLikeRepo = LikeDeLikeImpl();
    final fileGetAllRecentRepo = FileGetAllRecentImpl();
    final fileGetAllImplemete = FileGetAllImplemete();
    // final fileAllForSectionRepositories = FileGetAllImpl(); // Réutilisé pour exemple
    // final fileServiceRepo = FileGetAllImpl(); // Réutilisé pour exemple

    usecaseDataFile = UsecaseDataFile(
      fileGetAllForRepositories: fileGetAllRepo,
      fileLikeRepositories: fileLikeRepo,
      fileAddRepositories: fileAddRepo,
      fileDeleteRepositories: fileDeleteRepo,
      fileUpdateRepositories: fileUpdateRepo,
      exportFileRepositories: fileExportRepo,
      openFileRepositories: openFileRepo,
      likeDeLikeRepositories: likeDeLikeRepo,
      fileGetAllRecentRepositories: fileGetAllRecentRepo,
      fileGetAll:  fileGetAllImplemete,
      // fileAllForSectionRepositories: fileAllForSectionRepo,
      // fileServiceRepositories: fileServiceRepo,
    );
  }
}
