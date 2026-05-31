import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sgcp/core/data/sgcp_database_local.dart';
import 'package:sgcp/feature/user/Auth/data/datasources/auto_remote_datasource.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/etudiant.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/repositories/etudiant_repositories.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_account.dart';
import 'package:sgcp/feature/user/user/Domain/entite/app_state.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/user/Domain/repositories/user_profile_repositories.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/acadenic_accounts_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/device_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/firebase_storage_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/firestore_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/hash_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/image_local_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_app_state_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_storage_service.dart';

class UsecaseUser {
  final UserProfileRepositories userProfileRepositories;
  final FirestoreService firestoreService;
  final EtudiantRepositories userCompteRepositories;
  final AuthRemoteDataSource userServicesFirebase;
  final FirebaseStorageService firebaseStorageService;

  UsecaseUser({
    required this.userCompteRepositories,
    required this.userProfileRepositories,
    required this.userServicesFirebase,
    required this.firebaseStorageService,
    required this.firestoreService,
  });

  Future<List<Etudiant>> getAllCompte() async {
    return await userCompteRepositories.getAllCompte();
  }

  Future<Etudiant> getInfosCompte() async {
    return await userCompteRepositories.getInfosCompte();
  }

  Future<UserProfile> getInfosProfile() async {
    return await userProfileRepositories.getInfosUserProfile();
  }

  // ===========================================================================
  //   CONNEXION
  // ===========================================================================

  Future<void> connection({
    required String email,
    required String password,
  }) async {
    // 1 - Authentification Firebase
    final firebaseUser = await userServicesFirebase.login(email, password);
    if (firebaseUser == null) throw Exception("Utilisateur Firebase null");

    // 2 - Récupérer le profil depuis Firestore
    final user = await firestoreService.getUser(firebaseUser.uid);

    // 3 - Vérification de l'appareil
    final currentDeviceId = await DeviceService.generateDeviceId();
    if (user.device_id != currentDeviceId) {
      throw Exception("Appareil non autorisé");
    }

    // ======================================================
    // TELECHARGEMENT IMAGE FIREBASE EN LOCAL
    // ======================================================

    if (user.onlinePhoto != null && user.onlinePhoto!.isNotEmpty) {
      final localImage = await ImageLocalService.downloadAndSaveImage(
        user.onlinePhoto!,
      );

      if (localImage != null) {
        user.localPhoto = localImage;

        debugPrint(">>> [connection] Image profil téléchargée : $localImage");
      }
    }
    // 4 - Sauvegarder le profil localement
    await LocalStorageService.saveUser(user);
    debugPrint(">>> [connection] Profil sauvegardé localement");
    // 9 - Sauvegarde dans la base de donnees sql
    debugPrint(">>> [inscription] Sauvegarde locale depuis la base de donnee sql  profil...");
    await SgcpDatabase.instance.upsertUser({
      'id': firebaseUser.uid,
      'nom': user.nomUser,
      'prenom': user.prenomUser,
      'email': user.email,
      'password': user.password,
      'device_id': user.device_id,
      'local_photo': user.localPhoto,
      'online_photo': user.onlinePhoto,
      'role': 'ETUDIANT',
    });

    // 5 - Télécharger les comptes académiques depuis Firestore
    debugPrint(">>> [connection] Téléchargement des comptes académiques...");
    bool academicConfigured = false;

    try {
      final List<AcademicAccount> accounts = await firestoreService
          .getAcademicAccounts(firebaseUser.uid);

      if (accounts.isNotEmpty) {
        // S'assurer qu'au moins le premier compte est actif
        bool hasActive = accounts.any((a) => a.isActive);
        if (!hasActive) {
          accounts.first.isActive = true;
        }

        // Sauvegarder localement
        await AcademicAccountsService.saveAccounts(accounts);
        academicConfigured = true;
        debugPrint(
          ">>> [connection] ${accounts.length} compte(s) académique(s) sauvegardé(s)",
        );
      } else {
        debugPrint(
          ">>> [connection] Aucun compte académique trouvé sur Firestore",
        );
      }
    } catch (e) {
      debugPrint(">>> [connection] Erreur chargement comptes académiques: $e");
      // On ne bloque pas la connexion si les comptes académiques échouent
    }

    // 6 - Mettre à jour l'AppState
    await LocalAppStateService.save(
      AppState(
        isRegistered: true,
        academicConfigured: academicConfigured,
        documentsSynced: false,
      ),
    );

    debugPrint(
      ">>> [connection] ✅ Connexion terminée (academicConfigured: $academicConfigured)",
    );

    // final user = await firestoreService.getUser(firebaseUser.uid);
  }

  // ===========================================================================
  //   INSCRIPTION
  // ===========================================================================

  Future<void> inscription({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    File? photoFile,
  }) async {
    // 1 - Hash du mot de passe + ID appareil
    final passwordHash = HashService.hashPassword(password);
    final deviceId = await DeviceService.generateDeviceId();

    // 2 - Création du compte Firebase Auth
    debugPrint(">>> [inscription] Création compte Firebase Auth...");
    final firebaseUser = await userServicesFirebase.register(
      email: email,
      password: password,
    );

    if (firebaseUser == null) {
      throw Exception(
        "Echec de la creation du compte Firebase : utilisateur null",
      );
    }
    debugPrint(">>> [inscription] UID : ${firebaseUser.uid}");

    // 3 - Résoudre le fichier image à utiliser
    //     rootBundle DOIT être appelé ici (usecase = contexte Flutter)
    //     et NON dans le service Firebase Storage
    debugPrint(">>> [inscription] Résolution de l'image...");
    final File imageFile = await _resolveImageFile(
      photoFile: photoFile,
      uid: firebaseUser.uid,
    );
    debugPrint(">>> [inscription] Image résolue : ${imageFile.path}");

    // 4 - Upload image sur Firebase Storage
    debugPrint(">>> [inscription] Upload Firebase Storage...");
    final String onlinePhotoUrl = await firebaseStorageService
        .uploadProfileImage(uid: firebaseUser.uid, imageFile: imageFile);
    debugPrint(">>> [inscription] URL Firebase : $onlinePhotoUrl");

    // 5 - Sauvegarde locale de l'image
    debugPrint(">>> [inscription] Sauvegarde locale...");
    final String localPhotoPath = await ImageLocalService.saveImageLocally(
      imageFile,
    );
    debugPrint(">>> [inscription] Chemin local : $localPhotoPath");

    // 6 - Construction du profil utilisateur
    final user = UserProfile(
      uid: firebaseUser.uid,
      nomUser: nom,
      prenomUser: prenom,
      email: email,
      device_id: deviceId,
      password: passwordHash,
      localPhoto: localPhotoPath,
      onlinePhoto: onlinePhotoUrl,
      roles: [],
    );

    // 7 - Sauvegarde Firestore
    debugPrint(">>> [inscription] Sauvegarde Firestore...");
    await firestoreService.saveUser(user);

    // 8 - Sauvegarde locale du profil
    debugPrint(">>> [inscription] Sauvegarde locale du profil...");
    await LocalStorageService.saveUser(user);

    // 9 - Sauvegarde dans la base de donnees sql
    debugPrint(">>> [inscription] Sauvegarde locale depuis la base de donnee sql  profil...");
    await SgcpDatabase.instance.upsertUser({
      'id': firebaseUser.uid,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'password': passwordHash,
      'device_id': deviceId,
      'local_photo': localPhotoPath,
      'online_photo': onlinePhotoUrl,
      'role': 'ETUDIANT',
    });

    // 10 - Mise à jour de l'état de l'app
    await LocalAppStateService.save(
      AppState(
        isRegistered: true,
        academicConfigured: false,
        documentsSynced: false,
      ),
    );

    debugPrint(">>> [inscription] ✅ Inscription terminée");
  }

  // ===========================================================================
  //   RÉSOLUTION DE L'IMAGE (rootBundle ici, pas dans le service)
  // ===========================================================================

  /// Retourne le fichier image à utiliser :
  /// - Si [photoFile] existe sur le disque → on l'utilise directement
  /// - Sinon → on copie l'asset par défaut dans un fichier temporaire
  Future<File> _resolveImageFile({
    required File? photoFile,
    required String uid,
    String defaultAssetPath = 'assets/images/tp.jpeg',
  }) async {
    if (photoFile != null && photoFile.existsSync()) {
      return photoFile;
    }

    // Copier l'asset Flutter dans un fichier temporaire
    debugPrint(
      ">>> [inscription] Pas de photo choisie, utilisation de l'image par défaut...",
    );
    final byteData = await rootBundle.load(defaultAssetPath);
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/default_profile_$uid.png');
    await tempFile.writeAsBytes(byteData.buffer.asUint8List());
    return tempFile;
  }
}
