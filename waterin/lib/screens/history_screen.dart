import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_store.dart';
import '../utils/date_key.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _dayTitle = DateFormat('EEE, d MMM');
  final _timeFmt = DateFormat('h:mm a');

  @override
  Widget build(BuildContext context) {
    final days = widget.store.loggedDayKeys;
    final shownDays = days.take(30).toList();
    final goal = widget.store.profile.goalMl;

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (days.isEmpty)
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No history yet. Start logging water to see it here.'),
              ),
            )
          else
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Column(
                children: [
                  for (final day in shownDays) ...[
                    ListTile(
                      title: Text(_dayTitle.format(_parseDay(day))),
                      subtitle: Text(day),
                      trailing: _DayTotalChip(
                        totalMl: widget.store.totalForDayKey(day),
                        goalMl: goal,
                      ),
                      onTap: () => _openDay(day),
                    ),
                    if (day != shownDays.last) const Divider(height: 0),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  DateTime _parseDay(String day) {
    final parts = day.split('-');
    if (parts.length != 3) return DateTime.now();
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  Future<void> _openDay(String day) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _DayDetailScreen(
          store: widget.store,
          dayKeyStr: day,
          day: _parseDay(day),
          timeFmt: _timeFmt,
        ),
      ),
    );
    setState(() {});
  }
}

class _DayTotalChip extends StatelessWidget {
  const _DayTotalChip({required this.totalMl, required this.goalMl});

  final int totalMl;
  final int goalMl;

  @override
  Widget build(BuildContext context) {
    final ok = goalMl > 0 && totalMl >= goalMl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ok
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$totalMl ml',
        style: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}

class _DayDetailScreen extends StatefulWidget {
  const _DayDetailScreen({
    required this.store,
    required this.dayKeyStr,
    required this.day,
    required this.timeFmt,
  });

  final AppStore store;
  final String dayKeyStr;
  final DateTime day;
  final DateFormat timeFmt;

  @override
  State<_DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<_DayDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final entries = widget.store.entriesForDayKey(widget.dayKeyStr).reversed.toList();
    final total = widget.store.totalForDayKey(widget.dayKeyStr);
    final goal = widget.store.profile.goalMl;
    final remaining = (goal - total).clamp(0, goal);

    return Scaffold(
      appBar: AppBar(
        title: Text(dayKey(widget.day)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$total ml', style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text('Goal: $goal ml', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(
                    remaining == 0 ? 'Goal reached' : '$remaining ml left',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No entries for this day.'),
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
                      subtitle: Text(widget.timeFmt.format(e.timestamp)),
                      trailing: IconButton(
                        tooltip: 'Delete',
                        onPressed: () async {
                          await widget.store.deleteEntry(widget.dayKeyStr, e.id);
                          if (!context.mounted) return;
                          setState(() {});
                        },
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
    );
  }
}

