import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mediconnect/database/functions/db_departmentfunctions.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/database/models/shift_model.dart';
import 'dart:typed_data';

class EditDoctorScreen extends StatefulWidget {
  final DoctorModel doctor;
  const EditDoctorScreen({super.key, required this.doctor});

  @override
  State<EditDoctorScreen> createState() => _EditDoctorScreenState();
}

class _EditDoctorScreenState extends State<EditDoctorScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _phoneController;
  late TextEditingController _qualificationController;
  late TextEditingController _bioController;

  String? _selectedDepartment;
  String? _updateImage;
  String? _certificateImage;
  Uint8List? _imageBytes;
  Uint8List? _certificateBytes;
  // ─── Shift state ─────────────────────────────────────────────────────────────
  bool _morningEnabled = false;
  TimeOfDay? _morningFrom;
  TimeOfDay? _morningTo;

  bool _afternoonEnabled = false;
  TimeOfDay? _afternoonFrom;
  TimeOfDay? _afternoonTo;

  String? _shiftError;

  // ─── Init ─────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.doctor.name);
    _ageController =
        TextEditingController(text: widget.doctor.age?.toString());
    _phoneController =
        TextEditingController(text: widget.doctor.phone.toString());
    _qualificationController =
        TextEditingController(text: widget.doctor.qualification);
    _bioController =
        TextEditingController(text: widget.doctor.biography ?? '');
    _selectedDepartment = widget.doctor.department;
    _updateImage = widget.doctor.imagePath;
    _certificateImage = widget.doctor.certificatePath;

    // Pre-fill shifts from existing doctor data
    if (widget.doctor.shifts != null) {
      for (final shift in widget.doctor.shifts!) {
        if (shift.shiftName?.toLowerCase() == 'morning') {
          _morningEnabled = true;
          _morningFrom = _parseTime(shift.fromTime);
          _morningTo = _parseTime(shift.toTime);
        } else if (shift.shiftName?.toLowerCase() == 'afternoon') {
          _afternoonEnabled = true;
          _afternoonFrom = _parseTime(shift.fromTime);
          _afternoonTo = _parseTime(shift.toTime);
        }
      }
    } else {
      // Legacy doctor with no shifts — pre-fill morning from fromTime/toTime
      final from = _parseTime(widget.doctor.fromTime ?? '');
      final to = _parseTime(widget.doctor.toTime ?? '');
      if (from != null && to != null) {
        _morningEnabled = true;
        _morningFrom = from;
        _morningTo = to;
      }
    }

    // Validate department still exists in Hive list
    final availableDepts =
        departmentListNotify.value.map((d) => d.department).toList();
    if (!availableDepts.contains(_selectedDepartment)) {
      _selectedDepartment = null;
    }
  }

  // ─── Dispose ──────────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _qualificationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // ─── Time utilities ───────────────────────────────────────────────────────────

  TimeOfDay? _parseTime(String timeStr) {
    try {
      final parts = timeStr.trim().split(' ');
      final timeParts = parts[0].split(':');
      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1]);
      final period = parts[1].toUpperCase();
      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      return null;
    }
  }

  String _fmt(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  // ─── Shift time pickers ───────────────────────────────────────────────────────

  Future<void> _pickShiftTime({
    required bool isMorning,
    required bool isFrom,
  }) async {
    TimeOfDay initial;
    if (isMorning) {
      initial = isFrom
          ? (_morningFrom ?? const TimeOfDay(hour: 9, minute: 0))
          : (_morningTo ?? const TimeOfDay(hour: 12, minute: 0));
    } else {
      initial = isFrom
          ? (_afternoonFrom ?? const TimeOfDay(hour: 14, minute: 0))
          : (_afternoonTo ?? const TimeOfDay(hour: 17, minute: 0));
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

    if (isMorning) {
      if (picked.period != DayPeriod.am) {
        _showShiftError('Morning shift times must be AM (before 12:00 PM).');
        return;
      }
      if (!isFrom) {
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
        setState(() {
          _morningFrom = picked;
          _morningTo = null; // reset To when From changes
        });
      }
    } else {
      if (picked.period != DayPeriod.pm) {
        _showShiftError(
            'Afternoon shift times must be PM (12:00 PM or later).');
        return;
      }
      if (!isFrom) {
        if (_afternoonFrom != null) {
          final fromMins =
              _afternoonFrom!.hour * 60 + _afternoonFrom!.minute;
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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
        icon: Icon(Icons.warning_amber_rounded,
            color: Colors.orange, size: 36.r),
        title: Text('Invalid Time',
            style:
                TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold)),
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

  // ─── Image / certificate pickers ─────────────────────────────────────────────

 Future<void> _pickImage() async {
  final picker = ImagePicker();

  final pickedFile =
      await picker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    if (kIsWeb) {
      final bytes = await pickedFile.readAsBytes();

      setState(() {
        _imageBytes = bytes;
        _updateImage = null;
      });
    } else {
      setState(() {
        _updateImage = pickedFile.path;
      });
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
        _certificateBytes = file.bytes;    // ← store bytes
        _certificateImage = file.name;     // ← just filename for reference
      });
    } else {
      setState(() {
        _certificateImage = file.path;
        _certificateBytes = null;
      });
    }
  }
}

  // ─── Update ───────────────────────────────────────────────────────────────────

  Future<void> _updateDoctor() async {
    setState(() => _shiftError = null);

    if (!_formKey.currentState!.validate()) return;

    if (_selectedDepartment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a department')),
      );
      return;
    }

    // Shift validation
    final morningReady =
        _morningEnabled && _morningFrom != null && _morningTo != null;
    final afternoonReady =
        _afternoonEnabled && _afternoonFrom != null && _afternoonTo != null;

    if (!morningReady && !afternoonReady) {
      setState(() {
        _shiftError =
            'Please add at least one shift (Morning or Afternoon) with both From and To times.';
      });
      return;
    }

    if (_morningEnabled && (_morningFrom == null || _morningTo == null)) {
      setState(() {
        _shiftError =
            'Morning shift is enabled — please select both From and To times.';
      });
      return;
    }

    if (_afternoonEnabled &&
        (_afternoonFrom == null || _afternoonTo == null)) {
      setState(() {
        _shiftError =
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

    final updatedDoctor = DoctorModel(
  name: _nameController.text.trim(),
  department: _selectedDepartment!,
  age: int.tryParse(_ageController.text.trim()),
  phone: int.tryParse(_phoneController.text.trim()) ?? 0,
  qualification: _qualificationController.text.trim(),
  biography: _bioController.text.trim(),

  fromTime: shifts.first.fromTime,
  toTime: shifts.last.toTime,

  // IMAGE
  imagePath: _updateImage,
  imageBytes: _imageBytes ?? widget.doctor.imageBytes,

  // CERTIFICATE
  certificatePath: _certificateImage,
  certificateBytes:
      _certificateBytes ?? widget.doctor.certificateBytes,

  isAvailable: widget.doctor.isAvailable ?? true,
  shifts: shifts,
);
    updatedDoctor.id = widget.doctor.id;

    await updateDoctor(updatedDoctor);
    await refreshDoctorList();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.green,
    margin: EdgeInsets.all(16.w),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.r),
    ),
    content: Row(
      children: [
        Icon(
          Icons.person_add_alt_1,
          color: Colors.white,
          size: 22.sp,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            'Doctor updated successfully',
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  ),
);
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  // ─── Delete ───────────────────────────────────────────────────────────────────

  Future<void> _deleteDoctor() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Doctor'),
        content:
            const Text('Are you sure you want to delete this doctor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await deleteDoctor(widget.doctor.id!);
              Navigator.pop(ctx);
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Doctor',
            style: TextStyle(fontSize: 18.sp, color: Colors.white)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: _deleteDoctor,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ── Profile image ────────────────────────────────────────────────
              Center(
  child: GestureDetector(
    onTap: _pickImage,
    child: CircleAvatar(
      radius: 50.r,
      backgroundColor: Colors.grey[300],

      backgroundImage: _imageBytes != null
          ? MemoryImage(_imageBytes!)
          : _updateImage != null &&
                  _updateImage!.isNotEmpty
              ? FileImage(File(_updateImage!))
              : null,

      child: _imageBytes == null &&
              (_updateImage == null ||
                  _updateImage!.isEmpty)
          ? Icon(
              Icons.add_a_photo,
              size: 30.sp,
              color: Colors.white,
            )
          : null,
    ),
  ),
),
SizedBox(height: 8.h),
              Center(
                child: Text('Tap to change photo',
                    style: TextStyle(
                        fontSize: 12.sp, color: Colors.grey[600])),
              ),
              SizedBox(height: 20.h),

              // ── Name ─────────────────────────────────────────────────────────
              _buildTextField(
                label: 'Doctor Name',
                controller: _nameController,
                validator: (v) =>
                    v!.isEmpty ? 'Please enter name' : null,
              ),

              // ── Age ──────────────────────────────────────────────────────────
              _buildTextField(
                label: 'Age',
                controller: _ageController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter age';
                  final age = int.tryParse(v);
                  if (age == null || age < 1 || age > 99) {
                    return 'Enter valid age';
                  }
                  return null;
                },
              ),

              // ── Qualification ─────────────────────────────────────────────────
              _buildTextField(
                label: 'Qualification',
                controller: _qualificationController,
                validator: (v) =>
                    v!.isEmpty ? 'Please enter qualification' : null,
              ),

              // ── Phone ─────────────────────────────────────────────────────────
              _buildTextField(
                label: 'Phone Number',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Please enter phone number';
                  }
                  if (v.length != 10) return 'Phone must be 10 digits';
                  return null;
                },
              ),

              // ── Department ────────────────────────────────────────────────────
              Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: DropdownButtonFormField<String>(
                  value: _selectedDepartment,
                  decoration: InputDecoration(
                    labelText: 'Select Department',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  items: departmentListNotify.value.map((dept) {
                    return DropdownMenuItem<String>(
                      value: dept.department,
                      child: Text(dept.department),
                    );
                  }).toList(),
                  onChanged: (v) =>
                      setState(() => _selectedDepartment = v),
                  validator: (v) =>
                      v == null ? 'Please select department' : null,
                ),
              ),

              // ── Shifts ────────────────────────────────────────────────────────
              _buildShiftsSection(),
              SizedBox(height: 16.h),

              // ── Shift error ───────────────────────────────────────────────────
              if (_shiftError != null)
                Container(
                  padding: EdgeInsets.all(10.w),
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline,
                          color: Colors.red, size: 18.r),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _shiftError!,
                          style: TextStyle(
                              color: Colors.red, fontSize: 12.sp),
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Biography ─────────────────────────────────────────────────────
              _buildTextField(
                label: 'Biography',
                controller: _bioController,
                maxLines: 3,
                validator: (v) =>
                    v!.isEmpty ? 'Please enter biography' : null,
              ),

              // ── Certificate ───────────────────────────────────────────────────
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickCertificate,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Update Certificate'),
                  ),
                  SizedBox(width: 12.w),
                  if (_certificateImage != null)
                    Text(
                      'Certificate selected',
                      style: TextStyle(
                          color: Colors.green, fontSize: 12.sp),
                    ),
                ],
              ),
              SizedBox(height: 24.h),

              // ── Update button ─────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: _updateDoctor,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Update Doctor',
                    style:
                        TextStyle(fontSize: 16.sp, color: Colors.white),
                  ),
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
          // Header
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
                if (enabled && isComplete)
                  Icon(Icons.check_circle, color: color, size: 20.r),
                SizedBox(width: 6.w),
                Switch(
                  value: enabled,
                  onChanged: onToggle,
                  activeColor: color,
                ),
              ],
            ),
          ),

          // Time pickers
          if (enabled) ...[
            Divider(height: 1, color: color.withOpacity(0.2)),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                children: [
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
          color:
              hasTime ? color.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: hasTime
                ? color.withOpacity(0.4)
                : Colors.grey.shade300,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style:
                  TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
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

  // ─── Text field helper ────────────────────────────────────────────────────────

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        validator: validator,
      ),
    );
  }
}