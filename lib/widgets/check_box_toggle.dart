import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:todo_app_frontend/colors.dart';
import '../providers/task_provider.dart';

class CheckBoxToggle extends ConsumerStatefulWidget {
  final bool initialValue;
  final Function(bool) onChanged;
  final double size;
  final bool disabled;
  final Function(bool) onTaskUpdated;
  final int taskId;

  const CheckBoxToggle({
    Key? key,
    required this.initialValue,
    required this.onChanged,
    this.size = 32,
    this.disabled = false,
    required this.taskId,
    required this.onTaskUpdated,
  }) : super(key: key);

  @override
  _CheckBoxToggleState createState() => _CheckBoxToggleState();
}

class _CheckBoxToggleState extends ConsumerState<CheckBoxToggle> {
  late bool isChecked;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    isChecked = widget.initialValue;

  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: Text("Confirm"),
          content: Text("Are you sure you want to change the status of this task?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("No"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _toggleCheck(context, ref);
              },
              child: Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  void _toggleCheck(BuildContext context, WidgetRef ref) async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    Fluttertoast.showToast(
      msg: "Wait, change status of task...",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      backgroundColor: AppColors.primary,
      textColor: Colors.white,
      fontSize: 16.0,
    );

    print("id subtask ini adalah ${widget.taskId}");

    bool success = await ref.read(taskProvider.notifier).toggleTaskChecklist(widget.taskId);

    if (success) {
      setState(() {
        isChecked = !isChecked;
      });
      widget.onTaskUpdated(true);
    }



    setState(() {
      isLoading = false;
    });
    Navigator.of(context).pop();
    widget.onChanged(isChecked);
  }


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: ()=> {
        if (widget.disabled){
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("This task is overdue, no changes can be made!")),
              )
        }else {
          _showConfirmationDialog()
        }
         },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.initialValue ? Colors.teal : Colors.white,
          border: Border.all(color: AppColors.border, width: 2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: widget.initialValue
            ? Icon(Icons.check, color: Colors.white, size: widget.size * 0.6)
            : null,
      ),
    );
  }
}