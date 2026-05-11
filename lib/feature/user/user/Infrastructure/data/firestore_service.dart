import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_account.dart';
import 'package:sgcp/feature/user/user/Domain/entite/academic_path.dart';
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

  Future<void> updateAcademicPath(
    String uid,
    AcademicPath path,
  ) async {

    await firestore
        .collection("users")
        .doc(uid)
        .update({

      "comptesUsers": FieldValue.arrayUnion([
        path.toJson()
      ])

    });
  }



// -----------------------------------------------------------------------
//  Sauvegarder les comptes académiques sur Firestore (appelé depuis goLoadingPage)
// -----------------------------------------------------------------------
Future<void> saveAcademicAccounts(
  String uid,
  List<AcademicAccount> accounts,
) async {
  final col = FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('academic_accounts');

  // Supprimer les anciens
  final existing = await col.get();
  for (final doc in existing.docs) {
    await doc.reference.delete();
  }

  // Réécrire tous les comptes
  for (final account in accounts) {
    await col.add(account.toJson());
  }
}


// -----------------------------------------------------------------------
//  Télécharger les comptes académiques depuis Firestore (appelé à la connexion)
// -----------------------------------------------------------------------
Future<List<AcademicAccount>> getAcademicAccounts(String uid) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('academic_accounts')
      .get();

  return snapshot.docs
      .map((doc) => AcademicAccount.fromJson(doc.data()))
      .toList();
}

}