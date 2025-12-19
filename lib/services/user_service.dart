import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ensure user document exists in Firestore
  Future<void> ensureUserDoc(String uid, String email, String role) async {
    final docRef = _firestore.collection('users').doc(uid);
    final docSnap = await docRef.get();

    if (!docSnap.exists) {
      await docRef.set({
        'email': email,
        'role': role,
        'attemptedCount': 0,
        'correctCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Get user role from Firestore
  Future<String> getRole(String uid) async {
    try {
      final docSnap = await _firestore.collection('users').doc(uid).get();
      if (docSnap.exists) {
        return docSnap.data()?['role'] ?? 'user';
      }
      return 'user';
    } catch (e) {
      return 'user';
    }
  }

  // Get user document
  Future<DocumentSnapshot> getUserDoc(String uid) async {
    return await _firestore.collection('users').doc(uid).get();
  }

  // Update user stats
  Future<void> updateStats(String uid, int attemptedCount, int correctCount) async {
    await _firestore.collection('users').doc(uid).update({
      'attemptedCount': attemptedCount,
      'correctCount': correctCount,
    });
  }
}
