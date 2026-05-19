import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_appointmentfunctions.dart';
import 'package:mediconnect/database/models/appointment_model.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/appointment/patient_details.dart';

class SelectDateTimeScreen extends StatefulWidget {
  final DoctorModel doctor;

  const SelectDateTimeScreen({super.key, required this.doctor});

  @override
  State<SelectDateTimeScreen> createState() => _SelectDateTimeScreenState();
}

class _SelectDateTimeScreenState extends State<SelectDateTimeScreen> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;
  String? selectedTime;

  // Generate time slots between doctor's fromTime and toTime
  List<String> generateTimeSlots(String from, String to) {
    List<String> slots = [];

    try {
      final fromParts = _parseTime(from);
      final toParts = _parseTime(to);

      if (fromParts == null || toParts == null) return slots;

      TimeOfDay current = fromParts;
      final TimeOfDay end = toParts;

      while (_timeToMinutes(current) < _timeToMinutes(end)) {
        slots.add(_formatTime(current));
        // Add 30 minute intervals
        int totalMinutes = _timeToMinutes(current) + 30;
        current = TimeOfDay(
          hour: totalMinutes ~/ 60,
          minute: totalMinutes % 60,
        );
      }
    } catch (e) {
      // fallback empty
    }

    return slots;
  }

  TimeOfDay? _parseTime(String timeStr) {
    try {
      // Handles format like "10:00 AM" or "2:30 PM"
      final parts = timeStr.trim().split(' ');
      final timeParts = parts[0].split(':');
      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1]);
      final period = parts[1].toUpperCase();

      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      return null;
    }
  }

  int _timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';

  
}

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final timeSlots = generateTimeSlots(
      doctor.fromTime ?? '',
      doctor.toTime ?? '',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Select Date & Time', style: TextStyle(fontSize: 16.sp, color: Colors.white)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calendar
            TableCalendar(
              calendarBuilders: CalendarBuilders(
  defaultBuilder: (context, day, focusedDay) {
    if (_isDoctorOnLeaveOnDate(day)) {
      return Container(
        margin: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 13.sp,
              color: const Color.fromARGB(255, 224, 5, 5),
            ),
          ),
        ),
      );
    }
    return null;
  },
),
              firstDay: DateTime.now(),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: focusedDay,
              selectedDayPredicate: (day) =>
                  selectedDay != null && isSameDay(selectedDay, day),
              onDaySelected: (selected, focused) {
                setState(() {
                  selectedDay = selected;
                  focusedDay = focused;
                });
              },
              startingDayOfWeek: StartingDayOfWeek.monday,
              headerStyle: HeaderStyle(
                titleCentered: true,
                formatButtonVisible: false,
                titleTextStyle: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                selectedDecoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              ),
              
            ),
            // Add this after the calendar widget
if (widget.doctor.leaveStart != null && widget.doctor.leaveEnd != null)
  Container(
    margin: EdgeInsets.only(bottom: 12.h),
    padding: EdgeInsets.all(10.w),
    decoration: BoxDecoration(
      color: Colors.orange.shade50,
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: Colors.orange.shade200),
    ),
    child: Row(
      children: [
        Icon(Icons.beach_access, color: const Color.fromARGB(255, 255, 48, 33), size: 18.sp),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            'Doctor on leave: ${widget.doctor.leaveStart} — ${widget.doctor.leaveEnd}',
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color.fromARGB(255, 239, 0, 0),
            ),
          ),
        ),
      ],
    ),
  ),

            SizedBox(height: 20.h),

           // Time slots
Text(
  'Available Time Slots',
  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
),
SizedBox(height: 12.h),

timeSlots.isEmpty
    ? Text(
        'No time slots available for this doctor.',
        style: TextStyle(fontSize: 13.sp, color: Colors.grey),
      )
    : ValueListenableBuilder<List<AppointmentModel>>(
        valueListenable: appointmentNotifier,
    builder: (context, appointments, _) {
  return Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: timeSlots.map((time) {
              final isSelected = selectedTime == time;

              // Use selected day or today as fallback
final checkDate = selectedDay != null
    ? _formatDate(selectedDay!)
    : _formatDate(DateTime.now());

final isBooked = appointments.any((a) =>
    a.doctorName == widget.doctor.name &&
    a.appointmentTime == time &&
    a.appointmentDate == checkDate &&
    a.status == 'Upcoming');

              return GestureDetector(
                onTap: isBooked
                    ? null // can't tap booked slots
                    : () => setState(() => selectedTime = time),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isBooked
                        ? Colors.red.shade100
                        : isSelected
                            ? Colors.blue
                            : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: isBooked
                          ? Colors.red
                          : isSelected
                              ? Colors.blue
                              : Colors.grey.shade300,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: isBooked
                              ? Colors.red
                              : isSelected
                                  ? Colors.white
                                  : Colors.black,
                          fontWeight: isBooked
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                      if (isBooked)
                        Text(
                          'Booked',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.red,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),

SizedBox(height: 8.h),

// Legend
Row(
  children: [
    Container(
      width: 12.w,
      height: 12.h,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(3.r),
      ),
    ),
    SizedBox(width: 4.w),
    Text('Available', style: TextStyle(fontSize: 11.sp)),
    SizedBox(width: 12.w),
    Container(
      width: 12.w,
      height: 12.h,
      color: Colors.blue,
    ),
    SizedBox(width: 4.w),
    Text('Selected', style: TextStyle(fontSize: 11.sp)),
    SizedBox(width: 12.w),
    Container(
      width: 12.w,
      height: 12.h,
      color: Colors.red.shade100,
    ),
    SizedBox(width: 4.w),
    Text('Booked', style: TextStyle(fontSize: 11.sp)),
  ],
),
            const Spacer(),

            // Book Now button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
  if (selectedDay == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select a date')),
    );
    return;
  }
  if (selectedTime == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select a time slot')),
    );
    return;
  }

  // Check if doctor is on leave on selected date
  if (_isDoctorOnLeaveOnDate(selectedDay!)) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.beach_access, color: const Color.fromARGB(255, 255, 0, 0), size: 24.sp),
            SizedBox(width: 8.w),
            const Text('Doctor On Leave'),
          ],
        ),
        content: Text(
          '${widget.doctor.name} is on leave from ${widget.doctor.leaveStart} to ${widget.doctor.leaveEnd}. Please select a different date.',
          style: TextStyle(fontSize: 13.sp),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange),
            child: const Text('OK',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return;
  }

  Navigator.of(context).push(MaterialPageRoute(
    builder: (ctx) => ScreenPatientDetails(
      doctor: doctor,
      appointmentDate: _formatDate(selectedDay!),
      appointmentTime: selectedTime!,
    ),
  ));
},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'Book Now',
                  style: TextStyle(fontSize: 14.sp, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isDoctorOnLeaveOnDate(DateTime date) {
  final doctor = widget.doctor;
  if (doctor.leaveStart == null || doctor.leaveEnd == null) return false;

  try {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    DateTime _parseDate(String dateStr) {
      final parts = dateStr.split(' ');
      final day = int.parse(parts[0]);
      final month = months.indexOf(parts[1]) + 1;
      final year = int.parse(parts[2]);
      return DateTime(year, month, day);
    }

    final start = _parseDate(doctor.leaveStart!);
    final end = _parseDate(doctor.leaveEnd!);

    return date.isAfter(start.subtract(const Duration(days: 1))) &&
        date.isBefore(end.add(const Duration(days: 1)));
  } catch (e) {
    return false;
  }
}
}