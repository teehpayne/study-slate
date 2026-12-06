import 'package:flutter_test/flutter_test.dart';
import 'package:study_slate/assignment.dart';

void main() {
  test('completion and date-only deadlines survive a JSON round trip', () {
    final item = Assignment(
      id: '1',
      title: 'Review chapter 3',
      course: 'Biology',
      type: WorkType.reading,
      due: DateTime(2026, 12, 7),
      minutes: 75,
      notes: 'Review the diagrams.',
      completedAt: DateTime(2026, 12, 6, 21),
    );
    final restored = Assignment.fromJson(item.toJson());
    expect(restored.toJson(), item.toJson());
    expect(restored.due, DateTime(2026, 12, 7));
    expect(restored.isDone, isTrue);
    expect(restored.withCompletion(null).isDone, isFalse);
    expect(restored.withCompletion(null).notes, item.notes);
    expect(effortLabel(restored.minutes), '1 h 15 min');
  });

  test('day offsets work over a month and year boundary', () {
    expect(offsetDay(DateTime(2026, 12, 31), 1), DateTime(2027));
  });
}
