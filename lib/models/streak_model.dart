class StreakModel {
  StreakModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.minutesStudied,
  });

  final int id;
  final int userId;
  final String date;
  final int minutesStudied;

  factory StreakModel.fromMap(Map<String, Object?> map) {
    return StreakModel(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      date: map['date'] as String? ?? '',
      minutesStudied: map['minutes_studied'] as int? ?? 0,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'date': date,
        'minutes_studied': minutesStudied,
      };
}
