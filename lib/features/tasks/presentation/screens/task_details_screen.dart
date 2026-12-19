import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/task_model.dart';
import '../providers/task_providers.dart';
import 'task_editor.dart';

class TaskDetailsScreen extends ConsumerWidget {
  const TaskDetailsScreen({super.key, required this.task});
  final TaskModel task;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Task details'), actions: [
      IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => TaskEditor(task: task))),
      IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async {
        final confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Delete task'), content: const Text('This task will be permanently deleted.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))]));
        if (confirm == true) { await ref.read(taskProvider.notifier).delete(task.id); if (context.mounted) Navigator.pop(context); }
      })
    ]),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Text(task.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      Text(task.description.isEmpty ? 'No description' : task.description),
      const SizedBox(height: 24),
      ListTile(leading: const Icon(Icons.flag_outlined), title: const Text('Priority'), trailing: Text(task.priority)),
      ListTile(leading: const Icon(Icons.event_outlined), title: const Text('Due date'), trailing: Text(DateFormat.yMMMd().format(task.dueDate))),
      ListTile(leading: const Icon(Icons.schedule), title: const Text('Due time'), trailing: Text(task.dueTime)),
      const SizedBox(height: 16),
      FilledButton.tonal(onPressed: () => ref.read(taskProvider.notifier).toggle(task.id, !task.isCompleted), child: Text(task.isCompleted ? 'Reopen task' : 'Mark completed')),
    ]),
  );
}
