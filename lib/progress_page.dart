import 'package:flutter/material.dart';

import 'assignment.dart';
import 'ui.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.items, required this.today});

  final List<Assignment> items;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final weekStart = offsetDay(today, 1 - today.weekday);
    final nextWeek = offsetDay(weekStart, 7);
    final weekEnd = offsetDay(nextWeek, -1);
    final locale = MaterialLocalizations.of(context);
    final dueThisWeek = items
        .where(
          (item) =>
              !item.due.isBefore(weekStart) && item.due.isBefore(nextWeek),
        )
        .toList();
    final finishedThisWeek = items.where((item) {
      final completed = item.completedAt;
      return completed != null &&
          !completed.isBefore(weekStart) &&
          completed.isBefore(nextWeek);
    }).toList();
    final completedDue = dueThisWeek.where((item) => item.isDone).length;
    final remaining = dueThisWeek
        .where((item) => !item.isDone)
        .fold(0, (sum, item) => sum + item.minutes);
    final courses = <String, List<Assignment>>{};
    for (final item in dueThisWeek) {
      courses.putIfAbsent(item.course.toLowerCase(), () => []).add(item);
    }
    final courseNames = courses.keys.toList()..sort();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          '${locale.formatShortMonthDay(weekStart)} – ${locale.formatShortMonthDay(weekEnd)}',
          style: const TextStyle(color: muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Weekly progress',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 16),
        Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Due this week',
                style: TextStyle(color: muted, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 5),
              Text(
                '$completedDue of ${dueThisWeek.length} complete',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: dueThisWeek.isEmpty
                    ? 0
                    : completedDue / dueThisWeek.length,
                minHeight: 9,
                borderRadius: BorderRadius.circular(10),
                backgroundColor: mint,
                semanticsLabel: 'Assignments due this week completed',
              ),
              const SizedBox(height: 12),
              Text(
                '${effortLabel(remaining)} estimated work left',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Surface(
          child: Row(
            children: [
              const Icon(Icons.task_alt_outlined, color: teal),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${finishedThisWeek.length} marked complete this week',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text('By course', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          const EmptyPanel(
            Icons.event_note_outlined,
            'No deadlines this week',
            'Assignments due this week will appear here.',
          ),
        for (final key in courseNames)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _CourseProgress(items: courses[key]!),
          ),
      ],
    );
  }
}

class _CourseProgress extends StatelessWidget {
  const _CourseProgress({required this.items});

  final List<Assignment> items;

  @override
  Widget build(BuildContext context) {
    final done = items.where((item) => item.isDone).length;
    return Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  items.first.course,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$done / ${items.length}',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: done / items.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: mint,
            semanticsLabel: '${items.first.course} completion',
          ),
        ],
      ),
    );
  }
}
