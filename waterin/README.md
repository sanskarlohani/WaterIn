# WaterIn — Water Intake Tracker (Daily Hydration App)

WaterIn is a Flutter app to **log daily water intake**, set a **personalized hydration goal** based on your weight and activity level, and (on supported platforms) enable **reminders** so you don’t forget to drink water.

## Features

- **Onboarding**: enter weight + activity level, get a suggested daily goal (ml/day), customize quick-add amount
- **Daily tracking**: progress ring, quick-add buttons, custom add, undo, and delete entries
- **Settings**: update weight/activity/goal, quick-add amount, reminders window + interval, reset app data
- **Local persistence**: saves profile, reminders, and logs locally using `shared_preferences`

## Tech

- **Flutter** (Material 3)
- **Local storage**: `shared_preferences`
- **Date formatting**: `intl`
- **Reminders**: `flutter_local_notifications` + `timezone`

## Getting started

### Prerequisites

- Flutter SDK installed and set up (`flutter doctor` should be green)

### Install dependencies

```bash
flutter pub get
```

### Run

- **Android (recommended for reminders)**:

```bash
flutter run -d android
```

- **Web (Chrome)**:

```bash
flutter run -d chrome
```

## Reminders (important note)

- **Flutter Web**: notifications are **not supported** by `flutter_local_notifications`, so reminders are disabled in the UI.
- **Android**: the app requests notification permission and schedules reminders within your chosen time window and interval.

## Project structure

- `lib/app/`: app bootstrap + theme
- `lib/data/`: `AppStore` (persistence + state)
- `lib/models/`: profile, reminders, entries
- `lib/screens/`: onboarding, home, settings
- `lib/services/`: notifications scheduling
- `lib/widgets/`: UI components (progress ring, etc.)
