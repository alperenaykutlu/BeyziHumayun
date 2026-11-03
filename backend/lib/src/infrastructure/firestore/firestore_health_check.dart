import 'package:google_cloud_firestore/google_cloud_firestore.dart';

final class FirestoreHealthCheck {
  const FirestoreHealthCheck(this._firestore);

  final Firestore _firestore;

  Future<void> check() async {
    await _firestore.collection('systemConfig').doc('__health_check__').get();
  }
}
