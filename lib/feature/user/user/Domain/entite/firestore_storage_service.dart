import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {

  final FirebaseStorage storage =
      FirebaseStorage.instance;

  Future<String> uploadProfileImage({
    required String uid,
    required File file,
  }) async {

    final ref = storage
        .ref()
        .child(
          "users/$uid/profile/profile.jpg",
        );

    await ref.putFile(file);

    return await ref.getDownloadURL();
  }
}