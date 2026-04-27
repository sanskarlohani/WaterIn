import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_store.dart';
import '../screens/history_screen.dart';
import '../screens/settings_screen.dart';
import '../services/notifications_service.dart';
import '../utils/date_key.dart';
import '../widgets/progress_ring.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.notifications,
  });

  final AppStore store;
  final NotificationsService notifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _timeFmt = DateFormat('h:mm a');

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final profile = widget.store.profile;
    final goal = profile.goalMl;
    final total = widget.store.totalForDay(today);
    final progress = goal <= 0 ? 0.0 : (total / goal);
    final remaining = (goal - total).clamp(0, goal);
    final entries = widget.store.entriesForDay(today).reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HistoryScreen(store: widget.store),
                ),
              );
              setState(() {});
            },
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    store: widget.store,
                    notifications: widget.notifications,
                  ),
                ),
              );
              setState(() {});
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ProgressRing(
                progress: progress,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total ml',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'of $goal ml goal',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      remaining == 0 ? 'Goal reached' : '$remaining ml remaining',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _QuickAddRow(
              quickAddMl: profile.quickAddMl,
              onAdd: (ml) => _add(ml),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Log',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  dayKey(today),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (entries.isEmpty)
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No water logged yet. Add your first glass.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else
              Card(
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Column(
                  children: [
                    for (final e in entries) ...[
                      ListTile(
                        leading: const Icon(Icons.water_drop_outlined),
                        title: Text('${e.amountMl} ml'),
                        subtitle: Text(_timeFmt.format(e.timestamp)),
                        trailing: IconButton(
                          tooltip: 'Delete',
                          onPressed: () => _deleteEntry(today, e.id),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                      if (e.id != entries.last.id) const Divider(height: 0),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _customAdd(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  Future<void> _add(int ml) async {
    final entry = widget.store.addWater(ml);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${entry.amountMl} ml'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            final day = dayKey(DateTime.now());
            await widget.store.deleteEntry(day, entry.id);
          },
        ),
      ),
    );
  }

  Future<void> _deleteEntry(DateTime day, String id) async {
    final key = dayKey(day);
    widget.store.deleteEntry(key, id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry removed')),
    );
  }

  Future<void> _customAdd() async {
    final controller = TextEditingController(text: '${widget.store.profile.quickAddMl}');
    final ml = await showDialog<int?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add water'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount (ml)',
            prefixIcon: Icon(Icons.water_drop_outlined),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(controller.text.trim());
              Navigator.pop(context, v);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    final amount = (ml ?? 0);
    if (amount <= 0) return;
    await _add(amount.clamp(10, 2000));
  }
}

class _QuickAddRow extends StatelessWidget {
  const _QuickAddRow({
    required this.quickAddMl,
    required this.onAdd,
  });

  final int quickAddMl;
  final ValueChanged<int> onAdd;

  @override
  Widget build(BuildContext context) {
    final options = <int>{
      quickAddMl,
      150,
      250,
      500,
    }.toList()
      ..sort();

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Quick add', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options
                  .map(
                    (ml) => FilledButton.tonal(
                      onPressed: () => onAdd(ml),
                      child: Text('$ml ml'),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

