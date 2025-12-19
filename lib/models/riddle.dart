class Riddle {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;

  Riddle({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
  }) : assert(options.length == 4),
       assert(correctIndex >= 0 && correctIndex < 4);

  // Convert Riddle to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
    };
  }

  // Create Riddle from Firestore document
  factory Riddle.fromFirestore(String id, Map<String, dynamic> data) {
    return Riddle(
      id: id,
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctIndex: data['correctIndex'] ?? 0,
    );
  }
}
