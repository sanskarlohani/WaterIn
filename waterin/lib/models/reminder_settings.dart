class ReminderSettings {
  ReminderSettings({
    required this.enabled,
    required this.startHour,
    required this.endHour,
    required this.intervalMinutes,
  });

  final bool enabled;
  final int startHour;
  final int endHour;
  final int intervalMinutes;

  Map<String, Object?> toJson() => {
        'enabled': enabled,
        'startHour': startHour,
        'endHour': endHour,
        'intervalMinutes': intervalMinutes,
      };

  static ReminderSettings fromJson(Map<String, Object?> json) {
    return ReminderSettings(
      enabled: (json['enabled'] as bool?) ?? false,
      startHour: (json['startHour'] as num?)?.toInt() ?? 9,
      endHour: (json['endHour'] as num?)?.toInt() ?? 21,
      intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 90,
    );
  }

  static ReminderSettings defaults() => ReminderSettings(
        enabled: false,
        startHour: 9,
        endHour: 21,
        intervalMinutes: 90,
      );
}

