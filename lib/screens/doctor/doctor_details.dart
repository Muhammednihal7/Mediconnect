import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_appointmentfunctions.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/doctor/edit_doctor.dart';
import 'package:mediconnect/screens/home/home.dart';


class ScreenDoctorDetails extends StatelessWidget {
  final DoctorModel doctor;

  const ScreenDoctorDetails({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Doctor's Details",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditDoctorScreen(doctor: doctor),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ── Profile image ──────────────────────────────────────────────────
            Container(
  width: 120.w,
  height: 120.h,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    image: DecorationImage(
      image: doctor.imageBytes != null
          ? MemoryImage(doctor.imageBytes!)
          : doctor.imagePath != null &&
                  doctor.imagePath!.isNotEmpty
              ? FileImage(File(doctor.imagePath!))
              : const AssetImage(
                  'assets/images/placeholder.png',
                ) as ImageProvider,
      fit: BoxFit.cover,
    ),
  ),
),
SizedBox(height: 10.h),

            // ── Name badge ─────────────────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                doctor.name?.toString() ?? 'Unknown Name',
                style: TextStyle(color: Colors.white, fontSize: 18.sp),
              ),
            ),
            SizedBox(height: 20.h),

            // ── Basic info rows ────────────────────────────────────────────────
            detailRow('Department', doctor.department ?? 'Not Available'),
            detailRow('Age', doctor.age?.toString() ?? 'Not Available'),
            detailRow(
                'Qualification', doctor.qualification ?? 'Not Available'),
            detailRow('Mobile', doctor.phone.toString()),

            // ── Working shifts or legacy hours ─────────────────────────────────
            if (doctor.shifts != null && doctor.shifts!.isNotEmpty)
              _buildShiftsSection(doctor)
            else ...[
              detailRow('From', doctor.fromTime ?? 'Not Available'),
              detailRow('To', doctor.toTime ?? 'Not Available'),
            ],

            SizedBox(height: 30.h),

            // ── Leave management ───────────────────────────────────────────────
            if (isDoctorOnLeave(doctor)) ...[
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.beach_access,
                        color: Colors.orange, size: 20.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'On Leave: ${doctor.leaveStart} — ${doctor.leaveEnd}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: (
                  ) async {
                    await cancelDoctorLeave(doctor);
                    Navigator.of(context).push(MaterialPageRoute(builder: (context)=>ScreenHome()));
                    ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.green,
    margin: EdgeInsets.all(16.w),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.r),
    ),
    content: Row(
      children: [
        Icon(
          Icons.check_circle_outline,
          color: Colors.white,
          size: 22.sp,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            'Leave cancelled successfully',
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
                  },
                  icon: const Icon(Icons.cancel_outlined,
                      color: Colors.red),
                  label: Text('Cancel Leave',
                      style: TextStyle(
                          color: Colors.red, fontSize: 14.sp)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showLeaveDialog(context, doctor),
                  icon: const Icon(Icons.beach_access,
                      color: Colors.white),
                  label: Text('Set On Leave',
                      style: TextStyle(
                          fontSize: 14.sp, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color.fromARGB(255, 255, 30, 30),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ),
            ],

            SizedBox(height: 20.h),

            // ── Certificate ────────────────────────────────────────────────────
            GestureDetector(
  onTap: () {
    // Check bytes first (web) then path (mobile)
    final hasBytes = doctor.certificateBytes != null;
    final hasPath = doctor.certificatePath != null &&
        doctor.certificatePath!.isNotEmpty;

    if (!hasBytes && !hasPath) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No certificate uploaded.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Certificate'),
        content: hasBytes
            ? Image.memory(
                doctor.certificateBytes!,
                fit: BoxFit.contain,
              )
            : Image.file(
                File(doctor.certificatePath!),
                fit: BoxFit.contain,
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  },
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.file_copy, color: Colors.blue),
      SizedBox(width: 8.w),
      Text(
        'Certificates',
        style: TextStyle(
          color: Colors.blue,
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
)
          ],
        ),
      ),
    );
  }

  // ─── Shifts display ───────────────────────────────────────────────────────────

  Widget _buildShiftsSection(DoctorModel doctor) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Icon(Icons.schedule, color: Colors.blue, size: 18.r),
              SizedBox(width: 6.w),
              Text(
                'Working Shifts',
                style: TextStyle(
                    fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // One card per shift
          ...doctor.shifts!.map((shift) {
            final isMorning =
                shift.shiftName?.toLowerCase() == 'morning';
            final color = isMorning ? Colors.orange : Colors.indigo;
            final icon = isMorning
                ? Icons.wb_sunny_outlined
                : Icons.wb_twilight_outlined;

            return Container(
              margin: EdgeInsets.only(bottom: 10.h),
              padding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: color.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12.r),
                border:
                    Border.all(color: color.withOpacity(0.3), width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(icon, color: color, size: 20.r),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shift.shiftName ?? 'Shift',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${shift.fromTime}  →  ${shift.toTime}',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.check_circle, color: color, size: 18.r),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Detail row ───────────────────────────────────────────────────────────────

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150.w,
              child: Text(
                title,
                style: TextStyle(
                    fontSize: 17.sp, fontWeight: FontWeight.w500),
              ),
            ),
            const Text(':'),
            SizedBox(width: 50.w),
            Expanded(
              child: Text(
                value,
                style: TextStyle(fontSize: 16.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Leave dialog ─────────────────────────────────────────────────────────────

  void _showLeaveDialog(BuildContext context, DoctorModel doctor) {
    DateTime? leaveStart;
    DateTime? leaveEnd;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
  builder: (context, setDialogState) => AlertDialog(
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
            Icons.beach_access,
            color: Colors.orange,
            size: 34.sp,
          ),
        ),

        SizedBox(height: 16.h),

        Text(
          'Set Doctor Leave',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(height: 8.h),

        Text(
          'Select the leave period for this doctor.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.grey[700],
            height: 1.5,
          ),
        ),

        SizedBox(height: 20.h),

        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius:
                BorderRadius.circular(14.r),
          ),
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.calendar_today,
                  color: Colors.red,
                  size: 20.sp,
                ),
                title: Text(
                  leaveStart == null
                      ? 'Select Start Date'
                      : 'Start: ${_formatLeaveDate(leaveStart!)}',
                  style: TextStyle(fontSize: 13.sp),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
                onTap: () async {
                  final picked =
                      await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );

                  if (picked != null) {
                    setDialogState(
                      () => leaveStart = picked,
                    );
                  }
                },
              ),

              Divider(height: 1.h),

              ListTile(
                leading: Icon(
                  Icons.calendar_month,
                  color: Colors.blue,
                  size: 20.sp,
                ),
                title: Text(
                  leaveEnd == null
                      ? 'Select End Date'
                      : 'End: ${_formatLeaveDate(leaveEnd!)}',
                  style: TextStyle(fontSize: 13.sp),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
                onTap: () async {
                  final picked =
                      await showDatePicker(
                    context: context,
                    initialDate:
                        leaveStart ??
                            DateTime.now(),
                    firstDate:
                        leaveStart ??
                            DateTime.now(),
                    lastDate:
                        DateTime(2030),
                  );

                  if (picked != null) {
                    setDialogState(
                      () => leaveEnd = picked,
                    );
                  }
                },
              ),
            ],
          ),
        ),

        SizedBox(height: 20.h),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  padding:
                      EdgeInsets.symmetric(
                    vertical: 12.h,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            12.r),
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),

            SizedBox(width: 10.w),

            Expanded(
              child: ElevatedButton(
                onPressed: () async {
  if (leaveStart == null || leaveEnd == null) {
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
              Icons.calendar_month_outlined,
              color: Colors.white,
              size: 22.sp,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                'Please select both leave dates',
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

  // CHECK APPOINTMENTS ON LEAVE DAYS
  final conflictingAppointments =
      appointmentNotifier.value.where((appointment) {
    return appointment.doctorName == doctor.name &&
        appointment.status == 'Upcoming' &&
        _isDateInRange(
          appointment.appointmentDate,
          leaveStart!,
          leaveEnd!,
        );
  }).toList();

  // SHOW DIALOG
  if (conflictingAppointments.isNotEmpty) {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appointment Conflict'),
        content: Text(
          'This doctor already has '
          '${conflictingAppointments.length} appointment '
          'during this leave period.\n\n'
          'Do you want to cancel these appointments?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Back'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () =>
                Navigator.pop(context, true),
            child: const Text(
              'Cancel Appointment',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (shouldCancel != true) return;

    // CANCEL APPOINTMENTS
    for (final appointment in conflictingAppointments) {
      await updateAppointmentStatus(
        appointment.id!,
        'Cancelled',
      );
    }
  }

  // SET LEAVE
  await setDoctorLeave(
    doctor,
    _formatLeaveDate(leaveStart!),
    _formatLeaveDate(leaveEnd!),
  );

  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => ScreenHome(),
    ),
  );

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.green,
      margin: EdgeInsets.all(16.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      content: Row(
        children: [
          Icon(
            Icons.beach_access,
            color: Colors.white,
            size: 22.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'Doctor leave has been set successfully',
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
},
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.orange,
                  padding:
                      EdgeInsets.symmetric(
                    vertical: 12.h,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            12.r),
                  ),
                ),
                child: const Text(
                  'Set Leave',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
),
    );
  }

  bool _isDateInRange(
  String appointmentDate,
  DateTime start,
  DateTime end,
) {
  try {
    final parts = appointmentDate.split(' ');

    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };

    final parsedDate = DateTime(
      int.parse(parts[2]),
      months[parts[1]]!,
      int.parse(parts[0]),
    );

    return !parsedDate.isBefore(start) &&
        !parsedDate.isAfter(end);
  } catch (e) {
    return false;
  }
}

  // ─── Date formatter ───────────────────────────────────────────────────────────

  String _formatLeaveDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }
}