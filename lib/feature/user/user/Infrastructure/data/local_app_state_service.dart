import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:sgcp/feature/user/user/Domain/entite/app_state.dart';

class LocalAppStateService {

  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File("${dir.path}/app_state.json");
  }

  static Future<void> save(AppState state) async {
    final file = await _getFile();

    await file.writeAsString(
      jsonEncode(state.toJson()),
    );
  }

  static Future<AppState?> load() async {
    final file = await _getFile();

    if (!await file.exists()) return null;

    final json = jsonDecode(
      await file.readAsString(),
    );

    return AppState.fromJson(json);
    
  }
  

}