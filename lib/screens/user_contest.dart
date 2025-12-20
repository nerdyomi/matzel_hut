import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/contest_service.dart';
import '../services/user_service.dart';
import '../models/contest.dart';
import 'contest_attempt.dart';

class UserContestScreen extends StatefulWidget {
  const UserContestScreen({super.key});

  @override
  State<UserContestScreen> createState() => _UserContestScreenState();
}

class _UserContestScreenState extends State<UserContestScreen> {
  final _service = ContestService();
  final _userService = UserService();
  final _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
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
                child: const Icon(Icons.emoji_events, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Text(
                'Contests',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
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
          child: StreamBuilder<List<Contest>>(
            stream: _service.allContests(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final contests = snapshot.data ?? [];
              final now = DateTime.now();
              final upcoming = contests.where((c) => c.startTime.toDate().isAfter(now)).toList();
              final active = contests.where((c) => now.isAfter(c.startTime.toDate()) && now.isBefore(c.endTime.toDate())).toList();
              final past = contests.where((c) => c.endTime.toDate().isBefore(now)).toList();

              final featured = active.isNotEmpty ? active.first : (upcoming.isNotEmpty ? upcoming.first : null);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _heroCard(context, featured, active.isNotEmpty),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _contestList(context, active, (c) => _activeTile(context, c, _uid)),
                        _contestList(context, upcoming, (c) => _upcomingTile(context, c, _uid, _userService)),
                        _contestList(context, past, (c) => _pastTile(context, c, _uid)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _heroCard(BuildContext context, Contest? featured, bool live) {
    if (featured == null) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.emoji_events, color: Colors.amber),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No contests right now. Check back soon!',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final isLive = live && DateTime.now().isAfter(featured.startTime.toDate());
    final statusLabel = isLive ? 'Live now' : 'Next contest';
    final when = isLive ? 'Ends ${_fmt(featured.endTime.toDate())}' : 'Starts ${_fmt(featured.startTime.toDate())}';
    return Card(
      color: Colors.indigo.shade50,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isLive ? Colors.green : Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(statusLabel, style: const TextStyle(color: Colors.white)),
                ),
                const Spacer(),
                Text('${featured.durationMinutes} min', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 10),
            Text(featured.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(when, style: TextStyle(color: Colors.grey[700])),
            Text('Puzzles: ${featured.puzzleIds.length}', style: TextStyle(color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime dt) => dt.toLocal().toString().split('.').first;

  Widget _contestList(BuildContext context, List<Contest> items, Widget Function(Contest) builder) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Nothing here yet', style: TextStyle(color: Colors.grey[600])),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: items.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: builder(items[i]),
      ),
    );
  }

  Widget _upcomingTile(BuildContext context, Contest c, String? uid, UserService userService) {
    final service = ContestService();
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Upcoming', style: TextStyle(color: Colors.blue)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Starts: ${_fmt(c.startTime.toDate())}'),
            Text('Puzzles: ${c.puzzleIds.length} • Duration: ${c.durationMinutes} min'),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: uid == null
                  ? const SizedBox()
                  : StreamBuilder<bool>(
                      stream: service.isRegistered(c.id, uid),
                      builder: (context, snapshot) {
                        final registered = snapshot.data == true;
                        return FilledButton(
                          onPressed: registered
                              ? null
                              : () async {
                                  await service.register(c.id, uid);
                                },
                          child: Text(registered ? 'Registered' : 'Register'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activeTile(BuildContext context, Contest c, String? uid) {
    final now = DateTime.now();
    final within = now.isAfter(c.startTime.toDate()) && now.isBefore(c.endTime.toDate());
    final service = ContestService();
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Active', style: TextStyle(color: Colors.green)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Ends: ${_fmt(c.endTime.toDate())}'),
            Text('Duration: ${c.durationMinutes} min • Puzzles: ${c.puzzleIds.length}'),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: uid == null
                  ? const SizedBox()
                  : StreamBuilder<Map<String, dynamic>?>(
                      stream: service.registrationData(c.id, uid),
                      builder: (context, snapReg) {
                        final reg = snapReg.data;
                        final registered = reg != null;
                        final joined = reg?['joined'] == true;
                        if (!registered) {
                          return FilledButton(
                            onPressed: null,
                            child: const Text('Register first'),
                          );
                        }
                        return StreamBuilder<Map<String, dynamic>?>(
                          stream: service.userResult(c.id, uid),
                          builder: (context, snapRes) {
                            final hasResult = snapRes.data != null;
                            if (hasResult) {
                              final data = snapRes.data!;
                              final attempted = data['attempted'] ?? 0;
                              final correct = data['correct'] ?? 0;
                              return FilledButton(
                                onPressed: null,
                                child: Text('Completed ($correct/$attempted)'),
                              );
                            }
                            return FilledButton(
                              onPressed: (within && !joined)
                                  ? () async {
                                      final firstJoin = await service.markJoined(c.id, uid);
                                      if (firstJoin) {
                                        await UserService().incrementContestCount(uid);
                                      }
                                      if (context.mounted) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ContestAttemptScreen(contest: c),
                                          ),
                                        );
                                      }
                                    }
                                  : null,
                              child: Text(joined ? 'Joined' : 'Join'),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pastTile(BuildContext context, Contest c, String? uid) {
    final service = ContestService();
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(c.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Past', style: TextStyle(color: Colors.black54)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Ended: ${_fmt(c.endTime.toDate())}'),
            Text('Puzzles: ${c.puzzleIds.length}'),
            const SizedBox(height: 8),
            StreamBuilder<Map<String, dynamic>?>(
              stream: uid == null ? const Stream.empty() : service.userResult(c.id, uid),
              builder: (context, snapshot) {
                final data = snapshot.data;
                if (data == null) {
                  return const Text('Not participated');
                }
                final attempted = data['attempted'] ?? 0;
                final correct = data['correct'] ?? 0;
                return Text('Result: $correct/$attempted');
              },
            ),
          ],
        ),
      ),
    );
  }
}
