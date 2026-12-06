enum WorkType {
  assignment('Assignment'),
  exam('Exam'),
  project('Project'),
  reading('Reading');

  const WorkType(this.label);
  final String label;
}

DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime offsetDay(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

class Assignment {
  const Assignment({
    required this.id,
    required this.title,
    required this.course,
    required this.type,
    required this.due,
    required this.minutes,
    required this.notes,
    this.completedAt,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    final completion = json['completedAt'] as String?;
    return Assignment(
      id: json['id'] as String,
      title: json['title'] as String,
      course: json['course'] as String,
      type: WorkType.values.byName(json['type'] as String),
      due: dayOf(DateTime.parse(json['due'] as String)),
      minutes: json['minutes'] as int,
      notes: json['notes'] as String,
      completedAt: completion == null
          ? null
          : DateTime.parse(completion).toLocal(),
    );
  }

  final String id;
  final String title;
  final String course;
  final WorkType type;
  final DateTime due;
  final int minutes;
  final String notes;
  final DateTime? completedAt;

  bool get isDone => completedAt != null;

  Assignment withCompletion(DateTime? completion) => Assignment(
    id: id,
    title: title,
    course: course,
    type: type,
    due: due,
    minutes: minutes,
    notes: notes,
    completedAt: completion,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'course': course,
    'type': type.name,
    'due': due.toIso8601String(),
    'minutes': minutes,
    'notes': notes,
    'completedAt': completedAt?.toUtc().toIso8601String(),
  };
}

String effortLabel(int minutes) {
  final hours = minutes ~/ 60;
  final remaining = minutes % 60;
  if (hours == 0) return '$remaining min';
  if (remaining == 0) return '$hours h';
  return '$hours h $remaining min';
}
