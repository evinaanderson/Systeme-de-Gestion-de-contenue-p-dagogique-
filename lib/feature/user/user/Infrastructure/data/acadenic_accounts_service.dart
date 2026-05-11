import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_account.dart';

class AcademicAccountsService {
  static const String fileName = 'academic_accounts.json';

  // Obtenir le chemin du fichier
  static Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  // Charger tous les comptes
  static Future<List<AcademicAccount>> loadAccounts() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(content);
      return jsonData.map((e) => AcademicAccount.fromJson(e)).toList();
    } catch (e) {
      print("Erreur lors du chargement des comptes académiques: $e");
      return [];
    }
  }

  // Sauvegarder tous les comptes
  static Future<void> saveAccounts(List<AcademicAccount> accounts) async {
    final file = await _getFile();
    final jsonString = jsonEncode(accounts.map((e) => e.toJson()).toList());
    await file.writeAsString(jsonString);
  }

  // Ajouter ou mettre à jour un compte (et définir actif)
  static Future<void> addOrUpdateAccount(AcademicAccount account) async {
    final accounts = await loadAccounts();

    // Définir tous les autres comptes comme inactifs si ce compte sera actif
    if (account.isActive) {
      for (var acc in accounts) {
        acc.isActive = false;
      }
    }

    // Vérifier si le compte existe déjà (même université/faculte/filiere/niveau)
    final index = accounts.indexWhere((acc) =>
        acc.academicPath.universiteId == account.academicPath.universiteId &&
        acc.academicPath.faculteId == account.academicPath.faculteId &&
        acc.academicPath.filiereId == account.academicPath.filiereId &&
        acc.academicPath.niveauId == account.academicPath.niveauId);

    if (index != -1) {
      accounts[index] = account; // mise à jour
    } else {
      accounts.add(account); // ajout
    }

    await saveAccounts(accounts);
  }

  // Obtenir le compte actif
  static Future<AcademicAccount?> getActiveAccount() async {
    final accounts = await loadAccounts();
    return accounts.firstWhereOrNull((acc) => acc.isActive);
  }
}
