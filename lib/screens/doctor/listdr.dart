import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/doctor/add_doctor.dart';
import 'package:mediconnect/screens/doctor/doctor_details.dart';
import 'package:mediconnect/widgets/doctor_card.dart';

class ScreenListDr extends StatefulWidget {
  final bool fromNav;
  const ScreenListDr({super.key, this.fromNav = false});

  @override
  State<ScreenListDr> createState() => _ScreenListDrState();
}

class _ScreenListDrState extends State<ScreenListDr> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    getAllDoctors();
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

  void _showDeleteDoctorDialog(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Doctor', style: TextStyle(fontSize: 16.sp)),
        content: Text(
          'Are you sure you want to delete this doctor?',
          style: TextStyle(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(fontSize: 13.sp)),
          ),
          ElevatedButton(
            onPressed: () {
              deleteDoctor(id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete',
                style:
                    TextStyle(fontSize: 13.sp, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120.h),
        child: AppBar(
          backgroundColor: Colors.blue,
          centerTitle: true,
          automaticallyImplyLeading: !widget.fromNav,
          title: Text(
            'Doctors',
            style: TextStyle(color: Colors.white, fontSize: 20.sp),
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: IconButton(
                icon: Icon(Icons.add_circle,
                    size: 28.sp, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ScreenAddDr()),
                  );
                },
              ),
            ),
          ],
          flexibleSpace: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: SizedBox(
                  height: 40.h,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name or department',
                      prefixIcon: Icon(Icons.search, size: 20.sp),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, size: 18.sp),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16.w),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ValueListenableBuilder<List<DoctorModel>>(
        valueListenable: doctorNotifier,
        builder: (context, doctorList, _) {
          final filtered = _searchQuery.isEmpty
              ? doctorList
              : doctorList.where((doctor) {
                  final name = doctor.name?.toLowerCase() ?? '';
                  final department =
                      doctor.department?.toLowerCase() ?? '';
                  return name.contains(_searchQuery) ||
                      department.contains(_searchQuery);
                }).toList();

          if (doctorList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off_outlined,
                      size: 60.sp, color: Colors.grey[400]),
                  SizedBox(height: 12.h),
                  Text(
                    'No doctors added yet.',
                    style: TextStyle(
                        fontSize: 14.sp, color: Colors.grey[500]),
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
                      size: 60.sp, color: Colors.grey[400]),
                  SizedBox(height: 12.h),
                  Text(
                    'No doctors found for "$_searchQuery"',
                    style: TextStyle(
                        fontSize: 14.sp, color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(12.w),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final doctor = filtered[index];
              return DoctorCard(
                doctor: doctor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ScreenDoctorDetails(doctor: doctor),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}