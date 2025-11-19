class CompletedActivity {
  final String activityId;
  final DateTime date;

  const CompletedActivity({required this.activityId, required this.date});


  Map<String, dynamic> toJson() => {
        'activityId': activityId,
        'date': date.toIso8601String(),
      };
  factory CompletedActivity.fromJson(Map<String, dynamic> json) =>
      CompletedActivity(
        activityId: json['activityId'] ?? '',
        date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      );
}
