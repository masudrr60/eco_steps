class EcoTip {
  final int id;
  final String text;
  final List<String> tags;


  const EcoTip({required this.id, required this.text, required this.tags});

  factory EcoTip.fromJson(Map<String, dynamic> json) => EcoTip(
        id: json['id'] ?? 0,
        text: json['text'] ?? '',
        tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}
