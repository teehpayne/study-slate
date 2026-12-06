import 'package:flutter/material.dart';

import 'assignment.dart';

const ink = Color(0xff142d29);
const teal = Color(0xff225e51);
const mint = Color(0xffd7eedf);
const paper = Color(0xfff5f7ef);
const muted = Color(0xff52665d);
const line = Color(0xffdfe7db);

extension WorkTypeStyle on WorkType {
  IconData get icon => switch (this) {
    WorkType.assignment => Icons.assignment_outlined,
    WorkType.exam => Icons.quiz_outlined,
    WorkType.project => Icons.layers_outlined,
    WorkType.reading => Icons.menu_book_outlined,
  };

  Color get tint => switch (this) {
    WorkType.assignment => mint,
    WorkType.exam => const Color(0xfff7e6d3),
    WorkType.project => const Color(0xffe9e3f6),
    WorkType.reading => const Color(0xffe4ebf8),
  };
}

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel(
    this.icon,
    this.title,
    this.message, {
    super.key,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Surface(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Icon(icon, color: teal, size: 30),
        const SizedBox(height: 12),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted),
        ),
        if (action != null) ...[const SizedBox(height: 14), action!],
      ],
    ),
  );
}
