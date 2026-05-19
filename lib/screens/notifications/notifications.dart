import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_appointmentfunctions.dart';
import 'package:mediconnect/database/models/appointment_model.dart';

class ScreenNotific extends StatelessWidget {
  const ScreenNotific({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Notifications',
          style: TextStyle(color: Colors.white, fontSize: 18.sp),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ValueListenableBuilder<List<AppointmentModel>>(
        valueListenable: appointmentNotifier,
        builder: (context, appointments, _) {
          if (appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none,
                      size: 60.sp, color: Colors.grey[400]),
                  SizedBox(height: 12.h),
                  Text(
                    'No notifications yet',
                    style:
                        TextStyle(fontSize: 14.sp, color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          final todayAppointments = getTodaysAppointments();
          final upcoming = appointments
              .where((a) => a.status == 'Upcoming')
              .toList();
          final completed = appointments
              .where((a) => a.status == 'Completed')
              .toList();
          final cancelled = appointments
              .where((a) => a.status == 'Cancelled')
              .toList();

          return ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              // Today's appointments
              if (todayAppointments.isNotEmpty) ...[
                _buildSectionHeader('Today', Colors.red),
                SizedBox(height: 8.h),
                ...todayAppointments.map((a) => _buildNotificationCard(
                      a,
                      icon: Icons.notifications_active,
                      color: Colors.red,
                      title: 'Appointment Today!',
                    )),
                SizedBox(height: 16.h),
              ],

              // Upcoming
              if (upcoming.isNotEmpty) ...[
                _buildSectionHeader('Upcoming', Colors.blue),
                SizedBox(height: 8.h),
                ...upcoming.map((a) => _buildNotificationCard(
                      a,
                      icon: Icons.calendar_today,
                      color: Colors.blue,
                      title: 'Upcoming Appointment',
                    )),
                SizedBox(height: 16.h),
              ],

              // Completed
              if (completed.isNotEmpty) ...[
                _buildSectionHeader('Completed', Colors.green),
                SizedBox(height: 8.h),
                ...completed.map((a) => _buildNotificationCard(
                      a,
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                      title: 'Appointment Completed',
                    )),
                SizedBox(height: 16.h),
              ],

              // Cancelled
              if (cancelled.isNotEmpty) ...[
                _buildSectionHeader('Cancelled', Colors.orange),
                SizedBox(height: 8.h),
                ...cancelled.map((a) => _buildNotificationCard(
                      a,
                      icon: Icons.cancel_outlined,
                      color: Colors.orange,
                      title: 'Appointment Cancelled',
                    )),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 18.h,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationCard(
    AppointmentModel appointment, {
    required IconData icon,
    required Color color,
    required String title,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20.sp, color: color),
          ),

          SizedBox(width: 12.w),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Patient: ${appointment.patientName}',
                  style: TextStyle(fontSize: 13.sp),
                ),
                Text(
                  'Doctor: ${appointment.doctorName}',
                  style: TextStyle(fontSize: 13.sp),
                ),
                Text(
                  'Date: ${appointment.appointmentDate} at ${appointment.appointmentTime}',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          // Color dot
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}