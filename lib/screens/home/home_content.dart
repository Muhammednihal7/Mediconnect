import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_departmentfunctions.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/department_model.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/doctor/department.dart';
import 'package:mediconnect/screens/doctor/listdr.dart';
import 'package:mediconnect/widgets/doctor_card.dart';

class HomeContent extends StatefulWidget {
  final String searchQuery;

  const HomeContent({
    super.key,
    required this.searchQuery,
  });

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
  slivers: [
    SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        SizedBox(height: 20.h),

        if (widget.searchQuery.isEmpty) ...[
          // Looking For header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Looking For',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => const ScreenDeprtmnt(),
                      ),
                    );
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: const Color(0xFF2196F3),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Department icons
          SizedBox(
            height: 100.h,
            child: ValueListenableBuilder<List<DepartmentModel>>(
              valueListenable: departmentListNotify,
              builder: (context, deptList, _) {
                if (deptList.isEmpty) {
                  return Center(
                    child: Text(
                      'No departments added yet',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 13.sp,
                      ),
                    ),
                  );
                }

                final bgColors = [
                  const Color(0xFFE8F1FF),
                  const Color(0xFFE6F8EC),
                  const Color(0xFFF1E8FF),
                  const Color(0xFFFFF1E6),
                  const Color(0xFFFFE6F2),
                  const Color(0xFFE8F1FF),
                ];

                final iconColors = [
                  const Color(0xFF2196F3),
                  const Color(0xFF22C55E),
                  const Color(0xFF8B5CF6),
                  const Color(0xFFF97316),
                  const Color(0xFFEC4899),
                  const Color(0xFF3B82F6),
                ];

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: deptList.length,
                  itemBuilder: (context, index) {
                    final dept = deptList[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (ctx) => ScreenDeprtmnt(
                              initialCategory: dept.department,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 70.w,
                        margin: EdgeInsets.only(right: 6.w),
                        child: Column(
                          children: [
                            Container(
                              height: 60.h,
                              width: 60.w,
                              decoration: BoxDecoration(
                                color: bgColors[index % bgColors.length],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                getDepartmentIcon(dept.department),
                                color: iconColors[index % iconColors.length],
                                size: 28.sp,
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Text(
                              dept.department,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF1A1A2E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Doctors header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Our Doctors',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => const ScreenListDr(),
                      ),
                    );
                  },
                  child: Text(
                    'See All',
                    style: TextStyle(
                      color: const Color(0xFF2196F3),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 14.h),
        ],

        // Search title
        if (widget.searchQuery.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 18.w,
              vertical: 12.h,
            ),
            child: Text(
              'Results for "${widget.searchQuery}"',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),

        // Doctor list
        ValueListenableBuilder<List<DoctorModel>>(
            valueListenable: doctorNotifier,
            builder: (context, doctorList, _) {
              final filtered = widget.searchQuery.isEmpty
                  ? doctorList
                  : doctorList.where((doctor) {
                      final name = doctor.name?.toLowerCase() ?? '';
                      final dept = doctor.department?.toLowerCase() ?? '';
                      return name.contains(widget.searchQuery) ||
                          dept.contains(widget.searchQuery);
                    }).toList();

              if (doctorList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline,
                          size: 65.sp, color: Colors.grey[300]),
                      SizedBox(height: 14.h),
                      Text(
                        'No doctors added yet',
                        style: TextStyle(
                            color: Colors.grey[500], fontSize: 14.sp),
                      ),
                    ],
                  ),
                );
              }

              if (filtered.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off,
                          size: 65.sp, color: Colors.grey[300]),
                      SizedBox(height: 14.h),
                      Text(
                        'No results found',
                        style: TextStyle(
                            color: Colors.grey[500], fontSize: 14.sp),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: DoctorCard(doctor: filtered[index]),
                  );
                },
              );
            },
          ),
      ],
      ),
    )
  ],
    );
  }
}