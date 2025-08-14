import 'dart:convert';

class StudyEntry {
  final String id;
  final DateTime createdAt;
  final String? text;
  final String? imagePath;
  final String title;
  final List<String> tags;
  final int minutes; // duration in minutes for the session

  StudyEntry({
    required this.id,
    required this.createdAt,
    required this.title,
    required this.tags,
    required this.minutes,
    this.text,
    this.imagePath,
  });

  StudyEntry copyWith({
    String? id,
    DateTime? createdAt,
    String? text,
    String? imagePath,
    String? title,
    List<String>? tags,
    int? minutes,
  }) {
    return StudyEntry(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      text: text ?? this.text,
      imagePath: imagePath ?? this.imagePath,
      title: title ?? this.title,
      tags: tags ?? this.tags,
      minutes: minutes ?? this.minutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'text': text,
        'imagePath': imagePath,
        'title': title,
        'tags': tags,
        'minutes': minutes,
      };

  factory StudyEntry.fromJson(Map<String, dynamic> json) => StudyEntry(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        text: json['text'] as String?,
        imagePath: json['imagePath'] as String?,
        title: json['title'] as String? ?? '',
        tags: (json['tags'] as List<dynamic>? ?? []).cast<String>(),
        minutes: json['minutes'] as int? ?? 0,
      );

  static List<StudyEntry> listFromJsonString(String? source) {
    if (source == null || source.isEmpty) return [];
    final list = jsonDecode(source) as List<dynamic>;
    return list.map((e) => StudyEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String listToJsonString(List<StudyEntry> entries) {
    return jsonEncode(entries.map((e) => e.toJson()).toList());
  }
}