
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class ImageLocalService {

  static Future<String> saveImageLocally(
    File imageFile,
  ) async {

    final dir =
        await getApplicationDocumentsDirectory();

    final imageDir =
        Directory("${dir.path}/imagesUser");

    /// créer dossier
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    /// nom unique
    final fileName =
        "${DateTime.now().millisecondsSinceEpoch}_${basename(imageFile.path)}";

    final newImage =
        File("${imageDir.path}/$fileName");

    /// copie binaire réelle
    await imageFile.copy(newImage.path);

    return newImage.path;
  }
}