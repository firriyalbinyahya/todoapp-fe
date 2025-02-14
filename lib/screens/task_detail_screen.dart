import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app_frontend/widgets/check_box_subtask_toggle.dart';
import 'package:todo_app_frontend/widgets/custom_app_bar.dart';
import '../colors.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/check_box_toggle.dart';

class TaskDetailScreen extends ConsumerWidget {
  final int taskId;

  const TaskDetailScreen({Key? key, required this.taskId}) : super(key: key);



  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskDetailProvider(taskId));

    void _showConfirmationDialog() {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: AppColors.background,
            title: Text("Confirm"),
            content: Text("Are you sure you want to delete this task?"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text("No"),
              ),
              ElevatedButton(
                onPressed: () async {
                  //Navigator.of(context).pop();
                  bool success = await ref.read(taskProvider.notifier).deleteTask(taskId);


                  if (success) {
                    Navigator.pop(context, true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Successfully deleted task")),
                    );

                    Navigator.pop(context, true);

                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Gagal menghapus task")),
                    );
                  }
                },
                child: Text("Yes"),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context, true),
        ),
        title: Text(
           '',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: ()  {
              _showConfirmationDialog();
            },
          ),
        ],
      ),
      body: taskState.when(
        data: (task) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Task
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(
                    label: Text(

                      task.overdue ? "Overdue" : task.completed ? "Completed" : "On Going",
                      style: TextStyle(color:task.overdue ? AppColors.error :
                      task.completed ?  AppColors.success : Colors.amber,
                      fontFamily: 'Poppins', fontSize: 11),
                    ),
                    backgroundColor: AppColors.background,
                    side: BorderSide(color:AppColors.border, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.flag, color: Colors.teal, size: 12),
                      SizedBox(width: 5),
                      Text(
                        _formatDate(task.deadline),
                        style: TextStyle(fontSize: 12, color: AppColors.placeholderText,
                        fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Kategori Task
                  Text(
                    task.title,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                        fontFamily: 'Poppins'
                    ),
                  ),
                  if(!task.overdue)GestureDetector(
                    onTap:() async{
                      await Navigator.pushNamed(
                        context,
                        '/edit_task',
                        arguments: task,
                      );

                      Navigator.popAndPushNamed(context, '/home');

                    },
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white, // Warna putih
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3), // Efek bayangan
                            blurRadius: 4,
                            spreadRadius: 1,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.edit,
                        color: AppColors.placeholderText, size: 18,)
                    ),
                  ),
                ],
              ),

              SizedBox(height: 5),

              // Judul Task
              Text(
                task.description,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Poppins'

                ),
              ),

              SizedBox(height: 5),

              if(task.subTasks.length > 0) Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: task.progress/100,
                      backgroundColor: Colors.grey[300],
                      color: AppColors.primary,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    "${(task.progress).toStringAsFixed(0)}%", // Tampilkan persentase
                    style: TextStyle(fontWeight: FontWeight.w400, fontFamily: 'Poppins'),
                  ),
                ],
              ),

              SizedBox(height: 15),

              // Subtasks
              Expanded(
                child: ListView.builder(
                  key: ValueKey(task.subTasks),
                  itemCount: task.subTasks.length,
                  itemBuilder: (context, index) {
                    final sortedSubtasks = List.from(task.subTasks)..sort((a, b) => a.id.compareTo(b.id));
                    final subTask = sortedSubtasks[index];
                    return Padding(
                      key: ValueKey(subTask.id),
                      padding: EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          CheckBoxSubtaskToggle(
                            size: 22,
                            initialValue: subTask.completed,
                            disabled: task.overdue,
                            taskId: subTask.id,
                            onTaskUpdated: (bool success) {
                              if (success) {
                                ref.refresh(taskDetailProvider(taskId));
                              }
                            },
                            onChanged: (bool newValue) {},
                          ),
                          SizedBox(width: 10),
                          Text(subTask.title, style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text("Gagal memuat task")),
      ),
    );
  }

  // Fungsi untuk memformat tanggal menjadi "dd MMM yyyy"
  String _formatDate(String dateFromBackend) {
    DateTime dateTime = DateTime.parse(dateFromBackend).toLocal();
    return "${dateTime.day} ${_getMonthName(dateTime.month)} ${dateTime.year}";
  }

  // Konversi angka bulan menjadi nama bulan
  String _getMonthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
      "Jul", "Agu", "Sep", "Okt", "Nov", "Des"
    ];
    return months[month - 1];
  }
}