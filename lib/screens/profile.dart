// Profile screen
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/user_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    final userService = UserService();

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(
          child: Text('Please sign in to view your profile.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: StreamBuilder<Map<String, dynamic>?>(
          stream: userService.userDocStream(user.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final data = snapshot.data ?? {};
            final attempted = (data['attemptedCount'] ?? 0) as int;
            final solved = (data['correctCount'] ?? 0) as int;
            final accuracy = attempted == 0
                ? 0.0
                : (solved / attempted * 100);

            final contestJoined = (data['contestCount'] ?? 0) as int;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: ListTile(
                    title: const Text('Email'),
                    trailing: Text(user.email ?? 'N/A'),
                  ),
                ),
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
                Card(
                  child: ListTile(
                    title: const Text('Total Contests Joined'),
                    trailing: Text('$contestJoined'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
