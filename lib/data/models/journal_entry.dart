class JournalEntry {
  final String id;
  final DateTime createdAt;
  final String ambienceId;
  final String ambienceTitle;
  final String mood;
  final String text;

  const JournalEntry({
    required this.id,
    required this.createdAt,
    required this.ambienceId,
    required this.ambienceTitle,
    required this.mood,
    required this.text,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'ambienceId': ambienceId,
        'ambienceTitle': ambienceTitle,
        'mood': mood,
        'text': text,
      };

  factory JournalEntry.fromMap(Map<dynamic, dynamic> map) {
    return JournalEntry(
      id: map['id'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      ambienceId: map['ambienceId'] as String,
      ambienceTitle: map['ambienceTitle'] as String,
      mood: map['mood'] as String,
      text: map['text'] as String,
    );
  }

  String get textPreview {
    final lines = text.trim().split('\n');
    final firstLine = lines.first.trim();
    if (firstLine.length <= 80) return firstLine;
    return '${firstLine.substring(0, 80)}…';
  }
}
