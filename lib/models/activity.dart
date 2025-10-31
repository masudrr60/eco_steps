class ActivityDef {
  final String id;
  final String title;
  final int points;

  const ActivityDef({required this.id, required this.title, required this.points});

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'points': points,
      };

  factory ActivityDef.fromJson(Map<String, dynamic> json) => ActivityDef(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        points: (json['points'] ?? 0) as int,
      );
}
