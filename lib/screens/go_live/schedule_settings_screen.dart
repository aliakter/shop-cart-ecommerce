import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ScheduleSettingsScreen extends StatefulWidget {
  final Function(DateTime) onTimeSelected;

  ScheduleSettingsScreen({required this.onTimeSelected});

  @override
  _ScheduleSettingsScreenState createState() => _ScheduleSettingsScreenState();
}

class _ScheduleSettingsScreenState extends State<ScheduleSettingsScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduledDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Schedule Settings'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HD Broadcast', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Record Broadcast', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Restream Broadcast', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Text('Add Products*', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Text('Schedule Stream', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Text(
              DateFormat('d MMM y, h:mm a').format(scheduledDateTime),
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            // Calendar Widget - Simplified version
            Table(
              border: TableBorder.all(),
              children: [
                TableRow(
                  children: ['', 'Fri Aug 1', '4', '5.0'].map((text) => 
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(text),
                    )
                  ).toList(),
                ),
                // Add more rows as needed for the calendar
              ],
            ),
            Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  widget.onTimeSelected(scheduledDateTime);
                  Navigator.pop(context);
                },
                child: Text('Confirm'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}