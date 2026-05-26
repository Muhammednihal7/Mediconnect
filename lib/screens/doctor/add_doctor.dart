import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/department_model.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/database/models/shift_model.dart';
import 'dart:typed_data';

class ScreenAddDr extends StatefulWidget {
  final bool isEdit;
  final DoctorModel? doctor;

  const ScreenAddDr({
    super.key,
    this.isEdit = false,
    this.doctor,
  });

  @override
  State<ScreenAddDr> createState() => _ScreenAddDrState();
}

class _ScreenAddDrState extends State<ScreenAddDr> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _bioController = TextEditingController();

  File? _pickedImage;
  Uint8List? _imageBytes;
  File? pickedCertificate;
  Uint8List? _certificateBytes;
  String? _certificatePath;

  List<DepartmentModel> _departments = [];
  String? _selectedDepartment;

  String? _nonFormError;

  // ─── Shift state ─────────────────────────────────────────────────────────────
  // Morning shift toggle + times
  bool _morningEnabled = false;
  TimeOfDay? _morningFrom;
  TimeOfDay? _morningTo;

  // Afternoon shift toggle + times
  bool _afternoonEnabled = false;
  TimeOfDay? _afternoonFrom;
  TimeOfDay? _afternoonTo;

  // ─── Init ─────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    final box = await Hive.openBox<DepartmentModel>('departments');
    setState(() {
      _departments = box.values.toList();
    });
  }

  // ─── Pickers ──────────────────────────────────────────────────────────────────

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _pickedImage = null; // Not used on web
        });
      } else {
        setState(() => _pickedImage = File(pickedFile.path));
      }
    }
  }

  Future<void> _pickCertificate() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.image,
    allowMultiple: false,
    withData: true,
  );

  if (result != null && result.files.isNotEmpty) {
    final file = result.files.first;

    if (kIsWeb) {
      setState(() {
        _certificateBytes = file.bytes;
        _certificatePath = file.name;
        pickedCertificate = null;
      });
    } else {
      if (file.path != null) {
        setState(() {
          _certificatePath = file.path;
          pickedCertificate = File(file.path!);
          _certificateBytes = null;
        });
      }
    }
  }
}

  // ─── Shift time pickers ───────────────────────────────────────────────────────

  /// Picks a time for morning or afternoon, from or to.
  /// Morning: valid hours are 12AM–11:59AM (hour 0–11)
  /// Afternoon: valid hours are 12PM–11:59PM (hour 12–23)
  Future<void> _pickShiftTime({
    required bool isMorning,
    required bool isFrom,
  }) async {
    // Set a sensible initial time per slot
    TimeOfDay initial;
    if (isMorning) {
      initial = isFrom
          ? (TimeOfDay(hour: 9, minute: 0))
          : (TimeOfDay(hour: 12, minute: 0));
    } else {
      initial = isFrom
          ? (TimeOfDay(hour: 14, minute: 0))
          : (TimeOfDay(hour: 17, minute: 0));
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    );

    if (picked == null) return;

    // ── Validation per shift type ──────────────────────────────────────────────
    if (isMorning) {
      // Morning must be strictly AM (hour 0–11)
      if (picked.period != DayPeriod.am) {
        _showShiftError(
          'Morning shift times must be AM (before 12:00 PM).',
        );
        return;
      }
      if (!isFrom) {
        // To must be after From
        if (_morningFrom != null) {
          final fromMins = _morningFrom!.hour * 60 + _morningFrom!.minute;
          final toMins = picked.hour * 60 + picked.minute;
          if (toMins <= fromMins) {
            _showShiftError('Morning "To" time must be after "From" time.');
            return;
          }
        }
        setState(() => _morningTo = picked);
      } else {
        // Reset To if From changes
        setState(() {
          _morningFrom = picked;
          _morningTo = null;
        });
      }
    } else {
      // Afternoon must be PM (hour 12–23)
      if (picked.period != DayPeriod.pm) {
        _showShiftError(
          'Afternoon shift times must be PM (12:00 PM or later).',
        );
        return;
      }
      if (!isFrom) {
        if (_afternoonFrom != null) {
          final fromMins = _afternoonFrom!.hour * 60 + _afternoonFrom!.minute;
          final toMins = picked.hour * 60 + picked.minute;
          if (toMins <= fromMins) {
            _showShiftError('Afternoon "To" time must be after "From" time.');
            return;
          }
        }
        setState(() => _afternoonTo = picked);
      } else {
        setState(() {
          _afternoonFrom = picked;
          _afternoonTo = null;
        });
      }
    }
  }

  void _showShiftError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
        icon: Icon(Icons.warning_amber_rounded,
            color: Colors.orange, size: 36.r),
        title: Text('Invalid Time',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Text(message,
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[700])),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ─── Format time ──────────────────────────────────────────────────────────────

  String _fmt(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  // ─── Save ─────────────────────────────────────────────────────────────────────

  Future<void> _saveDoctor() async {
    setState(() => _nonFormError = null);

    if (!_formKey.currentState!.validate()) return;

    // Image + department + certificate check
    if (_selectedDepartment == null ||
    (_pickedImage == null && _imageBytes == null) ||
    (_certificatePath == null && _certificateBytes == null)) {
      setState(() {
        _nonFormError =
            'Please fill all fields including image, department, and certificate.';
      });
      return;
    }

    // At least one shift must be enabled and fully filled
    final morningReady =
        _morningEnabled && _morningFrom != null && _morningTo != null;
    final afternoonReady =
        _afternoonEnabled && _afternoonFrom != null && _afternoonTo != null;

    if (!morningReady && !afternoonReady) {
      setState(() {
        _nonFormError =
            'Please add at least one shift (Morning or Afternoon) with both From and To times.';
      });
      return;
    }

    // Validate enabled shifts have both times
    if (_morningEnabled && (_morningFrom == null || _morningTo == null)) {
      setState(() {
        _nonFormError =
            'Morning shift is enabled — please select both From and To times.';
      });
      return;
    }
    if (_afternoonEnabled && (_afternoonFrom == null || _afternoonTo == null)) {
      setState(() {
        _nonFormError =
            'Afternoon shift is enabled — please select both From and To times.';
      });
      return;
    }

    // Build shift list
    final List<ShiftModel> shifts = [];
    if (morningReady) {
      shifts.add(ShiftModel(
        shiftName: 'Morning',
        fromTime: _fmt(_morningFrom!),
        toTime: _fmt(_morningTo!),
      ));
    }
    if (afternoonReady) {
      shifts.add(ShiftModel(
        shiftName: 'Afternoon',
        fromTime: _fmt(_afternoonFrom!),
        toTime: _fmt(_afternoonTo!),
      ));
    }

    // Legacy fromTime/toTime: first shift start → last shift end
    final legacyFrom = shifts.first.fromTime;
    final legacyTo = shifts.last.toTime;

    final newDoctor = DoctorModel(
  name: _nameController.text.trim(),
  age: int.tryParse(_ageController.text.trim()),
  department: _selectedDepartment ?? '',
  qualification: _qualificationController.text.trim(),
  phone: int.parse(_phoneNumberController.text.trim()),
  fromTime: legacyFrom,
  toTime: legacyTo,

  imagePath: _pickedImage?.path ?? '',
  imageBytes: _imageBytes,

  biography: _bioController.text.trim(),

  certificatePath: _certificatePath,
  certificateBytes: _certificateBytes,

  isAvailable: true,
  shifts: shifts,
);

    await addDoctors(newDoctor);
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Doctor', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ── Name ────────────────────────────────────────────────────────
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Doctor Name'),
                validator: (v) => v!.isEmpty ? 'Please enter name' : null,
              ),
              SizedBox(height: 10.h),

              // ── Age ─────────────────────────────────────────────────────────
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                maxLength: 2,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter age';
                  final age = int.tryParse(v);
                  if (age == null || age < 1 || age > 99) {
                    return 'Enter valid 2-digit age';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10.h),

              // ── Qualification ────────────────────────────────────────────────
              TextFormField(
                controller: _qualificationController,
                decoration:
                    const InputDecoration(labelText: 'Qualification'),
                validator: (v) =>
                    v!.isEmpty ? 'Enter qualification' : null,
              ),
              SizedBox(height: 10.h),

              // ── Department ───────────────────────────────────────────────────
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                decoration: InputDecoration(
                  labelText: 'Select Department',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                items: _departments.map((dept) {
                  return DropdownMenuItem<String>(
                    value: dept.department,
                    child: Text(dept.department),
                  );
                }).toList(),
                onChanged: (v) =>
                    setState(() => _selectedDepartment = v!),
                validator: (v) =>
                    v == null ? 'Select department' : null,
              ),
              SizedBox(height: 10.h),

              // ── Phone ────────────────────────────────────────────────────────
              TextFormField(
                controller: _phoneNumberController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Please enter phone number';
                  }
                  if (v.length != 10) {
                    return 'Phone number must be exactly 10 digits';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10.h),

              // ── Biography ────────────────────────────────────────────────────
              TextFormField(
                controller: _bioController,
                decoration:
                    const InputDecoration(labelText: 'Short Biography'),
                maxLines: 3,
                validator: (v) =>
                    v!.isEmpty ? 'Enter biography' : null,
              ),
              SizedBox(height: 20.h),

              // ── Shifts ───────────────────────────────────────────────────────
              _buildShiftsSection(),
              SizedBox(height: 20.h),

              // ── Image Picker ─────────────────────────────────────────────────
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.black26),
                  ),
                 child: (_pickedImage != null || _imageBytes != null)
    ? ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: kIsWeb
            ? Image.memory(
                _imageBytes!,
                fit: BoxFit.cover,
                width: double.infinity,
              )
            : Image.file(
                _pickedImage!,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
      )
                      : Center(
                          child: Text(
                            'Tap to pick image',
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        ),
                ),
              ),
              SizedBox(height: 20.h),

              // ── Certificate Picker ───────────────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Certificate',
                    style: TextStyle(
                        fontSize: 16.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _pickCertificate,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Upload Certificate'),
                      ),
                      SizedBox(width: 16.w),
                      (pickedCertificate != null || _certificateBytes != null)
                          ? Container(
                              width: 80.w,
                              height: 80.h,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                              ),
                              child: kIsWeb
    ? Image.memory(
        _certificateBytes!,
        fit: BoxFit.cover,
      )
    : Image.file(
        pickedCertificate!,
        fit: BoxFit.cover,
      ),
                            )
                          : Text(
                              'No certificate selected',
                              style: TextStyle(fontSize: 10.sp),
                            ),
                    ],
                  ),
                ],
              ),

              // ── Error ────────────────────────────────────────────────────────
              if (_nonFormError != null)
  Container(
    margin: EdgeInsets.only(top: 10.h),
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: Colors.red.shade50,
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(
        color: Colors.red.shade200,
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.warning_amber_rounded,
          color: Colors.red,
          size: 22.sp,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            _nonFormError!,
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.red.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  ),
              SizedBox(height: 20.h),

              // ── Submit ───────────────────────────────────────────────────────
              ElevatedButton(
                onPressed: _saveDoctor,
                
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'Add Doctor',
                  style: TextStyle(fontSize: 16.sp, color: Colors.white),
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Shifts section ───────────────────────────────────────────────────────────

  Widget _buildShiftsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Icon(Icons.schedule, color: Colors.blue, size: 20.r),
            SizedBox(width: 8.w),
            Text(
              'Working Shifts',
              style: TextStyle(
                  fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          'Select at least one shift and set the working hours.',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
        ),
        SizedBox(height: 12.h),

        // Morning card
        _buildShiftCard(
          isMorning: true,
          enabled: _morningEnabled,
          fromTime: _morningFrom,
          toTime: _morningTo,
          icon: Icons.wb_sunny_outlined,
          color: Colors.orange,
          label: 'Morning Shift',
          hint: 'AM hours only',
          onToggle: (val) => setState(() {
            _morningEnabled = val;
            if (!val) {
              _morningFrom = null;
              _morningTo = null;
            }
          }),
        ),
        SizedBox(height: 12.h),

        // Afternoon card
        _buildShiftCard(
          isMorning: false,
          enabled: _afternoonEnabled,
          fromTime: _afternoonFrom,
          toTime: _afternoonTo,
          icon: Icons.wb_twilight_outlined,
          color: Colors.indigo,
          label: 'Afternoon Shift',
          hint: 'PM hours only',
          onToggle: (val) => setState(() {
            _afternoonEnabled = val;
            if (!val) {
              _afternoonFrom = null;
              _afternoonTo = null;
            }
          }),
        ),
      ],
    );
  }

  Widget _buildShiftCard({
    required bool isMorning,
    required bool enabled,
    required TimeOfDay? fromTime,
    required TimeOfDay? toTime,
    required IconData icon,
    required Color color,
    required String label,
    required String hint,
    required ValueChanged<bool> onToggle,
  }) {
    final isComplete = fromTime != null && toTime != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: enabled ? color.withOpacity(0.06) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: enabled
              ? (isComplete ? color : color.withOpacity(0.4))
              : Colors.grey.shade300,
          width: enabled ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          // ── Card header ──────────────────────────────────────────────────────
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: enabled
                        ? color.withOpacity(0.15)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(icon,
                      color: enabled ? color : Colors.grey,
                      size: 20.r),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: enabled ? color : Colors.grey,
                        ),
                      ),
                      Text(
                        enabled
                            ? (isComplete
                                ? '${_fmt(fromTime!)} — ${_fmt(toTime!)}'
                                : 'Set the times below')
                            : hint,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: enabled
                              ? (isComplete ? color : Colors.grey[600])
                              : Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                // Checkmark when complete
                if (enabled && isComplete)
                  Icon(Icons.check_circle,
                      color: color, size: 20.r),
                SizedBox(width: 6.w),
                // Toggle switch
                Switch(
                  value: enabled,
                  onChanged: onToggle,
                  activeColor: color,
                ),
              ],
            ),
          ),

          // ── Time pickers (only when enabled) ─────────────────────────────────
          if (enabled) ...[
            Divider(height: 1, color: color.withOpacity(0.2)),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                children: [
                  // From
                  Expanded(
                    child: _buildTimeTile(
                      label: 'From',
                      time: fromTime,
                      color: color,
                      onTap: () => _pickShiftTime(
                          isMorning: isMorning, isFrom: true),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Icon(Icons.arrow_forward,
                        size: 16.r, color: Colors.grey[400]),
                  ),
                  // To
                  Expanded(
                    child: _buildTimeTile(
                      label: 'To',
                      time: toTime,
                      color: color,
                      onTap: () => _pickShiftTime(
                          isMorning: isMorning, isFrom: false),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeTile({
    required String label,
    required TimeOfDay? time,
    required Color color,
    required VoidCallback onTap,
  }) {
    final hasTime = time != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: hasTime ? color.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: hasTime ? color.withOpacity(0.4) : Colors.grey.shade300,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              hasTime ? _fmt(time!) : '--:-- --',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: hasTime ? color : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }
}