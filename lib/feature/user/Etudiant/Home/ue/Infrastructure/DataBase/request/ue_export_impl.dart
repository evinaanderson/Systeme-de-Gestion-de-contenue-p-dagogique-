import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Etudiant/Home/ue/Domain/repositories/ue_export_repositories.dart';

class UeExportImpl extends UeExportRepositories {
  @override
  Future<bool> exportFile(UeEntite ue) async {
    try {
      // 1. Définir le nom du fichier (Nom + CodeUE)
      final String fileName = "${ue.getNomUe()}_${ue.getCodeUe()}".replaceAll(
        ' ',
        '_',
      );

      // 2. Récupérer le dossier source de l'UE (folderPath de l'entité)
      final Directory sourceDir = Directory(ue.getFolderPath());
      if (!await sourceDir.exists())
        throw Exception("Le dossier source n'existe pas");

      // 3. Compression en mémoire (Binaire)
      final archive = Archive();
      final List<FileSystemEntity> entities = sourceDir.listSync(
        recursive: true,
      );

      for (var entity in entities) {
        final String path = entity.path.substring(sourceDir.path.length + 1);
        if (entity is File) {
          final List<int> bytes = await entity.readAsBytes();
          archive.addFile(ArchiveFile(path, bytes.length, bytes));
        } else {
          // Pour conserver la hiérarchie des dossiers vides
          archive.addFile(ArchiveFile("$path/", 0, []));
        }
      }

      // Encodage en format ZIP
      final List<int>? zipData = ZipEncoder().encode(archive);
      if (zipData == null) return false;

      // 4. Demander à l'utilisateur où sauvegarder (Ex: Dossier Download)
      String? selectedDirectory =
          await FilePicker.getDirectoryPath(); // .getDirectoryPath();

      if (selectedDirectory != null) {
        final File outputFile = File("$selectedDirectory/$fileName.zip");

        // 5. Écriture binaire vers la mémoire interne
        await outputFile.writeAsBytes(zipData);
        return true;
      }

      return false; // Annulé par l'utilisateur
    } catch (e) {
      print("Erreur export: $e");
      return false;
    }
  }
}
