import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/appointment/booking_date.dart';
import 'package:mediconnect/screens/doctor/doctor_details.dart';

class ScreenAppointment extends StatefulWidget {
  final DoctorModel doctor;

  const ScreenAppointment({super.key, required this.doctor});

  @override
  State<ScreenAppointment> createState() => _ScreenAppointmentState();
}

class _ScreenAppointmentState extends State<ScreenAppointment> {
  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white, size: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Appointment',
          style: TextStyle(color: Colors.white, fontSize: 18.sp),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.0.w),
              children: [
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(16.0.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Doctor image ───────────────────────────────────────
                        CircleAvatar(
  radius: 40.r,
  backgroundColor: Colors.grey[300],

  backgroundImage: doctor.imageBytes != null
      ? MemoryImage(doctor.imageBytes!)
      : doctor.imagePath != null &&
              doctor.imagePath!.isNotEmpty
          ? FileImage(File(doctor.imagePath!))
          : null,

  child: doctor.imageBytes == null &&
          (doctor.imagePath == null ||
              doctor.imagePath!.isEmpty)
      ? Icon(
          Icons.person,
          size: 36.sp,
          color: Colors.white,
        )
      : null,
),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doctor.name ?? 'No Name',
                                style: TextStyle(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                doctor.biography ?? 'No bio available',
                                style: TextStyle(fontSize: 14.sp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'Biography',
                  style: TextStyle(
                      fontSize: 18.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8.h),
                Text(
                  doctor.biography ?? 'No bio available',
                  style: TextStyle(fontSize: 14.sp),
                ),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (ctx) =>
                                ScreenDoctorDetails(doctor: doctor)));
                      },
                      child: Text(
                        "Doctor's details",
                        style: TextStyle(
                            fontSize: 18.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right, size: 24.sp),
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(10.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue,
                    shape: const CircleBorder(),
                    padding: EdgeInsets.all(10.w),
                  ),
                  child: Icon(Icons.favorite_border, size: 20.sp),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (ctx) =>
                            SelectDateTimeScreen(doctor: doctor),
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.blue,
                      minimumSize: Size(0, 50.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                    ),
                    child: Text('Book an Appointment',
                        style: TextStyle(fontSize: 16.sp)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}