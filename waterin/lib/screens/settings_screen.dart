import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/activity_level.dart';
import '../models/hydration_profile.dart';
import '../models/reminder_settings.dart';
import '../services/notifications_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.notifications,
  });

  final AppStore store;
  final NotificationsService notifications;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _weightCtrl;
  late ActivityLevel _activity;
  late int _goalMl;
  late int _quickAddMl;

  late bool _remindersEnabled;
  late int _startHour;
  late int _endHour;
  late int _intervalMin;

  @override
  void initState() {
    super.initState();
    final p = widget.store.profile;
    _weightCtrl = TextEditingController(text: p.weightKg.toStringAsFixed(1));
    _activity = p.activityLevel;
    _goalMl = p.goalMl;
    _quickAddMl = p.quickAddMl;

    final r = widget.store.reminders;
    _remindersEnabled = r.enabled;
    _startHour = r.startHour;
    _endHour = r.endHour;
    _intervalMin = r.intervalMinutes;
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  double _weightKg() {
    final v = double.tryParse(_weightCtrl.text.trim());
    return (v ?? widget.store.profile.weightKg).clamp(30, 250);
  }

  @override
  Widget build(BuildContext context) {
    final recommended = recommendGoalMl(weightKg: _weightKg(), activityLevel: _activity);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Hydration goal', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _weightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.monitor_weight_outlined),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ActivityLevel>(
                    initialValue: _activity,
                    decoration: const InputDecoration(
                      labelText: 'Activity level',
                      prefixIcon: Icon(Icons.directions_run_outlined),
                    ),
                    items: ActivityLevel.values
                        .map((a) => DropdownMenuItem(value: a, child: Text(a.label)))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _activity = v ?? _activity;
                    }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Goal: $_goalMl ml',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _goalMl = recommended),
                        child: const Text('Use suggested'),
                      ),
                    ],
                  ),
                  Slider(
                    min: 1200,
                    max: 5000,
                    divisions: ((5000 - 1200) / 50).round(),
                    value: _goalMl.toDouble(),
                    label: '$_goalMl ml',
                    onChanged: (v) => setState(() => _goalMl = v.round()),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [150, 200, 250, 300, 350, 500]
                        .map(
                          (ml) => ChoiceChip(
                            label: Text('$ml ml quick add'),
                            selected: _quickAddMl == ml,
                            onSelected: (_) => setState(() => _quickAddMl = ml),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      await widget.store.saveProfile(
                        HydrationProfile(
                          weightKg: _weightKg(),
                          activityLevel: _activity,
                          goalMl: _goalMl,
                          quickAddMl: _quickAddMl,
                        ),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile saved')),
                      );
                    },
                    child: const Text('Save profile'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Reminders', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _remindersEnabled,
                    title: const Text('Enable reminders'),
                    subtitle: Text(
                      widget.notifications.supportsNotifications
                          ? 'We’ll notify you during the day.'
                          : (kIsWeb
                              ? 'Notifications aren’t supported on Flutter Web.'
                              : 'Notifications not available on this device.'),
                    ),
                    onChanged: widget.notifications.supportsNotifications
                        ? (v) => setState(() => _remindersEnabled = v)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _startHour,
                          decoration: const InputDecoration(labelText: 'Start hour'),
                          items: List.generate(
                            24,
                            (h) => DropdownMenuItem(value: h, child: Text('${h.toString().padLeft(2, '0')}:00')),
                          ),
                          onChanged: _remindersEnabled
                              ? (v) => setState(() => _startHour = v ?? _startHour)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _endHour,
                          decoration: const InputDecoration(labelText: 'End hour'),
                          items: List.generate(
                            24,
                            (h) => DropdownMenuItem(value: h, child: Text('${h.toString().padLeft(2, '0')}:00')),
                          ),
                          onChanged: _remindersEnabled
                              ? (v) => setState(() => _endHour = v ?? _endHour)
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _intervalMin,
                    decoration: const InputDecoration(labelText: 'Interval'),
                    items: const [
                      DropdownMenuItem(value: 45, child: Text('Every 45 minutes')),
                      DropdownMenuItem(value: 60, child: Text('Every 1 hour')),
                      DropdownMenuItem(value: 90, child: Text('Every 1.5 hours')),
                      DropdownMenuItem(value: 120, child: Text('Every 2 hours')),
                      DropdownMenuItem(value: 180, child: Text('Every 3 hours')),
                    ],
                    onChanged: _remindersEnabled
                        ? (v) => setState(() => _intervalMin = v ?? _intervalMin)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: widget.notifications.supportsNotifications
                        ? () async {
                            if (_startHour == _endHour) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Start and end hour cannot be the same.')),
                              );
                              return;
                            }
                            final settings = ReminderSettings(
                              enabled: _remindersEnabled,
                              startHour: _startHour,
                              endHour: _endHour,
                              intervalMinutes: _intervalMin,
                            );
                            await widget.store.saveReminders(settings);
                            await widget.notifications.scheduleReminders(settings);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(_remindersEnabled
                                    ? 'Reminders scheduled'
                                    : 'Reminders disabled'),
                              ),
                            );
                          }
                        : null,
                    child: const Text('Save reminders'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Danger zone', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
              title: const Text('Reset all data'),
              subtitle: const Text('Deletes your profile, logs, and reminders.'),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Reset all data?'),
                    content: const Text('This cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );
                if (ok != true) return;
                await widget.store.clearAllData();
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}

