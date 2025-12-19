// Admin dashboard screen
import 'package:flutter/material.dart';
// import 'admin_add_puzzle.dart';
import '../data/fake_db.dart';


class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final riddles = FakeDB.riddles;
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Riddles:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: riddles.length,
                itemBuilder: (context, index) {
                  final riddle = riddles[index];
                  return Card(
                    child: ListTile(
                      title: Text('Riddle ${riddle.id}'),
                      subtitle: Text(riddle.question, maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: Text('Options: ${riddle.options.length}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
