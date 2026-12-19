import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/task_providers.dart';
import 'dashboard_screen.dart';
import 'task_editor.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final search = TextEditingController();
  String? priority;
  String? status;
  bool overdue = false;
  bool upcoming = false;

  void apply() => ref.read(taskProvider.notifier).refresh(search: search.text, priority: priority, status: status, overdue: overdue, upcoming: upcoming);

  @override
  void dispose() { search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(taskProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My tasks'), actions: [IconButton(onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => const TaskEditor()), icon: const Icon(Icons.add))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: TextField(controller: search, onChanged: (_) => apply(), decoration: const InputDecoration(hintText: 'Search tasks', prefixIcon: Icon(Icons.search)))),
        SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
          for (final item in const ['Low', 'Medium', 'High']) ...[FilterChip(label: Text(item), selected: priority == item, onSelected: (v) { setState(() => priority = v ? item : null); apply(); }), const SizedBox(width: 8)],
          FilterChip(label: const Text('Completed'), selected: status == 'completed', onSelected: (v) { setState(() => status = v ? 'completed' : null); apply(); }), const SizedBox(width: 8),
          FilterChip(label: const Text('Pending'), selected: status == 'pending', onSelected: (v) { setState(() => status = v ? 'pending' : null); apply(); }), const SizedBox(width: 8),
          FilterChip(label: const Text('Overdue'), selected: overdue, onSelected: (v) { setState(() { overdue = v; if (v) upcoming = false; }); apply(); }), const SizedBox(width: 8),
          FilterChip(label: const Text('Upcoming'), selected: upcoming, onSelected: (v) { setState(() { upcoming = v; if (v) overdue = false; }); apply(); }), const SizedBox(width: 8),
          TextButton(onPressed: () { setState(() { search.clear(); priority = null; status = null; overdue = false; upcoming = false; }); apply(); }, child: const Text('Clear')),
        ])),
        const SizedBox(height: 8),
        Expanded(child: tasksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text(ref.read(apiClientProvider).getErrorMessage(error))),
          data: (tasks) => tasks.isEmpty
              ? const EmptyState(title: 'No matching tasks', message: 'Try changing your search or filters.')
              : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: tasks.map((task) => TaskCard(task: task)).toList()),
        )),
      ]),
    );
  }
}
