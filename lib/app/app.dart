import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../services/notifications_service.dart';
import 'theme.dart';

class WaterInApp extends StatefulWidget {
  const WaterInApp({super.key});

  @override
  State<WaterInApp> createState() => _WaterInAppState();
}

class _WaterInAppState extends State<WaterInApp> {
  final _store = AppStore();
  final _notifications = NotificationsService();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _store.init();
    await _notifications.init();
    await _notifications.rescheduleFromStore(_store);
    setState(() {});
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WaterIn',
      theme: buildWaterInTheme(),
      debugShowCheckedModeBanner: false,
      home: _RootGate(
        store: _store,
        notifications: _notifications,
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate({
    required this.store,
    required this.notifications,
  });

  final AppStore store;
  final NotificationsService notifications;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return store.hasProfile
            ? HomeScreen(store: store, notifications: notifications)
            : OnboardingScreen(store: store);
      },
    );
  }
}

