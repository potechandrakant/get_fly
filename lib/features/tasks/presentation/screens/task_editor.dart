import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/task_model.dart';
import '../providers/task_providers.dart';

class TaskEditor extends ConsumerStatefulWidget {
  const TaskEditor({super.key, this.task});
  final TaskModel? task;

  @override
  ConsumerState<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends ConsumerState<TaskEditor> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController title;
  late final TextEditingController description;
  late DateTime dueDate;
  late TimeOfDay dueTime;
  late String priority;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.task?.title);
    description = TextEditingController(text: widget.task?.description);
    dueDate = widget.task?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    final parts = (widget.task?.dueTime ?? '09:00').split(':');
    dueTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    priority = widget.task?.priority ?? 'Medium';
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final payload = {
      'title': title.text.trim(),
      'description': description.text.trim(),
      'priority': priority,
      'dueDate': dueDate.toUtc().toIso8601String(),
      'dueTime': '${dueTime.hour.toString().padLeft(2, '0')}:${dueTime.minute.toString().padLeft(2, '0')}',
    };
    try {
      if (widget.task == null) {
        await ref.read(taskProvider.notifier).create(payload);
      } else {
        await ref.read(taskProvider.notifier).updateTaskById(widget.task!.id, payload);
      }
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.task == null ? 'Task created' : 'Task updated')));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ref.read(apiClientProvider).getErrorMessage(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.task == null ? 'Add task' : 'Edit task',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: description,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: const ['Low', 'Medium', 'High'].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                onChanged: (value) => setState(() => priority = value ?? 'Medium'),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final value = await showDatePicker(context: context, initialDate: dueDate, firstDate: DateTime(2020), lastDate: DateTime(2100));
                      if (value != null) setState(() => dueDate = value);
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(DateFormat.yMMMd().format(dueDate)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final value = await showTimePicker(context: context, initialTime: dueTime);
                      if (value != null) setState(() => dueTime = value);
                    },
                    icon: const Icon(Icons.schedule),
                    label: Text(dueTime.format(context)),
                  ),
                ),
              ]),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: save,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: Text(widget.task == null ? 'Create task' : 'Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
