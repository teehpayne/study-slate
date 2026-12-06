import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'assignment.dart';
import 'planner_store.dart';
import 'ui.dart';

class AssignmentEditor extends StatefulWidget {
  const AssignmentEditor({super.key, required this.store, this.item});

  final PlannerStore store;
  final Assignment? item;

  @override
  State<AssignmentEditor> createState() => _AssignmentEditorState();
}

class _AssignmentEditorState extends State<AssignmentEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _course = TextEditingController(text: widget.item?.course);
  late final _minutes = TextEditingController(
    text: (widget.item?.minutes ?? 30).toString(),
  );
  late final _notes = TextEditingController(text: widget.item?.notes);
  late var _due = widget.item?.due ?? dayOf(DateTime.now());
  late var _type = widget.item?.type ?? WorkType.assignment;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _minutes.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2000),
      lastDate: DateTime(2200),
    );
    if (chosen != null && mounted) setState(() => _due = chosen);
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final success = await widget.store.save(
      Assignment(
        id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: _title.text.trim(),
        course: _course.text.trim(),
        type: _type,
        due: _due,
        minutes: int.parse(_minutes.text),
        notes: _notes.text.trim(),
        completedAt: widget.item?.completedAt,
      ),
    );
    if (!mounted) return;
    if (success) {
      Navigator.pop(
        context,
        widget.item == null ? 'Assignment added' : 'Changes saved',
      );
    } else {
      setState(() => _busy = false);
      _showError();
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete assignment?'),
        content: Text(
          '“${widget.item!.title}” will be removed from your planner.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;
    setState(() => _busy = true);
    final success = await widget.store.remove(widget.item!.id);
    if (!mounted) return;
    if (success) {
      Navigator.pop(context, 'Assignment deleted');
    } else {
      setState(() => _busy = false);
      _showError();
    }
  }

  void _showError() => ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Could not save to this device. Try again.')),
  );

  @override
  Widget build(BuildContext context) {
    final editing = widget.item != null;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(editing ? 'Edit assignment' : 'New assignment'),
          actions: [
            if (editing)
              IconButton(
                tooltip: 'Delete assignment',
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SafeArea(
              top: false,
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    Surface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _title,
                            enabled: !_busy,
                            maxLength: 80,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Assignment title',
                              counterText: '',
                            ),
                            validator: (value) =>
                                value!.trim().isEmpty ? 'Enter a title.' : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _course,
                            enabled: !_busy,
                            maxLength: 40,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Course',
                              counterText: '',
                            ),
                            validator: (value) => value!.trim().isEmpty
                                ? 'Enter a course.'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<WorkType>(
                            initialValue: _type,
                            decoration: const InputDecoration(
                              labelText: 'Work type',
                            ),
                            items: [
                              for (final type in WorkType.values)
                                DropdownMenuItem(
                                  value: type,
                                  child: Text(type.label),
                                ),
                            ],
                            onChanged: _busy
                                ? null
                                : (value) => setState(() => _type = value!),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _pickDate,
                            icon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                            ),
                            label: Text(
                              'Due ${MaterialLocalizations.of(context).formatMediumDate(_due)}',
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _minutes,
                            enabled: !_busy,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Estimated minutes',
                            ),
                            validator: (value) {
                              final minutes = int.tryParse(value ?? '');
                              return minutes == null ||
                                      minutes < 1 ||
                                      minutes > 1440
                                  ? 'Enter 1 to 1,440 minutes.'
                                  : null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _notes,
                            enabled: !_busy,
                            minLines: 2,
                            maxLines: 4,
                            maxLength: 500,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Notes (optional)',
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _busy ? null : _save,
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(editing ? 'Save changes' : 'Add assignment'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
