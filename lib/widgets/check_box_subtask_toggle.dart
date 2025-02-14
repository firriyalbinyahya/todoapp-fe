import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app_frontend/colors.dart';
import '../providers/task_provider.dart';

class CheckBoxSubtaskToggle extends ConsumerStatefulWidget {
  final bool initialValue;
  final Function(bool) onChanged;
  final double size;
  final bool disabled;
  final Function(bool) onTaskUpdated;
  final int taskId;

  const CheckBoxSubtaskToggle({
    Key? key,
    required this.initialValue,
    required this.onChanged,
    this.size = 32,
    this.disabled = false,
    required this.taskId,
    required this.onTaskUpdated,
  }) : super(key: key);

  @override
  _CheckBoxSubtaskToggleState createState() => _CheckBoxSubtaskToggleState();
}

class _CheckBoxSubtaskToggleState extends ConsumerState<CheckBoxSubtaskToggle> {
  late bool isChecked;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    isChecked = widget.initialValue;

  }

  void _toggleCheck(BuildContext context, WidgetRef ref) async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async => true,
          child: Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 10),
                  Text("Loading...", style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
        );
      },
    );

    print("id subtask ini adalah ${widget.taskId}");

    bool success = await ref.read(taskProvider.notifier).toggleSubtaskChecklist(widget.taskId);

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
        }else{
          _toggleCheck(context, ref)
        }
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.initialValue? Colors.teal : Colors.white,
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