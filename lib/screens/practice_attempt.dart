
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/riddle.dart';
import '../services/user_service.dart';

class PracticeAttemptScreen extends StatefulWidget {
  final Riddle riddle;
  const PracticeAttemptScreen({super.key, required this.riddle});

  @override
  State<PracticeAttemptScreen> createState() => _PracticeAttemptScreenState();
}

class _PracticeAttemptScreenState extends State<PracticeAttemptScreen> {
  int? _selected;
  bool? _isCorrect;
  final _auth = FirebaseAuth.instance;
  final _userService = UserService();

  Future<void> _check(int index) async {
    if (_selected != null) return;
    setState(() {
      _selected = index;
      _isCorrect = index == widget.riddle.correctIndex;
    });

    // Update stats in Firestore for the current user
    try {
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _userService.incrementStats(uid, _isCorrect!);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update stats: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attempt Riddle')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  widget.riddle.question,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 32),
            ...List.generate(4, (i) {
              final isSelected = _selected == i;
              final isCorrect = _isCorrect == true && i == widget.riddle.correctIndex;
              final isWrong = isSelected && _isCorrect == false;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: isCorrect
                        ? Colors.green[400]
                        : isWrong
                            ? Colors.red[400]
                            : isSelected
                                ? Colors.deepPurple[100]
                                : null,
                    foregroundColor: isCorrect || isWrong ? Colors.white : null,
                    side: isSelected
                        ? BorderSide(color: Colors.deepPurple, width: 2)
                        : null,
                  ),
                  onPressed: _selected == null ? () => _check(i) : null,
                  child: Text(widget.riddle.options[i], style: const TextStyle(fontSize: 18)),
                ),
              );
            }),
            const SizedBox(height: 32),
            if (_isCorrect != null)
              Text(
                _isCorrect! ? 'Correct!' : 'Wrong!',
                style: TextStyle(
                  color: _isCorrect! ? Colors.green : Colors.red,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
          ],
        ),
      ),
    );
  }
}
