import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(task.title,
          style: TextStyle(
              decoration:
              task.isDone ? TextDecoration.lineThrough : null)),
      trailing: Wrap(
        spacing: 12,
        children: [
          Checkbox(value: task.isDone, onChanged: (_) => onChanged()),
          IconButton(icon: const Icon(Icons.delete), onPressed: onDelete)
        ],
      ),
    );
  }
}
