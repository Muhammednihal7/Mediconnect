import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/database/models/department_model.dart';
import 'package:mediconnect/database/models/doctor_model.dart';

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
  File? pickedCertificate;
  String? _certificatePath;

  List<DepartmentModel> _departments = [];
  String? _selectedDepartment;

  TimeOfDay? _fromTime;
  TimeOfDay? _toTime;

  String? _nonFormError;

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

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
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
      setState(() {
        _certificatePath = path;
        pickedCertificate = File(path);
      });
    }
  }
}

  Future<void> _pickTime({required bool isFrom}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now( ),
    );

    if (picked !=Null   ) {
      setState(() {
        isFrom ? _fromTime = picked : _toTime = picked;
      });
    } 
  }      
  Future<void> _saveDoctor() async {
    setState(() {
      _nonFormError = null; 
    });
  
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDepartment == null ||
        _fromTime == null ||
        _toTime == null ||
        _pickedImage == null ||
        _certificatePath == null) {
      setState(() {
        _nonFormError =
            "Please fill all fields including image, department, time and certificate.";
      });
      return;
    }

    final newDoctor = DoctorModel(
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text.trim()),
      department: _selectedDepartment ?? '',
      qualification: _qualificationController.text.trim(),
      phone: int.parse(_phoneNumberController.text.trim()),
      fromTime: _fromTime?.format(context) ?? '',  
      toTime: _toTime?.format(context) ?? '',
      imagePath: _pickedImage?.path ?? '',
      biography: _bioController.text.trim(),
      certificatePath: _certificatePath,
      isAvailable: true,
    );

    await addDoctors(newDoctor);
   Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Doctor'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Doctor Name'),
                validator: (value) => value!.isEmpty ? 'Please enter name' : null,
              ),
              SizedBox(height: 10.h),

              /// Age
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                maxLength: 2,
                decoration: InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter age';
                  final age = int.tryParse(value);
                  if (age == null || age < 1 || age > 99) {
                    return 'Enter valid 2-digit age';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10.h),

              /// Qualification
              TextFormField(
                controller: _qualificationController,
                decoration: const InputDecoration(labelText: 'Qualification'),
                validator: (value) => value!.isEmpty ? 'Enter qualification' : null,
              ),
              SizedBox(height: 10.h),

              /// Department Dropdown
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
                onChanged: (value) {
                  setState(() {
                    _selectedDepartment = value!;
                  });
                },
                validator: (value) => value == null ? 'Select department' : null,
              ),
              SizedBox(height: 10.h),

              /// Time Pickers
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickTime(isFrom: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: Text(
                        _fromTime == null
                            ? 'Pick From Time'
                            : 'From: ${_fromTime!.format(context)}',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickTime(isFrom: false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: Text(
                        _toTime == null
                            ? 'Pick To Time'
                            : 'To: ${_toTime!.format(context)}',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),

              /// Phone Number
              TextFormField(
                controller: _phoneNumberController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter phone number';
                  if (value.length != 10) return 'Phone number must be exactly 10 digits';
                  return null;
                },
              ),
              SizedBox(height: 10.h),

              /// Biography
              TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(labelText: 'Short Biography'),
                maxLines: 3,
                validator: (value) => value!.isEmpty ? 'Enter biography' : null,
              ),
              SizedBox(height: 16.h),

              /// Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.black26),
                  ),
                  child: _pickedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Image.file(_pickedImage!, fit: BoxFit.cover),
                        )
                      : Center(
                          child: Text(
                            "Tap to pick image",
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        ),
                ),
              ),
              SizedBox(height: 20.h),

              /// Certificate Picker
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Certificate',
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _pickCertificate,
                        icon: Icon(Icons.upload_file),
                        label: Text('Upload Certificate'),
                      ),
                      SizedBox(width: 16.w),
                      pickedCertificate != null
                          ? Container(
                              width: 80.w,
                              height: 80.h,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                              ),
                              child: Image.file(pickedCertificate!, fit: BoxFit.cover),
                            )
                          : Text(
                              "No certificate selected",
                              style: TextStyle(fontSize: 10.sp),
                            ),
                    ],
                  ),
                ],
              ),

              /// Error Display
              if (_nonFormError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _nonFormError!,
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              SizedBox(height: 20.h),

              /// Submit Button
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
                  style: TextStyle(fontSize: 16.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
