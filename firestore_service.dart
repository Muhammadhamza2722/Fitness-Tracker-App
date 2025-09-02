import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> getActivities() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('activities')
        .orderBy('date', descending: true)
        .snapshots();
  }

  Future<void> addActivity({
    required String type,
    required int steps,
    required int calories,
    required int durationMinutes,
    required DateTime date,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    await _firestore.collection('users').doc(uid).collection('activities').add({
      'type': type,
      'steps': steps,
      'calories': calories,
      'durationMinutes': durationMinutes,
      'date': date,
    });
  }
}
