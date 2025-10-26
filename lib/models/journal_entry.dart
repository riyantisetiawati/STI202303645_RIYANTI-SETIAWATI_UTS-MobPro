import 'dart:convert';

class JournalEntry {
  String title;
  String description;
  String imagePath;
  DateTime dateTime;

  JournalEntry({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.dateTime,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'imagePath': imagePath,
    'dateTime': dateTime.toIso8601String(),
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    title: json['title'],
    description: json['description'],
    imagePath: json['imagePath'],
    dateTime: DateTime.parse(json['dateTime']),
  );

  static String encode(List<JournalEntry> entries) =>
      json.encode(entries.map((e) => e.toJson()).toList());

  static List<JournalEntry> decode(String entries) =>
      (json.decode(entries) as List<dynamic>)
          .map((e) => JournalEntry.fromJson(e))
          .toList();
}
