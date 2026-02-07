import 'package:hive/hive.dart';

part 'event_model.g.dart';

@HiveType(typeId: 0)
class EventModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  String? description;

  @HiveField(4)
  int color;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  bool showYears;

  @HiveField(7)
  bool showMonths;

  @HiveField(8)
  bool showWeeks;

  @HiveField(9)
  bool showDays;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    this.description,
    required this.color,
    required this.createdAt,
    this.showYears = true,
    this.showMonths = true,
    this.showWeeks = true,
    this.showDays = true,
  });

  /// Returns true if the event date has passed
  bool get isPassed => date.isBefore(DateTime.now());

  /// Status text: "Passed" or "Left"
  String get status => isPassed ? 'Passed' : 'Left';

  EventModel copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? description,
    int? color,
    DateTime? createdAt,
    bool? showYears,
    bool? showMonths,
    bool? showWeeks,
    bool? showDays,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      description: description ?? this.description,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      showYears: showYears ?? this.showYears,
      showMonths: showMonths ?? this.showMonths,
      showWeeks: showWeeks ?? this.showWeeks,
      showDays: showDays ?? this.showDays,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'description': description,
      'color': color,
      'createdAt': createdAt.toIso8601String(),
      'showYears': showYears,
      'showMonths': showMonths,
      'showWeeks': showWeeks,
      'showDays': showDays,
    };
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
      color: json['color'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      showYears: json['showYears'] as bool? ?? true,
      showMonths: json['showMonths'] as bool? ?? true,
      showWeeks: json['showWeeks'] as bool? ?? true,
      showDays: json['showDays'] as bool? ?? true,
    );
  }
}
