import 'activity_level.dart';

class HydrationProfile {
  HydrationProfile({
    required this.weightKg,
    required this.activityLevel,
    required this.goalMl,
    required this.quickAddMl,
  });

  final double weightKg;
  final ActivityLevel activityLevel;
  final int goalMl;
  final int quickAddMl;

  Map<String, Object?> toJson() => {
        'weightKg': weightKg,
        'activityLevel': activityLevel.name,
        'goalMl': goalMl,
        'quickAddMl': quickAddMl,
      };

  static HydrationProfile fromJson(Map<String, Object?> json) {
    return HydrationProfile(
      weightKg: (json['weightKg'] as num).toDouble(),
      activityLevel: ActivityLevelX.fromName(json['activityLevel'] as String),
      goalMl: (json['goalMl'] as num).toInt(),
      quickAddMl: (json['quickAddMl'] as num?)?.toInt() ?? 250,
    );
  }
}

int recommendGoalMl({
  required double weightKg,
  required ActivityLevel activityLevel,
}) {
  final base = weightKg * 35.0;
  final adjusted = base * activityLevel.multiplier;
  final roundedTo50 = (adjusted / 50.0).round() * 50;
  return roundedTo50.clamp(1200, 5000);
}

