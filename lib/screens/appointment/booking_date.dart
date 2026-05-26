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

  // ─── Slot generation ──────────────────────────────────────────────────────────

  /// Returns all 30-minute slots across all shifts.
  /// Falls back to legacy fromTime/toTime if shifts is null or empty.
  List<String> _getAllTimeSlots() {
    final doctor = widget.doctor;
    final List<String> allSlots = [];

    if (doctor.shifts != null && doctor.shifts!.isNotEmpty) {
      for (final shift in doctor.shifts!) {
        allSlots.addAll(generateTimeSlots(shift.fromTime, shift.toTime));
      }
    } else {
      // Legacy fallback
      allSlots.addAll(generateTimeSlots(
        doctor.fromTime ?? '',
        doctor.toTime ?? '',
      ));
    }

    return allSlots;
  }

  List<String> generateTimeSlots(String from, String to) {
    final List<String> slots = [];
    try {
      final fromParts = _parseTime(from);
      final toParts = _parseTime(to);
      if (fromParts == null || toParts == null) return slots;

      TimeOfDay current = fromParts;
      final TimeOfDay end = toParts;

      while (_timeToMinutes(current) < _timeToMinutes(end)) {
        slots.add(_formatTime(current));
        final int totalMinutes = _timeToMinutes(current) + 30;
        current = TimeOfDay(
          hour: totalMinutes ~/ 60,
          minute: totalMinutes % 60,
        );
      }
    } catch (_) {}
    return slots;
  }

  // ─── Time utilities ───────────────────────────────────────────────────────────

  TimeOfDay? _parseTime(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      final timeParts = parts[0].split(':');
      int hour = int.parse(timeParts[0]);
      final int minute = int.parse(timeParts[1]);
      final String period = parts[1].toUpperCase();
      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }

  int _timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String _formatTime(TimeOfDay time) {
    final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final String minute = time.minute.toString().padLeft(2, '0');
    final String period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  // ─── Leave check ──────────────────────────────────────────────────────────────

  bool _isDoctorOnLeaveOnDate(DateTime date) {
    final doctor = widget.doctor;
    if (doctor.leaveStart == null || doctor.leaveEnd == null) return false;
    try {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      DateTime parseDate(String dateStr) {
        final parts = dateStr.split(' ');
        final day = int.parse(parts[0]);
        final month = months.indexOf(parts[1]) + 1;
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }

      final start = parseDate(doctor.leaveStart!);
      final end = parseDate(doctor.leaveEnd!);
      return date.isAfter(start.subtract(const Duration(days: 1))) &&
          date.isBefore(end.add(const Duration(days: 1)));
    } catch (_) {
      return false;
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final timeSlots = _getAllTimeSlots();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Date & Time',
          style: TextStyle(fontSize: 16.sp, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Calendar ───────────────────────────────────────────────────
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
                                color:
                                    const Color.fromARGB(255, 224, 5, 5),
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
                      selectedTime = null; // reset time when date changes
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

                // ── Leave banner ───────────────────────────────────────────────
                if (widget.doctor.leaveStart != null &&
                    widget.doctor.leaveEnd != null)
                  Container(
                    margin: EdgeInsets.only(top: 12.h, bottom: 4.h),
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.beach_access,
                          color: const Color.fromARGB(255, 255, 48, 33),
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'Doctor on leave: ${widget.doctor.leaveStart} — ${widget.doctor.leaveEnd}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color:
                                  const Color.fromARGB(255, 239, 0, 0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                SizedBox(height: 20.h),

                // ── Shift labels (show which shifts are available) ──────────────
                if (doctor.shifts != null && doctor.shifts!.isNotEmpty)
                  _buildShiftLabels(doctor),

                SizedBox(height: 12.h),

                // ── Time slots ─────────────────────────────────────────────────
                Text(
                  'Available Time Slots',
                  style: TextStyle(
                      fontSize: 14.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12.h),

                timeSlots.isEmpty
                    ? Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: Colors.grey, size: 18.r),
                            SizedBox(width: 8.w),
                            Text(
                              'No time slots available for this doctor.',
                              style: TextStyle(
                                  fontSize: 13.sp, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ValueListenableBuilder<List<AppointmentModel>>(
                        valueListenable: appointmentNotifier,
                        builder: (context, appointments, _) {
                          return Wrap(
                            spacing: 10.w,
                            runSpacing: 10.h,
                            children: timeSlots.map((time) {
                              final isSelected = selectedTime == time;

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
                                    ? null
                                    : () => setState(
                                        () => selectedTime = time),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12.w, vertical: 8.h),
                                  decoration: BoxDecoration(
                                    color: isBooked
                                        ? Colors.red.shade100
                                        : isSelected
                                            ? Colors.blue
                                            : Colors.grey.shade200,
                                    borderRadius:
                                        BorderRadius.circular(8.r),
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

                // ── Legend ─────────────────────────────────────────────────────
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
                        color: Colors.blue),
                    SizedBox(width: 4.w),
                    Text('Selected', style: TextStyle(fontSize: 11.sp)),
                    SizedBox(width: 12.w),
                    Container(
                        width: 12.w,
                        height: 12.h,
                        color: Colors.red.shade100),
                    SizedBox(width: 4.w),
                    Text('Booked', style: TextStyle(fontSize: 11.sp)),
                  ],
                ),

                SizedBox(height: 20.h),

                // ── Book Now button ────────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (selectedDay == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.orange,
      margin: EdgeInsets.all(16.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      content: Row(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            color: Colors.white,
            size: 22.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Please select a date',
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );
  return;
}

if (selectedTime == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.orange,
      margin: EdgeInsets.all(16.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      content: Row(
        children: [
          Icon(
            Icons.access_time_outlined,
            color: Colors.white,
            size: 22.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Please select a time slot',
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );
  return;
}
                      if (_isDoctorOnLeaveOnDate(selectedDay!)) {
                        showDialog(
  context: context,
  builder: (ctx) => AlertDialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20.r),
    ),
    contentPadding: EdgeInsets.all(20.w),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 30.r,
          backgroundColor:
              Colors.orange.withOpacity(0.12),
          child: Icon(
            Icons.event_busy,
            color: Colors.orange,
            size: 34.sp,
          ),
        ),

        SizedBox(height: 16.h),

        Text(
          'Doctor On Leave',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(height: 10.h),

        Text(
          '${widget.doctor.name} is unavailable on the selected date because the doctor is currently on leave.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.grey[700],
            height: 1.5,
          ),
        ),

        SizedBox(height: 16.h),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius:
                BorderRadius.circular(12.r),
            border: Border.all(
              color: Colors.orange.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month,
                color: Colors.orange,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  '${widget.doctor.leaveStart} — ${widget.doctor.leaveEnd}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade800,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 20.h),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: EdgeInsets.symmetric(
                vertical: 12.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(12.r),
              ),
            ),
            child: const Text(
              'OK',
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    ),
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
                      style: TextStyle(
                          fontSize: 14.sp, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Shift label chips ────────────────────────────────────────────────────────

  /// Shows small chips indicating which shifts this doctor works.
  /// e.g. "🌤 Morning  9:00 AM — 12:00 PM"
  Widget _buildShiftLabels(DoctorModel doctor) {
    return Wrap(
      spacing: 10.w,
      runSpacing: 8.h,
      children: doctor.shifts!.map((shift) {
        final isMorning =
            shift.shiftName?.toLowerCase() == 'morning';
        final color = isMorning ? Colors.orange : Colors.indigo;
        final icon = isMorning
            ? Icons.wb_sunny_outlined
            : Icons.wb_twilight_outlined;

        return Container(
          padding:
              EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 14.r),
              SizedBox(width: 6.w),
              Text(
                '${shift.shiftName ?? 'Shift'}  ${shift.fromTime} — ${shift.toTime}',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}