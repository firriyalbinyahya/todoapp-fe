class SubTask {
  final int id;
  final String title;
  final bool completed;

  SubTask({
    required this.id,
    required this.title,
    required this.completed,
  });

  factory SubTask.fromJson(Map<String, dynamic> json) {
    return SubTask(
      id: json['ID'],
      title: json['title'],
      completed: json['completed'],
    );
  }
}

class Task {
  final int id;
  final String title;
  final String description;
  final String deadline;
  final bool completed;
  final bool overdue;
  final double progress;
  final List<SubTask> subTasks;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.completed,
    required this.overdue,
    required this.progress,
    required this.subTasks,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['ID'],
      title: json['title'],
      description: json['description'],
      deadline: json['deadline'],
      completed: json['completed'],
      overdue: json['overdue'],
      progress: json['progress'].toDouble(),
      subTasks: (json['sub_tasks'] as List)
          .map((subtask) => SubTask.fromJson(subtask))
          .toList(),
    );
  }
}