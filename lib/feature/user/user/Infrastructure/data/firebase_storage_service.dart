import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

// ==========================
// FIREBASE STORAGE SERVICE
// ==========================

class FirebaseStorageService {
  final FirebaseStorage _storage;

  FirebaseStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  // ===========================================================================
  //   UPLOAD IMAGE DE PROFIL
  // ===========================================================================

  /// Upload une image de profil sur Firebase Storage.
  /// - [uid]       : UID Firebase de l'utilisateur
  /// - [photoFile] : fichier image choisi par l'utilisateur (peut être null)
  ///
  /// Si [photoFile] est null, on n'uploade rien et on retourne une chaîne vide.
  /// La résolution de l'image par défaut doit être faite AVANT d'appeler ce service
  /// (dans le usecase, avec rootBundle, qui doit rester dans le contexte Flutter).

  Future<String> uploadProfileImage({
    required String uid,
    required File imageFile, // toujours un fichier valide, résolu en amont
  }) async {
    return await _uploadToStorage(uid: uid, file: imageFile);
  }

  // ===========================================================================
  //   SUPPRIMER IMAGE DE PROFIL
  // ===========================================================================

  Future<void> deleteProfileImage(String uid) async {
    try {
      final ref = _storage.ref().child(_profilePath(uid));
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        throw StorageException(
          "Erreur lors de la suppression de l'image",
          originalError: e,
        );
      }
    }
  }

  // ===========================================================================
  //   MÉTHODES PRIVÉES
  // ===========================================================================

  Future<String> _uploadToStorage({
    required String uid,
    required File file,
  }) async {
    try {
      final ref = _storage.ref().child(_profilePath(uid));

      final uploadTask = await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/png'),
      );

      if (uploadTask.state != TaskState.success) {
        throw StorageException("L'upload a échoué (état: ${uploadTask.state})");
      }

      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      throw StorageException(
        "Erreur Firebase Storage lors de l'upload",
        originalError: e,
      );
    }
  }

  String _profilePath(String uid) => 'profile_images/$uid.png';
}

// ===========================================================================
//   EXCEPTION PERSONNALISÉE
// ===========================================================================

class StorageException implements Exception {
  final String message;
  final Object? originalError;

  StorageException(this.message, {this.originalError});

  @override
  String toString() =>
      'StorageException: $message${originalError != null ? ' | Cause: $originalError' : ''}';
}