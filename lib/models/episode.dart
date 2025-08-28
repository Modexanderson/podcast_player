// models/episode.dart

class Episode {
  final int id;
  final String title;
  final String description;
  final bool played;

  const Episode({
    required this.id,
    required this.title,
    required this.description,
    required this.played,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      played: json['played'] as bool,
    );
  }

  Episode copyWith({
    int? id,
    String? title,
    String? description,
    bool? played,
  }) {
    return Episode(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      played: played ?? this.played,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Episode && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Episode(id: $id, title: $title, played: $played)';
  }
}
