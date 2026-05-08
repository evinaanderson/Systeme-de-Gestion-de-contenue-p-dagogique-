import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';

class FirestoreService {

  final FirebaseFirestore firestore;

  FirestoreService(this.firestore);

  Future<void> saveUser(
    UserProfile user,
  ) async {

    await firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toJson());
  }

  Future<UserProfile> getUser(
    String uid,
  ) async {

    final doc = await firestore
        .collection('users')
        .doc(uid)
        .get();

    return UserProfile.fromJson(
      doc.data()!,
    );
  }
}