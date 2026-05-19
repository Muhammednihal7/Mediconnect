import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/doctor/edit_doctor.dart';

class ScreenDoctorDetails extends StatelessWidget {
  final DoctorModel doctor;

  const ScreenDoctorDetails({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Doctor’s Details",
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
            Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: doctor.imagePath != null && doctor.imagePath!.isNotEmpty
                      ? FileImage(File(doctor.imagePath!))
                      : const AssetImage('assets/images/placeholder.png') as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            detailRow('Department', doctor.department ?? 'Not Available'),
            detailRow('Age', doctor.age?.toString() ?? 'Not Available'),
            detailRow('Qualification', doctor.qualification ?? 'Not Available'),
            detailRow('From', doctor.fromTime ?? 'Not Available'),
            detailRow('To', doctor.toTime ?? 'Not Available'),
            detailRow('Mobile', doctor.phone.toString()),
            SizedBox(height: 50.h),
          

// Leave management buttons
if (isDoctorOnLeave(doctor)) ...[
  // Show leave period
  Container(
    padding: EdgeInsets.all(12.w),
    decoration: BoxDecoration(
      color: Colors.orange.shade50,
      borderRadius: BorderRadius.circular(10.r),
      border: Border.all(color: Colors.orange.shade200),
    ),
    child: Row(
      children: [
        Icon(Icons.beach_access, color: Colors.orange, size: 20.sp),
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
      onPressed: () async {
        await cancelDoctorLeave(doctor);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Leave cancelled'),
            backgroundColor: Colors.green,
          ),
        );
      },
      icon: const Icon(Icons.cancel_outlined, color: Colors.red),
      label: Text('Cancel Leave',
          style: TextStyle(color: Colors.red, fontSize: 14.sp)),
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
      icon: const Icon(Icons.beach_access, color: Colors.white),
      label: Text('Set On Leave',
          style: TextStyle(fontSize: 14.sp, color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 255, 30, 30),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    ),
  ),
],
  SizedBox(height: 20.h),
            GestureDetector(
              onTap: () {
                if (doctor.certificatePath != null && doctor.certificatePath!.isNotEmpty) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Certificate"),
                      content: Image.file(File(doctor.certificatePath!)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text("Close"),
                        ),
                      ],
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No certificate uploaded.')),
                  );
                }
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
            ),
          ],
        ),
      ),
    );
  }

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
                style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w500),
              ),
            ),
            const Text(":"),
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

  


  void _showLeaveDialog(BuildContext context, DoctorModel doctor) {
  DateTime? leaveStart;
  DateTime? leaveEnd;

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text('Set Leave Period',
            style: TextStyle(fontSize: 16.sp)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Start date
            ListTile(
              leading: Icon(Icons.calendar_today,
                  color: const Color.fromARGB(255, 255, 9, 9), size: 20.sp),
              title: Text(
                leaveStart == null
                    ? 'Select Start Date'
                    : 'Start: ${_formatLeaveDate(leaveStart!)}',
                style: TextStyle(fontSize: 13.sp),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030),
                );
                if (picked != null) {
                  setDialogState(() => leaveStart = picked);
                }
              },
            ),
            // End date
            ListTile(
              leading: Icon(Icons.calendar_today,
                  color: const Color.fromARGB(255, 0, 94, 255), size: 20.sp),
              title: Text(
                leaveEnd == null
                    ? 'Select End Date'
                    : 'End: ${_formatLeaveDate(leaveEnd!)}',
                style: TextStyle(fontSize: 13.sp),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: leaveStart ?? DateTime.now(),
                  firstDate: leaveStart ?? DateTime.now(),
                  lastDate: DateTime(2030),
                );
                if (picked != null) {
                  setDialogState(() => leaveEnd = picked);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (leaveStart == null || leaveEnd == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please select both dates')),
                );
                return;
              }
              await setDoctorLeave(
                doctor,
                _formatLeaveDate(leaveStart!),
                _formatLeaveDate(leaveEnd!),
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Leave set successfully'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange),
            child: const Text('Set Leave',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}

String _formatLeaveDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}
} 
