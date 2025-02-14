import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:todo_app_frontend/colors.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import 'check_box_toggle.dart';

class TaskCard extends ConsumerStatefulWidget {
  final Task task;

  const TaskCard({Key? key, required this.task}) : super(key: key);

  @override
  _TaskCardState createState() => _TaskCardState();
}

class _TaskCardState extends ConsumerState<TaskCard> {
  late bool isCompleted;

  @override
  void initState() {
    super.initState();
    isCompleted = widget.task.completed;
  }

  String formatDate(String dateFromBackend) {
    DateTime dateTime = DateTime.parse(dateFromBackend);
    return DateFormat("yyyy-MM-dd").format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.background,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.task.overdue)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: CheckBoxToggle(
                  initialValue: widget.task.completed,
                  taskId: widget.task.id,
                  size: 20,
                  onChanged: (value) {
                    setState(() {
                      isCompleted = value;
                    });
                  },
                  onTaskUpdated: (bool success) {
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("${widget.task.title} task successfully updated!")),
                      );
                    }
                  },
                ),
              ),
            if (!widget.task.overdue) SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${widget.task.title}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500)),
                  SizedBox(height: 4),
                  Text("${widget.task.description}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall),
                  SizedBox(height: 4),
                  if (widget.task.subTasks.isNotEmpty)
                    Text("${widget.task.subTasks.length} Subtask", style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 8),
                  if (widget.task.subTasks.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: widget.task.progress / 100,
                            backgroundColor: Colors.grey[300],
                            color: AppColors.primary,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          "${(widget.task.progress).toStringAsFixed(0)}%",
                          style: TextStyle(fontWeight: FontWeight.w400, fontFamily: 'Poppins'),
                        ),
                      ],
                    ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.flag, color: AppColors.primary, size: 16),
                      SizedBox(width: 4),
                      Text(formatDate(widget.task.deadline),
                          style: TextStyle(color: Colors.grey, fontFamily: 'Poppins')),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}