// import 'dart:convert';
// import 'dart:io';

// import 'package:path_provider/path_provider.dart';
// import 'package:sgcp/feature/user/user/Domain/entite/academic_path.dart';

// import 'package:sgcp/feature/user/user/Domain/entite/app_state.dart';
// import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';

// class LocalAcademicAccounts {

//   static Future<File> _getFile() async {
//     final dir = await getApplicationDocumentsDirectory();
//     return File("${dir.path}/user_academic_accounts.json");
//   }

//   static Future<void> save(AcademicPath state) async {
//     final file = await _getFile();

//     await file.writeAsString(
//       jsonEncode(state.toJson()),
//     );
//   }

//   static Future<AppState?> load() async {
//     final file = await _getFile();

//     if (!await file.exists()) return null;

//     final json = jsonDecode(
//       await file.readAsString(),
//     );

//     return AppState.fromJson(json);

//   }
  

//   static Future<void> saveAcademic(UserProfile user) async {
      
//     final dir = await getApplicationDocumentsDirectory();

//     final file = File("${dir.path}/user_academic_accounts.json");

//     await file.writeAsString(
//       jsonEncode(user.toJson()),
//     );
//   }

// }