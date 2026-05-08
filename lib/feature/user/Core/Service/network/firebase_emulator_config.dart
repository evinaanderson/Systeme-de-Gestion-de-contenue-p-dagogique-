import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseEmulatorConfig {
  static Future<void> setup() async {
    const host = '192.168.1.10'; // 👈 IP de ton Kali
    const authPort = 9099;
    const firestorePort = 8080;

    FirebaseAuth.instance.useAuthEmulator(host, authPort);

    // FirebaseFirestore.instance.useFirestoreEmulator(
    //   host,
    //   firestorePort,
    // );
  }
}

