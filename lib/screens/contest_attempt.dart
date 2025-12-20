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
      appBar: AppBar(title: Text(widget.contest.name)),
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
                    Text('Question ${_index + 1}/${_puzzles.length}', style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    Text('${widget.contest.durationMinutes} min', style: TextStyle(color: Colors.grey[700])),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(r.question, style: Theme.of(context).textTheme.titleLarge),
                  ),
                ),
                const SizedBox(height: 18),
                ...List.generate(4, (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        onPressed: () => _answer(i),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(r.options[i]),
                        ),
                      ),
                    )),
                const Spacer(),
                Text('Select your answer to move ahead.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700])),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
