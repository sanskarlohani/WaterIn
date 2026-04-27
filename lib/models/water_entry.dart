class WaterEntry {
  WaterEntry({
    required this.id,
    required this.timestampMs,
    required this.amountMl,
  });

  final String id;
  final int timestampMs;
  final int amountMl;

  DateTime get timestamp => DateTime.fromMillisecondsSinceEpoch(timestampMs);

  Map<String, Object?> toJson() => {
        'id': id,
        'timestampMs': timestampMs,
        'amountMl': amountMl,
      };

  static WaterEntry fromJson(Map<String, Object?> json) {
    return WaterEntry(
      id: json['id'] as String,
      timestampMs: (json['timestampMs'] as num).toInt(),
      amountMl: (json['amountMl'] as num).toInt(),
    );
  }
}

