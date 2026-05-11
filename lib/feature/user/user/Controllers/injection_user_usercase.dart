
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sgcp/feature/user/Auth/data/datasources/auto_remote_datasource.dart';
import 'package:sgcp/feature/user/user/Application/usecase_user.dart';
import 'package:sgcp/feature/user/Etudiant/infrastructure/Etudiant_impl.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/firebase_storage_service.dart';
// import 'package:sgcp/feature/user/user/Domain/entite/firestore_storage_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/firestore_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/user_get_infos_profile_impl.dart';

class InjectionUsecaseUser {
  static late UsecaseUser usecaseUser;

  static void init() {
    // Implémentations des repositories
    
    final userCompteRepositories = UserGetInfosCompteImpl();
    final userInfosRepositories = UserGetInfosProfileImpl();
    final firestoreService = FirestoreService(FirebaseFirestore.instance);
    final userServicesFirebase = AuthRemoteDataSource(FirebaseAuth.instance);
    final  firebaseStorageService = FirebaseStorageService();
    // Injection dans le usecase
    usecaseUser = UsecaseUser(
      userProfileRepositories: userInfosRepositories,
      userCompteRepositories: userCompteRepositories, 
      userServicesFirebase: userServicesFirebase, 
      firestoreService: firestoreService, 
      firebaseStorageService: firebaseStorageService,
    );
  }
}
