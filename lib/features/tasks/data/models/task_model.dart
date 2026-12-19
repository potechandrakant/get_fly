class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.dueTime,
    required this.isCompleted,
  });

  final String id;
  final String title;
  final String description;
  final String priority;
  final DateTime dueDate;
  final String dueTime;
  final bool isCompleted;

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: (json['_id'] ?? '').toString(),
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        priority: json['priority']?.toString() ?? 'Medium',
        dueDate: DateTime.tryParse(json['dueDate']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
        dueTime: json['dueTime']?.toString() ?? '09:00',
        isCompleted: json['isCompleted'] == true,
      );

  TaskModel copyWith({bool? isCompleted}) => TaskModel(
        id: id,
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
        dueTime: dueTime,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}
