import 'dart:async';

import 'package:flutter/material.dart';

import 'assignment.dart';
import 'assignment_editor.dart';
import 'planner_store.dart';
import 'progress_page.dart';
import 'ui.dart';

enum StatusFilter {
  open('To do'),
  done('Done'),
  all('All');

  const StatusFilter(this.label);
  final String label;
}

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key, required this.store});

  final PlannerStore store;

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  final _search = TextEditingController();
  int _tab = 0;
  StatusFilter _filter = StatusFilter.open;
  DateTime _today = dayOf(DateTime.now());
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      final today = dayOf(DateTime.now());
      if (today != _today) setState(() => _today = today);
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _edit([Assignment? item]) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AssignmentEditor(store: widget.store, item: item),
      ),
    );
    if (!mounted || message == null) return;
    if (item == null) {
      _search.clear();
      setState(() {
        _tab = 0;
        _filter = StatusFilter.open;
      });
    }
    _feedback(message);
  }

  Future<void> _toggle(Assignment item) async {
    final success = await widget.store.save(
      item.withCompletion(item.isDone ? null : DateTime.now()),
    );
    if (!mounted) return;
    _feedback(
      success
          ? (item.isDone ? 'Moved back to To do' : 'Marked complete')
          : 'Could not save to this device. Try again.',
    );
  }

  void _feedback(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final store = widget.store;
      final ready = !store.loading && !store.loadFailed;
      return Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: mint,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.auto_stories_outlined,
                    color: teal,
                    size: 20,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Text('Study Slate'),
            ],
          ),
        ),
        body: SizedBox.expand(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: _body(store),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (tab) {
            FocusScope.of(context).unfocus();
            setState(() => _tab = tab);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.view_agenda_outlined),
              selectedIcon: Icon(Icons.view_agenda),
              label: 'Planner',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              label: 'Progress',
            ),
          ],
        ),
        floatingActionButton: ready && _tab == 0
            ? FloatingActionButton.extended(
                backgroundColor: teal,
                foregroundColor: Colors.white,
                onPressed: store.saving ? null : () => _edit(),
                icon: const Icon(Icons.add),
                label: const Text('New assignment'),
              )
            : null,
      );
    },
  );

  Widget _body(PlannerStore store) {
    if (store.loading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading assignments'),
      );
    }
    if (store.loadFailed) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: EmptyPanel(
          Icons.cloud_off_outlined,
          'Could not load your planner',
          'Your saved data could not be read. Try loading it again.',
          action: FilledButton(
            onPressed: store.load,
            child: const Text('Retry'),
          ),
        ),
      );
    }
    if (_tab == 1) return ProgressPage(items: store.items, today: _today);

    final query = _search.text.trim().toLowerCase();
    final visible =
        store.items.where((item) {
          final matches = [
            item.title,
            item.course,
            item.type.label,
            item.notes,
          ].any((field) => field.toLowerCase().contains(query));
          return matches &&
              switch (_filter) {
                StatusFilter.open => !item.isDone,
                StatusFilter.done => item.isDone,
                StatusFilter.all => true,
              };
        }).toList()..sort((a, b) {
          final byDate = a.due.compareTo(b.due);
          return byDate == 0
              ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
              : byDate;
        });
    final groups = <String, List<Assignment>>{
      'Overdue': [],
      'Due today': [],
      'Coming up': [],
      'Completed': [],
    };
    for (final item in visible) {
      final group = item.isDone
          ? 'Completed'
          : item.due.isBefore(_today)
          ? 'Overdue'
          : item.due == _today
          ? 'Due today'
          : 'Coming up';
      groups[group]!.add(item);
    }
    final open = store.items.where((item) => !item.isDone);
    final urgent = open.where((item) => !item.due.isAfter(_today)).toList();
    final minutes = urgent.fold(0, (total, item) => total + item.minutes);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
      children: [
        Text(
          MaterialLocalizations.of(context).formatFullDate(_today),
          style: const TextStyle(color: muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text('Your planner', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: ink,
            gradient: const LinearGradient(
              colors: [Color(0xff153b32), Color(0xff24624f)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Due today or overdue',
                      style: TextStyle(
                        color: mint,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${urgent.length} ${urgent.length == 1 ? 'assignment' : 'assignments'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${effortLabel(minutes)} estimated effort',
                      style: const TextStyle(color: mint),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.event_available_outlined, color: mint, size: 40),
            ],
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search assignments or courses',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(_search.clear),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final filter in StatusFilter.values)
              ChoiceChip(
                label: Text(filter.label),
                selected: _filter == filter,
                showCheckmark: false,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          EmptyPanel(
            store.items.isEmpty ? Icons.note_add_outlined : Icons.search_off,
            store.items.isEmpty
                ? 'Your slate is clear'
                : 'No matching assignments',
            store.items.isEmpty
                ? 'Add your first deadline to start planning.'
                : 'Try another search or choose a different status.',
          ),
        for (final group in groups.entries)
          if (group.value.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 9),
              child: Text(
                group.key,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final item in group.value)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AssignmentCard(
                  item: item,
                  onEdit: store.saving ? null : () => _edit(item),
                  onToggle: store.saving ? null : () => _toggle(item),
                ),
              ),
          ],
      ],
    );
  }
}

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    super.key,
    required this.item,
    this.onEdit,
    this.onToggle,
  });

  final Assignment item;
  final VoidCallback? onEdit;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) => Surface(
    padding: EdgeInsets.zero,
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.fromLTRB(13, 7, 6, 7),
      onTap: onEdit,
      leading: DecoratedBox(
        decoration: BoxDecoration(
          color: item.type.tint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(item.type.icon, size: 20, color: ink),
        ),
      ),
      title: Text(
        item.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${item.course} · ${item.type.label}\n${MaterialLocalizations.of(context).formatShortMonthDay(item.due)} · ${effortLabel(item.minutes)}',
        style: const TextStyle(color: muted),
      ),
      isThreeLine: true,
      trailing: IconButton(
        tooltip: item.isDone
            ? 'Reopen ${item.title}'
            : 'Complete ${item.title}',
        onPressed: onToggle,
        icon: Icon(
          item.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          color: teal,
        ),
      ),
    ),
  );
}
