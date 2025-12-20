import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/contest.dart';
import '../models/riddle.dart';
import '../services/puzzle_service.dart';
import '../services/contest_service.dart';

class ContestAttemptScreen extends StatefulWidget {
  final Contest contest;
  const ContestAttemptScreen({super.key, required this.contest});

  @override
  State<ContestAttemptScreen> createState() => _ContestAttemptScreenState();
}

class _ContestAttemptScreenState extends State<ContestAttemptScreen> {
  final _puzzleService = PuzzleService();
  final _contestService = ContestService();
  List<Riddle> _puzzles = [];
  int _index = 0;
  int _correct = 0;

  @override
  void initState() {
    super.initState();
    _loadPuzzles();
  }

  Future<void> _loadPuzzles() async {
    // Fetch puzzles by IDs
    final all = await _puzzleService.getPuzzlesList();
    final map = {for (var r in all) r.id: r};
    setState(() {
      _puzzles = widget.contest.puzzleIds.map((id) => map[id]).whereType<Riddle>().toList();
    });
  }

  void _answer(int selected) {
    final r = _puzzles[_index];
    if (selected == r.correctIndex) {
      _correct++;
    }
    if (_index < _puzzles.length - 1) {
      setState(() => _index++);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _contestService.recordResult(
        contestId: widget.contest.id,
        uid: uid,
        attempted: _puzzles.length,
        correct: _correct,
      );
    }
    if (mounted) {
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Contest Submitted'),
          content: Text('You answered $_correct/${_puzzles.length} correctly.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_puzzles.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final r = _puzzles[_index];
    final progress = (_index + 1) / _puzzles.length;
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo.shade500, Colors.blue.shade500],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.psychology_alt, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Text(
              widget.contest.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueGrey.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Question ${_index + 1} of ${_puzzles.length}',
                        style: TextStyle(
                          color: Colors.indigo[800],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.timer, size: 18, color: Colors.indigo),
                        const SizedBox(width: 6),
                        Text(
                          '${widget.contest.durationMinutes} min',
                          style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.indigo.withOpacity(0.08),
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [Colors.indigo.withOpacity(0.05), Colors.blue.withOpacity(0.02)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        r.question,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ...List.generate(4, (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.indigo,
                          side: BorderSide(color: Colors.indigo.withOpacity(0.15)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _answer(i),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.indigo.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                String.fromCharCode(65 + i),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                r.options[i],
                                style: const TextStyle(fontSize: 16, color: Colors.black87),
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.indigo),
                          ],
                        ),
                      ),
                    )),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline, color: Colors.indigo),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Select an option to proceed. Answers auto-submit when you finish.',
                          style: TextStyle(color: Colors.grey[800]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
