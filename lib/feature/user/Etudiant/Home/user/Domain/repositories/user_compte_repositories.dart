import 'package:firebase_auth/firebase_auth.dart';
import 'package:sgcp/feature/user/Etudiant/Home/user/Domain/entite/user_compte.dart';

abstract class UserCompteRepositories {
  Future<List<UserCompte>> getAllCompte();
  Future<UserCompte> getInfosCompte();
}
