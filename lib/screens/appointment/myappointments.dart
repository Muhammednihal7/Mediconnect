import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_appointmentfunctions.dart';
import 'package:mediconnect/database/models/appointment_model.dart';

class ScreenMyAppointments extends StatefulWidget {
  const ScreenMyAppointments({super.key});

  @override
  State<ScreenMyAppointments> createState() => _ScreenMyAppointmentsState();
}

class _ScreenMyAppointmentsState extends State<ScreenMyAppointments> {
  String selectedStatus = 'Upcoming';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    getAllAppointments();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(
    AppointmentModel appointment,
    String status,
  ) async {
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
              radius: 28.r,
              backgroundColor: status == 'Completed'
                  ? Colors.green.withOpacity(0.12)
                  : Colors.orange.withOpacity(0.12),
              child: Icon(
                status == 'Completed'
                    ? Icons.check_circle
                    : Icons.warning_amber_rounded,
                color: status == 'Completed' ? Colors.green : Colors.orange,
                size: 32.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              status == 'Completed'
                  ? 'Complete Appointment'
                  : 'Cancel Appointment',
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10.h),
            Text(
              'Are you sure you want to mark this appointment as "$status"?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
            ),
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  _dialogInfo('Patient', appointment.patientName),
                  _dialogInfo('Doctor', appointment.doctorName),
                  _dialogInfo(
                    'Date',
                    '${appointment.appointmentDate} | ${appointment.appointmentTime}',
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: const Text('No'),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await updateAppointmentStatus(appointment.id!, status);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: status == 'Completed'
                              ? Colors.green
                              : Colors.orange,
                          margin: EdgeInsets.all(16.w),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          content: Row(
                            children: [
                              Icon(
                                status == 'Completed'
                                    ? Icons.check_circle_outline
                                    : Icons.cancel_outlined,
                                color: Colors.white,
                                size: 22.sp,
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  'Appointment marked as $status',
                                  style: TextStyle(
                                      fontSize: 13.sp, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: status == 'Completed'
                          ? Colors.green
                          : Colors.orange,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'Yes',
                      style:
                          TextStyle(color: Colors.white, fontSize: 13.sp),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAppointment(AppointmentModel appointment) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.r),
        ),
        contentPadding: EdgeInsets.all(20.w),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.delete_outline, color: Colors.red, size: 34.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              'Delete Appointment?',
              style:
                  TextStyle(fontSize: 17.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10.h),
            Text(
              'Are you sure you want to delete this appointment?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
            ),
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Patient: ${appointment.patientName}',
                      style: TextStyle(fontSize: 13.sp)),
                  SizedBox(height: 4.h),
                  Text('Doctor: ${appointment.doctorName}',
                      style: TextStyle(fontSize: 13.sp)),
                  SizedBox(height: 4.h),
                  Text('Date: ${appointment.appointmentDate}',
                      style: TextStyle(fontSize: 13.sp)),
                  SizedBox(height: 4.h),
                  Text('Time: ${appointment.appointmentTime}',
                      style: TextStyle(fontSize: 13.sp)),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child:
                        Text('Cancel', style: TextStyle(fontSize: 13.sp)),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await deleteAppointment(appointment.id!);
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text('Delete',
                        style: TextStyle(
                            color: Colors.white, fontSize: 13.sp)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Upcoming':
        return Colors.blue;
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _dialogInfo(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Text(
            '$title : ',
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12.sp),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        automaticallyImplyLeading: false,
        title: Text(
          'Appointments',
          style: TextStyle(color: Colors.white, fontSize: 18.sp),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(height: 12.h),

          // Search bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by patient or doctor name...',
                prefixIcon: Icon(Icons.search, size: 20.sp),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, size: 18.sp),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding:
                    EdgeInsets.symmetric(vertical: 0, horizontal: 16.w),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          SizedBox(height: 12.h),

          // Filter buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children:
                ['Upcoming', 'Completed', 'Cancelled'].map((status) {
              final isSelected = selectedStatus == status;
              return GestureDetector(
                onTap: () => setState(() => selectedStatus = status),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 20.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _statusColor(status)
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          SizedBox(height: 12.h),

          // Appointment list
          Expanded(
            child: ValueListenableBuilder<List<AppointmentModel>>(
              valueListenable: appointmentNotifier,
              builder: (context, allAppointments, _) {
                var filtered = allAppointments
                    .where((a) => a.status == selectedStatus)
                    .toList();

                if (_searchQuery.isNotEmpty) {
                  filtered = filtered.where((a) {
                    final patient = a.patientName.toLowerCase();
                    final doctor = a.doctorName.toLowerCase();
                    final dept = a.doctorDepartment.toLowerCase();
                    return patient.contains(_searchQuery) ||
                        doctor.contains(_searchQuery) ||
                        dept.contains(_searchQuery);
                  }).toList();
                }

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 60.sp, color: Colors.grey[400]),
                        SizedBox(height: 12.h),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No results for "$_searchQuery"'
                              : 'No $selectedStatus appointments',
                          style: TextStyle(
                              fontSize: 14.sp, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _buildAppointmentCard(filtered[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(AppointmentModel appointment) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Doctor info row
          Row(
            children: [
              // ── Doctor image ─────────────────────────────────────────────────
             ClipRRect(
  borderRadius: BorderRadius.circular(8.r),
  child: appointment.doctorImageBytes != null
      ? Image.memory(
          appointment.doctorImageBytes!,
          width: 55.w,
          height: 55.h,
          fit: BoxFit.cover,
        )
      : appointment.doctorImagePath != null &&
              appointment.doctorImagePath!.isNotEmpty
          ? Image.file(
              File(appointment.doctorImagePath!),
              width: 55.w,
              height: 55.h,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  _imagePlaceholder(55.w, 55.h),
            )
          : _imagePlaceholder(55.w, 55.h),
),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctorName,
                      style: TextStyle(
                          fontSize: 15.sp, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      appointment.doctorDepartment,
                      style:
                          TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color:
                      _statusColor(appointment.status).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  appointment.status,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: _statusColor(appointment.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),
          Divider(height: 1.h, color: Colors.grey[200]),
          SizedBox(height: 10.h),

          Row(
            children: [
              Icon(Icons.person_outline, size: 14.sp, color: Colors.grey),
              SizedBox(width: 6.w),
              Text(appointment.patientName,
                  style: TextStyle(fontSize: 13.sp)),
              const Spacer(),
              Icon(Icons.calendar_today, size: 14.sp, color: Colors.grey),
              SizedBox(width: 6.w),
              Text(appointment.appointmentDate,
                  style: TextStyle(fontSize: 13.sp)),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.access_time, size: 14.sp, color: Colors.grey),
              SizedBox(width: 6.w),
              Text(appointment.appointmentTime,
                  style: TextStyle(fontSize: 13.sp)),
              const Spacer(),
              Icon(Icons.bloodtype_outlined,
                  size: 14.sp, color: Colors.grey),
              SizedBox(width: 6.w),
              Text(appointment.patientBloodGroup,
                  style: TextStyle(fontSize: 13.sp)),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(Icons.phone_outlined, size: 14.sp, color: Colors.grey),
              SizedBox(width: 6.w),
              Text(appointment.patientPhone,
                  style: TextStyle(fontSize: 13.sp)),
              const Spacer(),
              Icon(Icons.notes, size: 14.sp, color: Colors.grey),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  appointment.visitReason,
                  style: TextStyle(fontSize: 13.sp),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => _deleteAppointment(appointment),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                ),
                child: Text(
                  'Delete',
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
              SizedBox(width: 8.w),
              if (appointment.status == 'Upcoming') ...[
                OutlinedButton(
                  onPressed: () =>
                      _updateStatus(appointment, 'Cancelled'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange),
                    padding: EdgeInsets.symmetric(
                        horizontal: 12.w, vertical: 6.h),
                  ),
                  child: Text(
                    'Cancel',
                    style:
                        TextStyle(color: Colors.orange, fontSize: 12.sp),
                  ),
                ),
                SizedBox(width: 8.w),
                ElevatedButton(
                  onPressed: () =>
                      _updateStatus(appointment, 'Completed'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(
                        horizontal: 12.w, vertical: 6.h),
                  ),
                  child: Text(
                    'Complete',
                    style:
                        TextStyle(color: Colors.white, fontSize: 12.sp),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(Icons.person, size: 28.sp, color: Colors.white),
    );
  }
}