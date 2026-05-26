import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mediconnect/constants/app_constants.dart';
import 'package:mediconnect/database/functions/db_departmentfunctions.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/department_model.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/appointment/appointment.dart';
import 'package:mediconnect/screens/doctor/add_doctor.dart';
import 'package:mediconnect/widgets/doctor_card.dart';




class ScreenDeprtmnt extends StatefulWidget {
  final bool fromNav;
  final String? initialCategory;
  const ScreenDeprtmnt({super.key, this.fromNav = false, this.initialCategory});

  @override
  State<ScreenDeprtmnt> createState() => _ScreenDeprtmntState();
}

class _ScreenDeprtmntState extends State<ScreenDeprtmnt> {
  String selectedCategory = 'All';
  List<DoctorModel> doctorList = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  Future<void> deleteDepartment(int id) async {
    final box = await Hive.openBox<DepartmentModel>('departments');
    await box.delete(id);
    departmentListNotify.value = box.values.toList();
  }

@override
void initState() {
  super.initState();
  if (widget.initialCategory != null) {
    selectedCategory = widget.initialCategory!;
  }
  _init();
  _searchController.addListener(() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  });
}

Future<void> _init() async {
  await getAllDepartment();
  await loadDoctors();
  setState(() {}); // force rebuild after data loads
}

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadDoctors() async {
    final docBox = await Hive.openBox<DoctorModel>('DoctorsDb');
    setState(() {
      doctorList = docBox.values.toList();
    });
  }

  void _showAddDepartmentDialog() {
  String? selectedDept;
  bool isCustom = false;
  final customController = TextEditingController();

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Add Department'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedDept,
              hint: const Text('Select a department'),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: [
                ...predefinedDepartments.map((dept) {
                  return DropdownMenuItem<String>(
                    value: dept,
                    child: Text(dept),
                  );
                }),
                const DropdownMenuItem<String>(
                  value: 'Other',
                  child: Text('Other (Custom)'),
                ),
              ],
              onChanged: (value) {
                setDialogState(() {
                  selectedDept = value;
                  isCustom = value == 'Other';
                });
              },
            ),
            if (isCustom) ...[
              SizedBox(height: 12.h),
              TextField(
                controller: customController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Enter custom department name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), // ← no dispose here
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final deptName = isCustom
                  ? customController.text.trim()
                  : selectedDept;

              if (deptName == null || deptName.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please enter a department name')),
                );
                return;
              }

              final existing = departmentListNotify.value
                  .any((d) => d.department == deptName);
              if (existing) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('$deptName is already added')),
                );
                return;
              }

              final newDepartment =
                  DepartmentModel(department: deptName);
              final box =
                  await Hive.openBox<DepartmentModel>('departments');
              int id = await box.add(newDepartment);
              newDepartment.id = id;
              await box.put(id, newDepartment);
              await getAllDepartment();
await loadDoctors();
Navigator.pop(context);// ← no dispose here
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ),
  );
}

void _showEditDepartmentDialog(DepartmentModel dept) {
  final editController = TextEditingController(text: dept.department);

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Edit Department'),
      content: TextField(
        controller: editController,
        decoration: InputDecoration(
          hintText: 'Enter new department name',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final newName = editController.text.trim();
            final oldName = dept.department; 

            if (newName.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Please enter a department name')),
              );
              return;
            }

          
            final existing = departmentListNotify.value
                .any((d) => d.department == newName && d.id != dept.id);
            if (existing) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$newName already exists')),
              );
              return;
            }

            // Update department in Hive
            final box =
                await Hive.openBox<DepartmentModel>('departments');
            dept.department = newName;
            await box.put(dept.id, dept);
            departmentListNotify.value = box.values.toList();

            // Update selected category if it was this department
            if (selectedCategory == oldName) {
              setState(() => selectedCategory = newName);
            }

            // Update all doctors with old department name
            final docBox =
                await Hive.openBox<DoctorModel>('DoctorsDb');
            for (final doctor in docBox.values) {
              if (doctor.department == oldName) {
                doctor.department = newName;
                await docBox.put(doctor.id, doctor);
              }
            }
            await getAllDoctors();
            await loadDoctors();

            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

void _showDeleteDepartmentDialog(DepartmentModel dept) {
  // Find all doctors assigned to this department
  final assignedDoctors = doctorList
      .where((doc) => doc.department == dept.department)
      .toList();

  // If doctors are assigned, show warning instead of delete dialog
  if (assignedDoctors.isNotEmpty) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 24.sp),
            SizedBox(width: 8.w),
            const Text('Cannot Delete'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The following doctor(s) are assigned to "${dept.department}":',
              style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
            ),
            SizedBox(height: 12.h),
            // List each assigned doctor
            ...assignedDoctors.map((doctor) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 16.sp, color: Colors.blue),
                      SizedBox(width: 6.w),
                      Text(
                        doctor.name ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                )),
            SizedBox(height: 8.h),
            Text(
              'Please reassign or delete these doctors before deleting this department.',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return; // Stop here — don't show delete dialog
  }

  // No doctors assigned — safe to delete
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete Department'),
      content: Text(
        'Are you sure you want to delete "${dept.department}" department?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            await deleteDepartment(dept.id!);
            if (selectedCategory == dept.department) {
              setState(() => selectedCategory = 'All');
            }
            Navigator.pop(ctx);
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Delete', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    // Filter doctors by selected category first
    final categoryFiltered = selectedCategory == 'All'
        ? doctorList
        : doctorList
            .where((doc) => doc.department == selectedCategory)
            .toList();

    // Then filter by search query
    final filteredDoctors = _searchQuery.isEmpty
        ? categoryFiltered
        : categoryFiltered.where((doc) {
            final name = doc.name?.toLowerCase() ?? '';
            final dept = doc.department?.toLowerCase() ?? '';
            return name.contains(_searchQuery) ||
                dept.contains(_searchQuery);
          }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (ctx) => ScreenAddDr()));
        },
      ),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120.h),
        child: AppBar(
          automaticallyImplyLeading: !widget.fromNav,
          backgroundColor: Colors.blue,
          title: const Text('Departments',
              style: TextStyle(color: Colors.white)),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle, size: 28, color: Colors.white),
              onPressed: _showAddDepartmentDialog,
            ),
          ],
          flexibleSpace: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 80.h, 16.w, 10.h),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search doctors in department...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    EdgeInsets.symmetric(vertical: 0.h, horizontal: 16.w),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 15.h),

          // Department filter chips
          ValueListenableBuilder<List<DepartmentModel>>(
            valueListenable: departmentListNotify,
            builder: (context, deptList, _) {
              return SizedBox(
                height: 40.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: deptList.length + 1,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  itemBuilder: (context, index) {
                    final category =
                        index == 0 ? 'All' : deptList[index - 1].department;
                    final isSelected = selectedCategory == category;
                    return Padding(
                      padding: EdgeInsets.only(right: 12.w),
                      child: GestureDetector(
  onTap: () => setState(() => selectedCategory = category),
  onLongPress: index == 0
      ? null
      : () {
          showModalBottomSheet(
            context: context,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(16.r),
              ),
            ),
            builder: (ctx) => Padding(
  padding: EdgeInsets.all(16.w),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        deptList[index - 1].department,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 16.h),

      // Show edit only for custom departments
      if (!predefinedDepartments.contains(deptList[index - 1].department))
        ListTile(
          leading: Icon(Icons.edit, color: Colors.blue, size: 22.sp),
          title: Text('Edit Department',
              style: TextStyle(fontSize: 14.sp)),
          onTap: () {
            Navigator.pop(ctx);
            _showEditDepartmentDialog(deptList[index - 1]);
          },
        ),

      ListTile(
        leading: Icon(Icons.delete, color: Colors.red, size: 22.sp),
        title: Text('Delete Department',
            style: TextStyle(fontSize: 14.sp)),
        onTap: () {
          Navigator.pop(ctx);
          _showDeleteDepartmentDialog(deptList[index - 1]);
        },
      ),
      SizedBox(height: 8.h),
    ],
  ),
),
          );
        },
  child: Container(  // ← THIS WAS MISSING
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    decoration: BoxDecoration(
      color: isSelected ? Colors.blue : Colors.transparent,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(color: Colors.blue),
    ),
    child: Text(
      category,
      style: TextStyle(
        color: isSelected ? Colors.white : Colors.blue,
        fontWeight: FontWeight.w500,
        fontSize: 14.sp,
      ),
    ),
  ),
),
                    );
                  },
                ),
              );
            },
          ),

          SizedBox(height: 12.h),

          // Doctor list
          Expanded(
            child: filteredDoctors.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off,
                            size: 60.sp, color: Colors.grey[400]),
                        SizedBox(height: 12.h),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No doctors found for "$_searchQuery"'
                              : 'No doctors in this department',
                          style: TextStyle(
                              fontSize: 14.sp, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                :  ListView.builder(
  padding: EdgeInsets.symmetric(horizontal: 12.w),
  itemCount: filteredDoctors.length,
  itemBuilder: (context, index) {
    final doctor = filteredDoctors[index];
    return DoctorCard(
      doctor: doctor,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ScreenAppointment(doctor: doctor),
        ),
      ),
    );
  },
),
          ),
        ],
      ),
    );
  }
}