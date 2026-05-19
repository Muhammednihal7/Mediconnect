import 'dart:io';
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

  Future<void> _updateStatus(AppointmentModel appointment, String status) async {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          Icon(
            status == 'Completed'
                ? Icons.check_circle_outline
                : Icons.cancel_outlined,
            color: status == 'Completed' ? Colors.green : Colors.orange,
            size: 24.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            status == 'Completed' ? 'Complete Appointment' : 'Cancel Appointment',
            style: TextStyle(fontSize: 16.sp),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to mark this appointment as $status?',
            style: TextStyle(fontSize: 13.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            'Patient: ${appointment.patientName}',
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
          ),
          Text(
            'Doctor: ${appointment.doctorName}',
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
          ),
          Text(
            'Date: ${appointment.appointmentDate} at ${appointment.appointmentTime}',
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('No'),
        ),
        ElevatedButton(
          onPressed: () async {
            await updateAppointmentStatus(appointment.id!, status);
            Navigator.pop(ctx);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                status == 'Completed' ? Colors.green : Colors.orange,
          ),
          child: Text(
            'Yes, $status',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

  Future<void> _deleteAppointment(AppointmentModel appointment) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Appointment'),
        content: Text(
            'Are you sure you want to delete ${appointment.patientName}\'s appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await deleteAppointment(appointment.id!);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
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
            children: ['Upcoming', 'Completed', 'Cancelled'].map((status) {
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
                // Filter by status
                var filtered = allAppointments
                    .where((a) => a.status == selectedStatus)
                    .toList();

                // Filter by search query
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
                    final appointment = filtered[index];
                    return _buildAppointmentCard(appointment);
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
              appointment.doctorImagePath != null &&
                      appointment.doctorImagePath!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.file(
                        File(appointment.doctorImagePath!),
                        width: 55.w,
                        height: 55.h,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Container(
                      width: 55.w,
                      height: 55.h,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(Icons.person,
                          size: 28.sp, color: Colors.white),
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
                      style: TextStyle(
                          fontSize: 13.sp, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _statusColor(appointment.status).withOpacity(0.15),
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

          // Patient + date/time info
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
              // Delete button always visible
              OutlinedButton(
                onPressed: () => _deleteAppointment(appointment),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: EdgeInsets.symmetric(
                      horizontal: 12.w, vertical: 6.h),
                ),
                child: Text(
                  'Delete',
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
              SizedBox(width: 8.w),

              // Cancel button only for Upcoming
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
                    style: TextStyle(
                        color: Colors.orange, fontSize: 12.sp),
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
                    style: TextStyle(
                        color: Colors.white, fontSize: 12.sp),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}