import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/task_model.dart';
import '../providers/task_providers.dart';
import 'task_editor.dart';
import 'task_details_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskProvider);
    final user = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Hello, ${user?.name.split(' ').first ?? 'there'}'), actions: [IconButton(onPressed: () => ref.read(taskProvider.notifier).refresh(), icon: const Icon(Icons.refresh))]),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => const TaskEditor()), icon: const Icon(Icons.add), label: const Text('New task')),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(ref.read(apiClientProvider).getErrorMessage(error))),
        data: (tasks) {
          final now = DateTime.now();
          final overdue = tasks.where((task) => !task.isCompleted && taskDate(task).isBefore(now)).length;
          final upcoming = tasks.where((task) => !task.isCompleted && !taskDate(task).isBefore(now)).length;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), children: [
            Wrap(spacing: 10, runSpacing: 10, children: [
              stat(context, 'Total', tasks.length, Icons.layers_outlined, AppTheme.indigo),
              stat(context, 'Pending', tasks.where((task) => !task.isCompleted).length, Icons.pending_actions_outlined, Colors.orange),
              stat(context, 'Completed', tasks.where((task) => task.isCompleted).length, Icons.check_circle_outline, AppTheme.teal),
              stat(context, 'Overdue', overdue, Icons.warning_amber_rounded, Colors.red),
              stat(context, 'Upcoming', upcoming, Icons.upcoming_outlined, Colors.blue),
            ]),
            const SizedBox(height: 24),
            Text('Task overview', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            if (tasks.isEmpty) const EmptyState(title: 'No tasks yet', message: 'Create your first task to get started.'),
            ...tasks.take(8).map((task) => TaskCard(task: task)),
          ]);
        },
      ),
    );
  }

  Widget stat(BuildContext context, String label, int value, IconData icon, Color color) => SizedBox(
        width: (MediaQuery.sizeOf(context).width - 42) / 2,
        child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [CircleAvatar(backgroundColor: color.withValues(alpha: 0.12), child: Icon(icon, color: color)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)), Text(label, overflow: TextOverflow.ellipsis)]))]))),
      );
}

class TaskCard extends ConsumerWidget {
  const TaskCard({super.key, required this.task});
  final TaskModel task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = task.priority == 'High' ? Colors.red : task.priority == 'Medium' ? Colors.orange : AppTheme.teal;
    return Card(margin: const EdgeInsets.only(bottom: 10), child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task))), child: Padding(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Checkbox(value: task.isCompleted, onChanged: (value) => ref.read(taskProvider.notifier).toggle(task.id, value ?? false)),
      const SizedBox(width: 4),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(task.title, style: TextStyle(fontWeight: FontWeight.w800, decoration: task.isCompleted ? TextDecoration.lineThrough : null)),
        if (task.description.isNotEmpty) ...[const SizedBox(height: 4), Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Theme.of(context).colorScheme.outline))],
        const SizedBox(height: 8),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)), child: Text(task.priority, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12))), Text('${DateFormat.yMMMd().format(task.dueDate)} · ${task.dueTime}', style: const TextStyle(fontSize: 12))]),
      ])),
    ]))));
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 36), child: Column(children: [const Icon(Icons.task_alt_outlined, size: 48, color: AppTheme.teal), const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(message, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.outline))]));
}

DateTime taskDate(TaskModel task) {
  final parts = task.dueTime.split(':');
  return DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day, int.parse(parts[0]), int.parse(parts[1]));
}
