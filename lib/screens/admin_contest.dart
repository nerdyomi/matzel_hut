import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/contest_service.dart';
import '../services/puzzle_service.dart';
import '../models/riddle.dart';

class AdminContestScreen extends StatefulWidget {
  const AdminContestScreen({super.key});

  @override
  State<AdminContestScreen> createState() => _AdminContestScreenState();
}

class _AdminContestScreenState extends State<AdminContestScreen> {
  final _contestService = ContestService();
  final _puzzleService = PuzzleService();

  Future<String?> _showInlineAddPuzzle(BuildContext context) async {
    final qCtrl = TextEditingController();
    final o1 = TextEditingController();
    final o2 = TextEditingController();
    final o3 = TextEditingController();
    final o4 = TextEditingController();
    int correctIndex = 0;

    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('New Puzzle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Question',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ...[
                  o1,
                  o2,
                  o3,
                  o4,
                ].asMap().entries.map((e) {
                  final idx = e.key;
                  final ctrl = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: ctrl,
                      decoration: InputDecoration(
                        labelText: 'Option ${idx + 1}',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  );
                }).toList(),
                DropdownButtonFormField<int>(
                  value: correctIndex,
                  decoration: const InputDecoration(
                    labelText: 'Correct Option',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Option 1')),
                    DropdownMenuItem(value: 1, child: Text('Option 2')),
                    DropdownMenuItem(value: 2, child: Text('Option 3')),
                    DropdownMenuItem(value: 3, child: Text('Option 4')),
                  ],
                  onChanged: (v) => setState(() => correctIndex = v ?? 0),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if ([qCtrl, o1, o2, o3, o4].any((c) => c.text.isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fill all fields')),
                  );
                  return;
                }
                try {
                  final newId = await _puzzleService.addPuzzle(
                    qCtrl.text,
                    [o1.text, o2.text, o3.text, o4.text],
                    correctIndex,
                  );
                  if (context.mounted) {
                    Navigator.pop(context, newId);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditPuzzleDialog(BuildContext context, Riddle puzzle) async {
    final qCtrl = TextEditingController(text: puzzle.question);
    final o1 = TextEditingController(text: puzzle.options[0]);
    final o2 = TextEditingController(text: puzzle.options[1]);
    final o3 = TextEditingController(text: puzzle.options[2]);
    final o4 = TextEditingController(text: puzzle.options[3]);
    int correctIndex = puzzle.correctIndex;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Puzzle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Question',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ...[o1, o2, o3, o4].asMap().entries.map((e) {
                  final idx = e.key;
                  final ctrl = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      controller: ctrl,
                      decoration: InputDecoration(
                        labelText: 'Option ${idx + 1}',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  );
                }).toList(),
                DropdownButtonFormField<int>(
                  value: correctIndex,
                  decoration: const InputDecoration(
                    labelText: 'Correct Option',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Option 1')),
                    DropdownMenuItem(value: 1, child: Text('Option 2')),
                    DropdownMenuItem(value: 2, child: Text('Option 3')),
                    DropdownMenuItem(value: 3, child: Text('Option 4')),
                  ],
                  onChanged: (v) => setState(() => correctIndex = v ?? 0),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if ([qCtrl, o1, o2, o3, o4].any((c) => c.text.isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fill all fields')),
                  );
                  return;
                }
                try {
                  await _puzzleService.updatePuzzle(
                    puzzle.id,
                    qCtrl.text,
                    [o1.text, o2.text, o3.text, o4.text],
                    correctIndex,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Puzzle updated')),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateDialog() async {
    final nameCtrl = TextEditingController(text: 'Math Contest');
    DateTime? startTime;
    int duration = 10; // minutes
    int count = 5;
    final selected = <String>{};
    List<Riddle> puzzles = await _puzzleService.getPuzzlesList();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Contest'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Contest Name'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.schedule),
                        label: Text(
                          startTime == null
                              ? 'Pick Start Time'
                              : ('${startTime!.toLocal()}'.split('.').first),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onPressed: () async {
                          final now = DateTime.now();
                          final date = await showDatePicker(
                            context: context,
                            initialDate: now.add(const Duration(days: 1)),
                            firstDate: now,
                            lastDate: now.add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: const TimeOfDay(hour: 10, minute: 0),
                            );
                            if (time != null) {
                              setState(() {
                                startTime = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                  time.hour,
                                  time.minute,
                                );
                              });
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: duration,
                  decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                  items: const [5, 10, 15, 20, 30]
                      .map((m) => DropdownMenuItem(value: m, child: Text('$m')))
                      .toList(),
                  onChanged: (v) => setState(() => duration = v ?? 10),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: count,
                  decoration: const InputDecoration(labelText: 'Number of puzzles'),
                  items: const [5, 10, 15].map((c) => DropdownMenuItem(value: c, child: Text('$c'))).toList(),
                  onChanged: (v) {
                    setState(() {
                      count = v ?? 5;
                      // trim selection if needed
                      while (selected.length > count) {
                        selected.remove(selected.last);
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Select $count puzzles:',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('New Puzzle'),
                      onPressed: () async {
                        final result = await _showInlineAddPuzzle(context);
                        if (result != null) {
                          puzzles = await _puzzleService.getPuzzlesList();
                          setState(() {
                            if (selected.length < count) {
                              selected.add(result);
                            }
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 220,
                  child: ListView.builder(
                    itemCount: puzzles.length,
                    itemBuilder: (context, i) {
                      final r = puzzles[i];
                      final isSelected = selected.contains(r.id);
                      return Row(
                        children: [
                          Checkbox(
                            value: isSelected,
                            onChanged: (b) {
                              setState(() {
                                if (b == true) {
                                  if (selected.length < count) selected.add(r.id);
                                } else {
                                  selected.remove(r.id);
                                }
                              });
                            },
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _showEditPuzzleDialog(context, r),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  r.question,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blueGrey),
                            tooltip: 'Edit',
                            onPressed: () => _showEditPuzzleDialog(context, r),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || startTime == null || selected.length != count) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fill all fields and select required puzzles')),
                  );
                  return;
                }
                try {
                  await _contestService.createContest(
                    name: nameCtrl.text,
                    startTime: startTime!,
                    durationMinutes: duration,
                    puzzleIds: selected.toList(),
                  );
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Contest created')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: ${e.toString()}')),
                    );
                  }
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
          fontSize: 20,
          shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo.shade700, Colors.blue.shade700],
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
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.dashboard_customize, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            const Text('Manage Contests'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Contest'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade50, Colors.blue.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('contests').orderBy('startTime').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return const Center(child: Text('No contests yet'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final d = docs[i].data();
                final id = docs[i].id;
                final name = d['name'] ?? 'Contest';
                final start = (d['startTime'] as Timestamp).toDate();
                final end = (d['endTime'] as Timestamp).toDate();
                final duration = d['durationMinutes'];
                final puzzles = (d['puzzleIds'] as List).length;
                final status = now.isBefore(start)
                    ? 'Upcoming'
                    : now.isAfter(end)
                        ? 'Finished'
                        : 'Active';
                final Color statusColor = status == 'Active'
                    ? Colors.green
                    : status == 'Upcoming'
                        ? Colors.orange
                        : Colors.blueGrey;
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [Colors.blue.withOpacity(0.04), Colors.transparent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Starts: ${start.toLocal()}'.split('.').first),
                            Text('Duration: $duration min   •   Puzzles: $puzzles'),
                          ],
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await _contestService.deleteContest(id);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Contest deleted')),
                            );
                          }
                        },
                      ),
                      onTap: () {},
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
