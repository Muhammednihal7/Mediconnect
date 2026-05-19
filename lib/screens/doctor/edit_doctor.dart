import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mediconnect/database/functions/db_departmentfunctions.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/doctor_model.dart';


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
  TimeOfDay? _fromTime;
  TimeOfDay? _toTime;
@override
void initState() {
  super.initState();
  _nameController = TextEditingController(text: widget.doctor.name);
  _ageController = TextEditingController(text: widget.doctor.age?.toString());
  _phoneController = TextEditingController(text: widget.doctor.phone.toString());
  _qualificationController = TextEditingController(text: widget.doctor.qualification);
  _bioController = TextEditingController(text: widget.doctor.biography ?? '');
  _selectedDepartment = widget.doctor.department;
  _updateImage = widget.doctor.imagePath;
  _certificateImage = widget.doctor.certificatePath;
  _fromTime = _parseTime(widget.doctor.fromTime ?? '');
  _toTime = _parseTime(widget.doctor.toTime ?? '');

  // Validate department exists in available list
  final availableDepts = departmentListNotify.value
      .map((d) => d.department)
      .toList();
  if (!availableDepts.contains(_selectedDepartment)) {
    _selectedDepartment = null;
  }
}

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _qualificationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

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

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _pickTime({required bool isFrom}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: (isFrom ? _fromTime : _toTime) ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        isFrom ? _fromTime = picked : _toTime = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _updateImage = pickedFile.path);
    }
  }

  Future<void> _pickCertificate() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.isNotEmpty) {
      final path = result.files.first.path;
      if (path != null) {
        setState(() => _certificateImage = path);
      }
    }
  }

  Future<void> _updateDoctor() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDepartment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a department')),
      );
      return;
    }

    final updatedDoctor = DoctorModel(
      name: _nameController.text.trim(),
      department: _selectedDepartment!,
      age: int.tryParse(_ageController.text.trim()),
      phone: int.tryParse(_phoneController.text.trim()) ?? 0,
      qualification: _qualificationController.text.trim(),
      biography: _bioController.text.trim(),
      fromTime: _fromTime != null ? _formatTime(_fromTime!) : '',
      toTime: _toTime != null ? _formatTime(_toTime!) : '',
      imagePath: _updateImage,
      certificatePath: _certificateImage,
      isAvailable: widget.doctor.isAvailable ?? true, 
    );
    updatedDoctor.id = widget.doctor.id;

    await updateDoctor(updatedDoctor);
    await refreshDoctorList();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Doctor updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      // Pop back to home screen
     Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _deleteDoctor() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Doctor'),
        content: const Text(
            'Are you sure you want to delete this doctor? '),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await deleteDoctor(widget.doctor.id!);
              Navigator.pop(ctx);
              // Pop all the way back to home
              Navigator.of(context)
                  .popUntil((route) => route.isFirst);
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
              // Profile image picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 50.r,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _updateImage != null
                        ? FileImage(File(_updateImage!))
                        : null,
                    child: _updateImage == null
                        ? Icon(Icons.add_a_photo,
                            size: 30.sp, color: Colors.white)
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

              // Name
              _buildTextField(
                label: 'Doctor Name',
                controller: _nameController,
                validator: (v) =>
                    v!.isEmpty ? 'Please enter name' : null,
              ),

              // Age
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

              // Qualification
              _buildTextField(
                label: 'Qualification',
                controller: _qualificationController,
                validator: (v) =>
                    v!.isEmpty ? 'Please enter qualification' : null,
              ),

              // Phone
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
                  if (v.length != 10) {
                    return 'Phone must be 10 digits';
                  }
                  return null;
                },
              ),

             // Department dropdown — load from Hive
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
    onChanged: (value) =>
        setState(() => _selectedDepartment = value),
    validator: (v) =>
        v == null ? 'Please select department' : null,
  ),
),

              // Time pickers
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickTime(isFrom: true),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue),
                      child: Text(
                        _fromTime == null
                            ? 'Pick From Time'
                            : 'From: ${_formatTime(_fromTime!)}',
                        style: TextStyle(
                            color: Colors.white, fontSize: 13.sp),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickTime(isFrom: false),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue),
                      child: Text(
                        _toTime == null
                            ? 'Pick To Time'
                            : 'To: ${_formatTime(_toTime!)}',
                        style: TextStyle(
                            color: Colors.white, fontSize: 13.sp),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              // Biography
              _buildTextField(
                label: 'Biography',
                controller: _bioController,
                maxLines: 3,
                validator: (v) =>
                    v!.isEmpty ? 'Please enter biography' : null,
              ),

              // Certificate picker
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

              // Update button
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