import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todo_app_frontend/colors.dart';

class DateField extends StatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<String> onDateSelected; //  Kirim format String yang siap ke backend

  const DateField({Key? key, this.initialDate, required this.onDateSelected}) : super(key: key);

  @override
  _DateFieldState createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate;
  }

  // Fungsi untuk memilih tanggal
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });

      // Format tanggal ke ISO 8601 sebelum dikirim ke backend
      String formattedDate = DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").format(picked.toUtc());
      widget.onDateSelected(formattedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.placeholderBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text(
              selectedDate != null
                  ? DateFormat('yyyy-MM-dd').format(selectedDate!)
                  : "Deadline task",
              style: selectedDate != null ? TextStyle(fontSize: 14, color: Colors.black, fontFamily: 'Poppins') :
              TextStyle(fontSize: 14, color: AppColors.placeholderText, fontFamily: 'Poppins'),
            ),
          ],
        ),
      ),
    );
  }
}