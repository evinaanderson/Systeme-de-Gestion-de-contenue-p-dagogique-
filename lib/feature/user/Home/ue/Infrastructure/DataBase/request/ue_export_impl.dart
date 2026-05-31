import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/entite/ue_entite.dart';
import 'package:sgcp/feature/user/Home/ue/Domain/repositories/ue_export_repositories.dart';

class UeExportImpl extends UeExportRepositories {


  @override
  Future<bool> exportFile(UeEntite ue) async {
    print(
      "=============================    chemin d'acess a cette ue : ${ue.getFolderPath()}",
    );
    print(
      "=============================    code ue : ${ue.getCodeUe()}",
    );
    print(
      "=============================    nom ue : ${ue.getNomUe()}",
    );
    print(
      "=============================    chemin d'acess a cette en ligne de l'ue : ${ue.folderPathOnline}",
    );
    print(
      "=============================    chemin d'acess de l'image de cette ue : ${ue.localImagePath}",
    );
    print(
      "=============================    chemin d'acess de l'image en ligne cette ue : ${ue.onlineImagePath}",
    );

    try {
      final String fileName =
          "${ue.getNomUe()}_${ue.getCodeUe()}".replaceAll(' ', '_');

      final Directory sourceDir = Directory(ue.getFolderPath());
      
      // ── Debug ──
      print("📁 folderPath: '${ue.getFolderPath()}'");
      print("📁 exists: ${await sourceDir.exists()}");
      
      if (!await sourceDir.exists())
        throw Exception("Dossier introuvable: ${ue.getFolderPath()}");

      final archive = Archive();
      final List<FileSystemEntity> entities =
          sourceDir.listSync(recursive: true);
      print("📄 Fichiers trouvés: ${entities.length}");

      for (var entity in entities) {
        final String path =
            entity.path.substring(sourceDir.path.length + 1);
        if (entity is File) {
          final List<int> bytes = await entity.readAsBytes();
          archive.addFile(ArchiveFile(path, bytes.length, bytes));
        } else {
          archive.addFile(ArchiveFile("$path/", 0, []));
        }
      }

      final List<int>? zipData = ZipEncoder().encode(archive);
      if (zipData == null) throw Exception("Échec encodage ZIP");
      print("🗜️ ZIP encodé: ${zipData.length} bytes");

      String? selectedDirectory = await FilePicker.getDirectoryPath();
      print("📂 Dossier choisi: $selectedDirectory");
      
      if (selectedDirectory == null) return false;

      final File outputFile = File("$selectedDirectory/$fileName.zip");
      await outputFile.writeAsBytes(zipData);
      print("✅ Fichier écrit: ${outputFile.path}");
      
      return true;
    } catch (e, stack) {
      print("❌ Erreur export: $e");
      print(stack);
      return false;
    }
  }


  // Future<bool> exportFile(UeEntite ue) async {
  //   try {
  //     // 1. Définir le nom du fichier (Nom + CodeUE)
  //     final String fileName = "${ue.getNomUe()}_${ue.getCodeUe()}".replaceAll(
  //       ' ',
  //       '_',
  //     );

  //     // 2. Récupérer le dossier source de l'UE (folderPath de l'entité)
  //     final Directory sourceDir = Directory(ue.getFolderPath());

  //     if (!await sourceDir.exists())
  //       throw Exception("Le dossier source n'existe pas");

  //     // 3. Compression en mémoire (Binaire)
  //     final archive = Archive();
  //     final List<FileSystemEntity> entities = sourceDir.listSync(
  //       recursive: true,
  //     );

  //     for (var entity in entities) {
  //       final String path = entity.path.substring(sourceDir.path.length + 1);
  //       if (entity is File) {
  //         final List<int> bytes = await entity.readAsBytes();
  //         archive.addFile(ArchiveFile(path, bytes.length, bytes));
  //       } else {
  //         // Pour conserver la hiérarchie des dossiers vides
  //         archive.addFile(ArchiveFile("$path/", 0, []));
  //       }
  //     }

  //     // Encodage en format ZIP
  //     final List<int>? zipData = ZipEncoder().encode(archive);
  //     if (zipData == null) return false;

  //     // 4. Demander à l'utilisateur où sauvegarder (Ex: Dossier Download)
  //     String? selectedDirectory =
  //         await FilePicker.getDirectoryPath(); // .getDirectoryPath();

  //     if (selectedDirectory != null) {
  //       final File outputFile = File("$selectedDirectory/$fileName.zip");

  //       // 5. Écriture binaire vers la mémoire interne
  //       await outputFile.writeAsBytes(zipData);
  //       return true;
  //     }

  //     return false; // Annulé par l'utilisateur
  //   } catch (e) {
  //     print(
  //       "===================================    Erreur export     =================================: $e",
  //     );
  //     return false;
  //   }
  // }
}
