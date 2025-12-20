import 'package:cloud_firestore/cloud_firestore.dart';

class Contest {
  final String id;
  final String name;
  final Timestamp startTime;
  final int durationMinutes;
  final Timestamp endTime;
  final List<String> puzzleIds;

  Contest({
    required this.id,
    required this.name,
    required this.startTime,
    required this.durationMinutes,
    required this.endTime,
    required this.puzzleIds,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'startTime': startTime,
      'durationMinutes': durationMinutes,
      'endTime': endTime,
      'puzzleIds': puzzleIds,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory Contest.fromFirestore(String id, Map<String, dynamic> data) {
    return Contest(
      id: id,
      name: (data['name'] ?? 'Contest') as String,
      startTime: data['startTime'] as Timestamp,
      durationMinutes: (data['durationMinutes'] ?? 0) as int,
      endTime: data['endTime'] as Timestamp,
      puzzleIds: List<String>.from(data['puzzleIds'] ?? []),
    );
  }
}
