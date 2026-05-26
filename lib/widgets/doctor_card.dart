import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/appointment/appointment.dart';
import 'dart:io';

class DoctorCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback? onTap;

  const DoctorCard({
    super.key,
    required this.doctor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = doctor.isAvailable ?? true;
    final bool onLeave = isDoctorOnLeave(doctor);

    return GestureDetector(
      onTap: onTap ??
          () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ScreenAppointment(doctor: doctor),
                ),
              ),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Doctor photo ───────────────────────────────────────────────────
            ClipRRect(
  borderRadius: BorderRadius.circular(50.r),
  child: kIsWeb
      ? (doctor.imageBytes != null
          ? Image.memory(
              doctor.imageBytes!,
              width: 75.w,
              height: 75.h,
              fit: BoxFit.cover,
            )
          : _placeholder())
      : (doctor.imagePath != null &&
              doctor.imagePath!.isNotEmpty
          ? Image.file(
              File(doctor.imagePath!),
              width: 75.w,
              height: 75.h,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          : _placeholder()),
),

            SizedBox(width: 14.w),

            // ── Doctor info ────────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name ?? 'No Name',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A2E),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    doctor.department ?? '',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFF2196F3),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    doctor.biography ?? 'No biography added.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[500],
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            SizedBox(width: 10.w),

            // ── Right side ─────────────────────────────────────────────────────
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Availability pill
                GestureDetector(
                  onTap: onLeave
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(
                                isAvailable
                                    ? 'Mark Unavailable'
                                    : 'Mark Available',
                                style: TextStyle(fontSize: 16.sp),
                              ),
                              content: Text(
                                'Are you sure you want to mark Dr. ${doctor.name} as ${isAvailable ? 'Unavailable' : 'Available'}?',
                                style: TextStyle(fontSize: 13.sp),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('No'),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    await toggleDoctorAvailability(doctor);
                                    Navigator.pop(ctx);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isAvailable
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                  child: Text(
                                    isAvailable
                                        ? 'Mark Unavailable'
                                        : 'Mark Available',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: onLeave
                          ? const Color(0xFFFFF3E0)
                          : isAvailable
                              ? const Color(0xFFE6F8EC)
                              : const Color(0xFFFFEBEB),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7.w,
                          height: 7.h,
                          decoration: BoxDecoration(
                            color: onLeave
                                ? const Color(0xFFF97316)
                                : isAvailable
                                    ? const Color(0xFF22C55E)
                                    : const Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          onLeave
                              ? 'On Leave'
                              : isAvailable
                                  ? 'Available'
                                  : 'Unavailable',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: onLeave
                                ? const Color(0xFFF97316)
                                : isAvailable
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                // Book button
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScreenAppointment(doctor: doctor),
                    ),
                  ),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 20.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2196F3),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Book',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _placeholder() {
    return Container(
      width: 75.w,
      height: 75.h,
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FF),
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Icon(
        Icons.person,
        size: 36.sp,
        color: const Color(0xFF2196F3),
      ),
    );
  }
}