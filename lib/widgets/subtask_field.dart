import 'dart:core';

import 'package:flutter/material.dart';
import 'package:todo_app_frontend/widgets/custom_text_field.dart';

import '../colors.dart';

class SubtaskField extends StatefulWidget {
  final Function(List<Map<String, dynamic>>) onSubtasksChanged; // Callback untuk mengirim daftar subtask ke parent
  final List<Map<String, dynamic>> listSubtask;

  const SubtaskField({Key? key,
    required this.onSubtasksChanged,
    required this.listSubtask
  }) : super(key: key);

  @override
  _SubtaskFieldState createState() => _SubtaskFieldState();
}

class _SubtaskFieldState extends State<SubtaskField> {
  late List<Map<String, dynamic>> subtasks;
  final TextEditingController subtaskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    subtasks = widget.listSubtask;
  }

  // Fungsi untuk menambahkan subtask
  void _addSubtask() {
    if (subtaskController.text.isNotEmpty) {
      setState(() {
        subtasks.insert(0, {"title": subtaskController.text, "completed": false});
        subtaskController.clear();
      });
      widget.onSubtasksChanged(subtasks);
    }
  }

  // Fungsi untuk menghapus subtask
  void _removeSubtask(int index) {
    setState(() {
      subtasks.removeAt(index);
    });
    widget.onSubtasksChanged(subtasks);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Menampilkan daftar subtask
        Column(
          children: List.generate(subtasks.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(text: subtasks[index]["title"]),
                      readOnly: true,
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.placeholderBackground, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.placeholderBackground, width: 1),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _removeSubtask(index),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.remove, color: Colors.white, size: 22),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),

        // Input Field + Tombol Tambah
        Row(
          children: [
            Expanded(
              child: CustomTextField(controller: subtaskController, label: 'Write new subtask')
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: _addSubtask,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary, // ✅ Warna tombol
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.add, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ],
    );
  }
}