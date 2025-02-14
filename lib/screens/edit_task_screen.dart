import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:todo_app_frontend/widgets/custom_app_bar.dart';
import 'package:todo_app_frontend/widgets/custom_text_field.dart';

import '../colors.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/date_field.dart';
import '../widgets/subtask_field.dart';

class EditTaskScreen extends ConsumerStatefulWidget {
  final Task task;
  const EditTaskScreen({Key? key, required this.task}) : super(key: key);
  @override
  _EditTaskScreenState createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends ConsumerState<EditTaskScreen> {
  late TextEditingController titleController = TextEditingController();
  late TextEditingController descriptionController = TextEditingController();
  bool isFormValid = false;
  late String? selectedDeadline;
  late List<Map<String, dynamic>> subtasks;
  late List<Map<String, dynamic>> originalSubtasks;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.task.title);
    descriptionController = TextEditingController(text: widget.task.description);
    selectedDeadline = widget.task.deadline;
    originalSubtasks = widget.task.subTasks.map((subtask) => {
      "title": subtask.title.toString(),
      "completed": subtask.completed
    }).toList();

    subtasks = List.from(originalSubtasks);
    titleController.addListener(validateForm);
    descriptionController.addListener(validateForm);
  }

  void validateForm() {
    setState(() {
      isFormValid = titleController.text.isNotEmpty && descriptionController.text.isNotEmpty
          && selectedDeadline != null || subtasks.length != originalSubtasks.length ;
    });
  }


  // Fungsi untuk mengirim data ke API
  Future<void> _submitTask() async {
    if (titleController.text.isEmpty || selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Harap isi semua field")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      DateTime localDate = DateTime.parse(selectedDeadline!).toLocal();
      String formattedDeadline = DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(localDate.toUtc());

      await ref.read(taskProvider.notifier).updateTask(
        taskId: widget.task.id,
        title: titleController.text,
        description: descriptionController.text,
        deadline: formattedDeadline,
        subtasks: subtasks,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Task updated!")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed updated task: $e")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: 'Edit Task',),
        body: Column(
            children : [
              Expanded(
                  child:
                  SingleChildScrollView(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextField(controller: titleController, label: 'Write title task'),
                        SizedBox(height: 20),
                        CustomTextField(controller: descriptionController, label: 'Write description task'),
                        SizedBox(height: 20),
                        DateField(
                          initialDate: selectedDeadline != null ? DateTime.parse(selectedDeadline!).toLocal() : null,
                          onDateSelected: (formattedDate) {
                            setState(() {
                              DateTime localDate = DateTime.parse(formattedDate).toLocal();
                              selectedDeadline = localDate.toIso8601String();
                            });
                            validateForm();
                          },
                        ),
                        SizedBox(height: 20),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                          child: Text("List Subtask", style: Theme.of(context).textTheme.bodyMedium,),
                        ),
                        SizedBox(height: 20),
                        SubtaskField(
                          listSubtask: subtasks,
                          onSubtasksChanged: (newSubtasks) {
                            setState(() {
                              subtasks = newSubtasks;
                              validateForm();
                            });
                          },
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  )),
              Padding(
                padding: EdgeInsets.all(16),
                child: isLoading
                    ? Center(child: CircularProgressIndicator())
                    : CustomButton(
                  text: "Edit Task",
                  onPressed: isFormValid ? _submitTask : null,
                  color: isFormValid ? AppColors.primary : Colors.grey,
                  textColor: isFormValid ? AppColors.background : AppColors.background,
                ),
              )
            ])
    );
  }
}