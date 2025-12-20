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

  // Stream user document (for live profile updates)
  Stream<Map<String, dynamic>?> userDocStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snap) => snap.data());
  }

  // Update user stats
  Future<void> updateStats(String uid, int attemptedCount, int correctCount) async {
    await _firestore.collection('users').doc(uid).update({
      'attemptedCount': attemptedCount,
      'correctCount': correctCount,
    });
  }

  // Increment stats safely in Firestore
  Future<void> incrementStats(String uid, bool correct) async {
    await _firestore.collection('users').doc(uid).update({
      'attemptedCount': FieldValue.increment(1),
      'correctCount': FieldValue.increment(correct ? 1 : 0),
    });
  }

  // Increment contest count on registration
  Future<void> incrementContestCount(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'contestCount': FieldValue.increment(1),
    });
  }
}
