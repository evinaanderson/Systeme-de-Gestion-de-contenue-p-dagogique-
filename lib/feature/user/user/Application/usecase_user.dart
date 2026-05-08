import 'package:sgcp/feature/user/Auth/data/datasources/auto_remote_datasource.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/entiter/etudiant.dart';
import 'package:sgcp/feature/user/Etudiant/Domaine/repositories/etudiant_repositories.dart';
import 'package:sgcp/feature/user/user/Domain/entite/user_profile.dart';
import 'package:sgcp/feature/user/user/Domain/repositories/user_profile_repositories.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/device_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/firestore_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/hash_service.dart';
import 'package:sgcp/feature/user/user/Infrastructure/data/local_storage_service.dart';

class UsecaseUser {
  final UserProfileRepositories userProfileRepositories;
  final FirestoreService firestoreService;
  final EtudiantRepositories userCompteRepositories;
  final AuthRemoteDataSource userServicesFirebase;

  UsecaseUser({
    required this.userCompteRepositories,
    required this.userProfileRepositories,
    required this.userServicesFirebase, 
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

  Future<void> connection({
    required String email,
    required String password,
  }) async {

    final firebaseUser = await userServicesFirebase.login(
      email,
      password,
    );

    final user = await firestoreService.getUser(
      firebaseUser!.uid,
    );

    final currentDeviceId = await DeviceService.generateDeviceId();

    if (user.device_id != currentDeviceId) {
      throw Exception(
        "Appareil non autorisé",
      );
    }

    await LocalStorageService.saveUser(user);
  }

  Future<void> inscription({
    required String nom,
    required String prenom,
    required String matricule,
    required String email,
    required String password,
    required String photo,
  }) async {

    final passwordHash =
        HashService.hashPassword(password);

    final deviceId =
        await DeviceService.generateDeviceId();

    final firebaseUser =
        await userServicesFirebase.register(
      email: email,
      password: password,
    );

    final user = UserProfile(
      uid: firebaseUser!.uid,
      nomUser: nom,
      prenomUser: prenom,
      email: email,
      device_id: deviceId,
      password: passwordHash,
      photo: photo,
      roles: null,
    );

    /// FIRESTORE
    await firestoreService.saveUser(user);

    /// LOCAL JSON
    await LocalStorageService.saveUser(user);
  }

}
