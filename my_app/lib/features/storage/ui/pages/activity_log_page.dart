import 'package:flutter/material.dart';

import '../../data/activity_log_repository.dart';
import '../../models/activity_log_entry.dart';

class ActivityLogPage extends StatefulWidget {
  const ActivityLogPage({super.key, required this.repository});

  final ActivityLogRepository repository;

  @override
  State<ActivityLogPage> createState() => _ActivityLogPageState();
}

class _ActivityLogPageState extends State<ActivityLogPage> {
  late Future<List<ActivityLogEntry>> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.repository.getEntries();
  }

  Future<void> _refresh() async {
    final entries = widget.repository.getEntries();
    setState(() => _entries = entries);
    await entries;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity log')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<ActivityLogEntry>>(
          future: _entries,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Icon(Icons.error_outline, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Could not load the activity log.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(snapshot.error.toString()),
                ],
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final entries = snapshot.data!;
            if (entries.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  Icon(Icons.history, size: 40),
                  SizedBox(height: 12),
                  Text(
                    'No activity recorded yet.',
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(_iconFor(entry.entityType)),
                    ),
                    title: Text(entry.action),
                    subtitle: Text(
                      '${entry.summary}\n'
                      '${entry.actor} · ${entry.occurredAt.toLocal()}',
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  IconData _iconFor(String entityType) => switch (entityType) {
    'Item' => Icons.inventory_2_outlined,
    'Stock movement' => Icons.swap_horiz,
    'Location' => Icons.warehouse_outlined,
    'Stock count' => Icons.fact_check_outlined,
    'Supplier/customer' => Icons.people_outline,
    'User' => Icons.manage_accounts_outlined,
    _ => Icons.history,
  };
}
