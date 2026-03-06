class Ambience {
  final String id;
  final String title;
  final String tag;
  final int durationMinutes;
  final String description;
  final List<String> sensoryRecipes;
  final String imageUrl;

  const Ambience({
    required this.id,
    required this.title,
    required this.tag,
    required this.durationMinutes,
    required this.description,
    required this.sensoryRecipes,
    required this.imageUrl,
  });

  factory Ambience.fromJson(Map<String, dynamic> json) {
    return Ambience(
      id: json['id'] as String,
      title: json['title'] as String,
      tag: json['tag'] as String,
      durationMinutes: json['durationMinutes'] as int,
      description: json['description'] as String,
      sensoryRecipes: List<String>.from(json['sensoryRecipes'] as List),
      imageUrl: json['imageUrl'] as String,
    );
  }

  Duration get duration => Duration(minutes: durationMinutes);

  String get durationLabel {
    if (durationMinutes == 1) return '1 min';
    return '$durationMinutes mins';
  }
}
