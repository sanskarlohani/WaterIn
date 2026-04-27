import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/activity_level.dart';
import '../models/hydration_profile.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _weightCtrl = TextEditingController(text: '70');
  ActivityLevel _activity = ActivityLevel.moderate;
  int _quickAddMl = 250;
  int? _manualGoal;

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  double _weightKg() {
    final v = double.tryParse(_weightCtrl.text.trim());
    return (v ?? 70).clamp(30, 250);
  }

  @override
  Widget build(BuildContext context) {
    final weightKg = _weightKg();
    final recommended = recommendGoalMl(weightKg: weightKg, activityLevel: _activity);
    final goalMl = _manualGoal ?? recommended;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to WaterIn'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Set your daily hydration goal',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'We’ll suggest a goal using your weight and activity. You can adjust it anytime.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            _Card(
              title: 'Your profile',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _weightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      hintText: 'e.g. 70',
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
                        .map(
                          (a) => DropdownMenuItem(
                            value: a,
                            child: Text(a.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() {
                      _activity = v ?? _activity;
                      _manualGoal = null;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Card(
              title: 'Daily goal',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$goalMl ml',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() => _manualGoal = null),
                        icon: const Icon(Icons.auto_awesome_outlined),
                        label: const Text('Use suggested'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Suggested: $recommended ml/day',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Slider(
                    min: 1200,
                    max: 5000,
                    divisions: ((5000 - 1200) / 50).round(),
                    value: goalMl.toDouble(),
                    label: '$goalMl ml',
                    onChanged: (v) => setState(() => _manualGoal = v.round()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Card(
              title: 'Quick add amount',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [150, 200, 250, 300, 350, 500]
                    .map(
                      (ml) => ChoiceChip(
                        label: Text('$ml ml'),
                        selected: _quickAddMl == ml,
                        onSelected: (_) => setState(() => _quickAddMl = ml),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () async {
                final profile = HydrationProfile(
                  weightKg: weightKg,
                  activityLevel: _activity,
                  goalMl: goalMl,
                  quickAddMl: _quickAddMl,
                );
                await widget.store.saveProfile(profile);
              },
              icon: const Icon(Icons.water_drop_outlined),
              label: const Text('Start tracking'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

