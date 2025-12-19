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
}
