import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/contest.dart';

class ContestService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _contests => _db.collection('contests');
  CollectionReference<Map<String, dynamic>> get _registrations => _db.collection('contestRegistrations');
  CollectionReference<Map<String, dynamic>> get _results => _db.collection('contestResults');

  // Create contest (start must be in the future)
  Future<void> createContest({
    required String name,
    required DateTime startTime,
    required int durationMinutes,
    required List<String> puzzleIds,
  }) async {
    final now = DateTime.now();
    if (!startTime.isAfter(now)) {
      throw Exception('Start time must be in the future');
    }
    final endTime = startTime.add(Duration(minutes: durationMinutes));
    await _contests.add({
      'name': name,
      'startTime': Timestamp.fromDate(startTime),
      'durationMinutes': durationMinutes,
      'endTime': Timestamp.fromDate(endTime),
      'puzzleIds': puzzleIds,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': FirebaseAuth.instance.currentUser?.uid,
    });
  }

  // Delete contest
  Future<void> deleteContest(String contestId) async {
    await _contests.doc(contestId).delete();
  }

  // Streams
  Stream<List<Contest>> upcomingContests() {
    final nowTs = Timestamp.fromDate(DateTime.now());
    return _contests
        .where('startTime', isGreaterThan: nowTs)
        .orderBy('startTime')
        .snapshots()
        .map((s) => s.docs.map((d) => Contest.fromFirestore(d.id, d.data())).toList());
  }

  // Stream all contests ordered by start time (for client-side bucketing)
  Stream<List<Contest>> allContests() {
    return _contests
        .orderBy('startTime')
        .snapshots()
        .map((s) => s.docs.map((d) => Contest.fromFirestore(d.id, d.data())).toList());
  }

  Stream<List<Contest>> activeContests() {
    final now = DateTime.now();
    return _contests
        .where('startTime', isLessThanOrEqualTo: Timestamp.fromDate(now))
        .where('endTime', isGreaterThan: Timestamp.fromDate(now))
        .orderBy('startTime')
        .snapshots()
        .map((s) => s.docs.map((d) => Contest.fromFirestore(d.id, d.data())).toList());
  }

  Stream<List<Contest>> pastContests() {
    final nowTs = Timestamp.fromDate(DateTime.now());
    return _contests
        .where('endTime', isLessThanOrEqualTo: nowTs)
        .orderBy('endTime', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Contest.fromFirestore(d.id, d.data())).toList());
  }

  // Register user for a contest, idempotent. Returns true if newly registered.
  Future<bool> register(String contestId, String uid) async {
    final docId = '${contestId}_$uid';
    final docRef = _registrations.doc(docId);
    final exists = await docRef.get();
    if (!exists.exists) {
      await docRef.set({
        'contestId': contestId,
        'uid': uid,
        'registeredAt': FieldValue.serverTimestamp(),
        'joined': false,
      });
      return true;
    }
    return false;
  }

  // Mark a contest as joined; returns true if this is the first join
  Future<bool> markJoined(String contestId, String uid) async {
    final docId = '${contestId}_$uid';
    final docRef = _registrations.doc(docId);
    final snap = await docRef.get();
    if (!snap.exists) return false;
    final data = snap.data() ?? {};
    final alreadyJoined = data['joined'] == true;
    if (alreadyJoined) return false;
    await docRef.update({
      'joined': true,
      'joinedAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  // Registration document stream (null if not registered)
  Stream<Map<String, dynamic>?> registrationData(String contestId, String uid) {
    final docId = '${contestId}_$uid';
    return _registrations.doc(docId).snapshots().map((d) => d.data());
  }

  // Check registration
  Stream<bool> isRegistered(String contestId, String uid) {
    final docId = '${contestId}_$uid';
    return _registrations.doc(docId).snapshots().map((d) => d.exists);
  }

  // Record contest result
  Future<void> recordResult({
    required String contestId,
    required String uid,
    required int attempted,
    required int correct,
  }) async {
    final docId = '${contestId}_$uid';
    await _results.doc(docId).set({
      'contestId': contestId,
      'uid': uid,
      'attempted': attempted,
      'correct': correct,
      'submittedAt': FieldValue.serverTimestamp(),
    });
  }

  // Get user result for a contest
  Stream<Map<String, dynamic>?> userResult(String contestId, String uid) {
    final docId = '${contestId}_$uid';
    return _results.doc(docId).snapshots().map((d) => d.data());
  }
}
