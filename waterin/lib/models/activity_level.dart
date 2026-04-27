enum ActivityLevel {
  sedentary,
  moderate,
  active,
}

extension ActivityLevelX on ActivityLevel {
  String get label => switch (this) {
        ActivityLevel.sedentary => 'Sedentary',
        ActivityLevel.moderate => 'Moderate',
        ActivityLevel.active => 'Active',
      };

  double get multiplier => switch (this) {
        ActivityLevel.sedentary => 1.0,
        ActivityLevel.moderate => 1.15,
        ActivityLevel.active => 1.3,
      };

  static ActivityLevel fromName(String name) =>
      ActivityLevel.values.firstWhere((e) => e.name == name);
}

