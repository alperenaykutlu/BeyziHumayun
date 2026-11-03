import 'package:firebase_admin_sdk/app_check.dart';
import 'package:firebase_admin_sdk/auth.dart';
import 'package:firebase_admin_sdk/firebase_admin_sdk.dart';
import 'package:google_cloud_firestore/google_cloud_firestore.dart';

final class FirebaseServices {
  const FirebaseServices({
    required this.app,
    required this.auth,
    required this.appCheck,
    required this.firestore,
  });

  final FirebaseApp app;
  final Auth auth;
  final AppCheck appCheck;
  final Firestore firestore;

  static FirebaseServices initialize({required String projectId}) {
    final app = FirebaseApp.initializeApp(
      options: AppOptions(projectId: projectId),
    );
    return FirebaseServices(
      app: app,
      auth: app.auth(),
      appCheck: app.appCheck(),
      firestore: app.firestore(),
    );
  }
}
