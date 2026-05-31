import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class ImageLocalService {
  static Future<String> saveImageLocally(File imageFile) async {
    final dir = await getApplicationDocumentsDirectory();

    final imageDir = Directory("${dir.path}/imagesUser");

    /// créer dossier
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    /// nom unique
    final fileName =
        "${DateTime.now().millisecondsSinceEpoch}_${basename(imageFile.path)}";

    final newImage = File("${imageDir.path}/$fileName");

    /// copie binaire réelle
    await imageFile.copy(newImage.path);

    return newImage.path;
  }

  // =========================================================
  // TELECHARGER IMAGE DEPUIS URL
  // =========================================================

  static Future<String?> downloadAndSaveImage(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode != 200) {
        return null;
      }

      final dir = await getApplicationDocumentsDirectory();

      final imageDir = Directory("${dir.path}/imagesUser");

      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }

      final fileName = "${DateTime.now().millisecondsSinceEpoch}.png";

      final file = File("${imageDir.path}/$fileName");

      await file.writeAsBytes(response.bodyBytes);

      return file.path;
    } catch (e) {
      return null;
    }
  }
}
