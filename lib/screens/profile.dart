// Profile screen
import 'package:flutter/material.dart';
import '../data/fake_db.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final attempted = FakeDB.attempted;
    final solved = FakeDB.solved;
    final accuracy = FakeDB.accuracy;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              child: ListTile(
                title: const Text('Attempted'),
                trailing: Text('$attempted'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Solved'),
                trailing: Text('$solved'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Accuracy'),
                trailing: Text('${accuracy.toStringAsFixed(1)}%'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
