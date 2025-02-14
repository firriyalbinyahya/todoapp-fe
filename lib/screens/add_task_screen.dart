import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:todo_app_frontend/widgets/custom_app_bar.dart';
import 'package:todo_app_frontend/widgets/custom_text_field.dart';

import '../colors.dart';
import '../providers/task_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/date_field.dart';
import '../widgets/subtask_field.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  @override
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  bool isFormValid = false;
  String? selectedDeadline;
  List<Map<String, dynamic>> subtasks = [];

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController.addListener(validateForm);
    descriptionController.addListener(validateForm);
  }

  void validateForm() {
    setState(() {
      isFormValid = titleController.text.isNotEmpty && descriptionController.text.isNotEmpty
      && selectedDeadline != null;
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

      await ref.read(taskProvider.notifier).addTask(
        title: titleController.text,
        description: descriptionController.text,
        deadline: formattedDeadline,
        subtasks: subtasks,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("New task added!")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menambahkan task: $e")),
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
      appBar: CustomAppBar(title: 'Add Task',),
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
              initialDate: selectedDeadline != null ? DateTime.parse(selectedDeadline!) : null,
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
              listSubtask: [],
              onSubtasksChanged: (newSubtasks) {
                setState(() {
                  subtasks = newSubtasks;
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
                text: "Create Task",
                onPressed: isFormValid ? _submitTask : null,
                color: isFormValid ? AppColors.primary : Colors.grey,
                textColor: isFormValid ? AppColors.background : AppColors.background,
              ),
          )
    ])
    );
  }
}