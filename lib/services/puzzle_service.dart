import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/riddle.dart';

class PuzzleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'puzzles';

  // Get all puzzles
  Stream<List<Riddle>> getPuzzles() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Riddle.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  // Get all puzzles as future (one-time)
  Future<List<Riddle>> getPuzzlesList() async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Riddle.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  // Add a new puzzle, returning the created document id
  Future<String> addPuzzle(String question, List<String> options, int correctIndex) async {
    final docRef = await _firestore.collection(_collection).add({
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  // Delete a puzzle
  Future<void> deletePuzzle(String puzzleId) async {
    await _firestore.collection(_collection).doc(puzzleId).delete();
  }

  // Update a puzzle
  Future<void> updatePuzzle(
    String puzzleId,
    String question,
    List<String> options,
    int correctIndex,
  ) async {
    await _firestore.collection(_collection).doc(puzzleId).update({
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
    });
  }

  // Get puzzle count
  Future<int> getPuzzleCount() async {
    final snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.length;
  }
}
