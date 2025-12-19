// Practice list screen
import 'package:flutter/material.dart';
import '../data/fake_db.dart';
import 'practice_attempt.dart';



class PracticeListScreen extends StatelessWidget {
  const PracticeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final riddles = FakeDB.riddles;
    return Scaffold(
      appBar: AppBar(title: const Text('Practice Riddles')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: riddles.length,
        itemBuilder: (context, index) {
          final riddle = riddles[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              title: Text('Riddle ${riddle.id}', style: Theme.of(context).textTheme.titleMedium),
              subtitle: const Text('Tap to attempt'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PracticeAttemptScreen(riddle: riddle),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
