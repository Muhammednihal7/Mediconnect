import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_appointmentfunctions.dart';
import 'package:mediconnect/database/models/appointment_model.dart';
import 'package:mediconnect/database/models/doctor_model.dart';

class ScreenPatientDetails extends StatefulWidget {
  final DoctorModel doctor;
  final String appointmentDate;
  final String appointmentTime;

  const ScreenPatientDetails({
    super.key,
    required this.doctor,
    required this.appointmentDate,
    required this.appointmentTime,
  });

  @override
  State<ScreenPatientDetails> createState() => _ScreenPatientDetailsState();
}

class _ScreenPatientDetailsState extends State<ScreenPatientDetails> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String? _selectedBloodGroup;
  bool _isSaving = false;

  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _reasonController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _selectDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
       const months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
_dobController.text =
    '${picked.day.toString().padLeft(2, '0')} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  Future<void> _saveAppointment() async {
  print('DEBUG: save called');
  
  final isValid = _formKey.currentState!.validate();
  print('DEBUG: form valid = $isValid');
  
  if (!isValid) return;

  print('DEBUG: blood group = $_selectedBloodGroup');
  
  if (_selectedBloodGroup == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select a blood group')),
    );
    return;
  }

  print('DEBUG: saving appointment...');
  setState(() => _isSaving = true);

  final appointment = AppointmentModel(
  patientName: _nameController.text.trim(),
  patientPhone: _phoneController.text.trim(),
  patientDob: _dobController.text.trim(),
  patientAddress: _addressController.text.trim(),
  patientBloodGroup: _selectedBloodGroup!,
  visitReason: _reasonController.text.trim(),
  patientEmail: _emailController.text.trim().isEmpty
      ? null
      : _emailController.text.trim(),

  doctorName: widget.doctor.name ?? '',
  doctorDepartment: widget.doctor.department ?? '',

  doctorImagePath: widget.doctor.imagePath,
  doctorImageBytes: widget.doctor.imageBytes,

  appointmentDate: widget.appointmentDate,
  appointmentTime: widget.appointmentTime,
  status: 'Upcoming',
);

  await addAppointment(appointment);
  print('DEBUG: appointment saved');

  setState(() => _isSaving = false);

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
          Icons.check_circle_outline,
          color: Colors.white,
          size: 22.sp,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            'Appointment booked successfully',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Patient Details',
            style: TextStyle(fontSize: 18.sp, color: Colors.white)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Appointment summary card
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appointment Summary',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text('Doctor: ${widget.doctor.name ?? ''}',
                        style: TextStyle(fontSize: 13.sp)),
                    Text('Department: ${widget.doctor.department ?? ''}',
                        style: TextStyle(fontSize: 13.sp)),
                    Text('Date: ${widget.appointmentDate}',
                        style: TextStyle(fontSize: 13.sp)),
                    Text('Time: ${widget.appointmentTime}',
                        style: TextStyle(fontSize: 13.sp)),
                  ],
                ),
              ),

              SizedBox(height: 20.h),

              // Name
              _buildTextField(
                label: 'Full Name',
                controller: _nameController,
                validator: (value) =>
                    value!.isEmpty ? 'Please enter patient name' : null,
              ),

              // DOB
              GestureDetector(
                onTap: _selectDob,
                child: AbsorbPointer(
                  child: _buildTextField(
                    label: 'Date of Birth',
                    controller: _dobController,
                    validator: (value) =>
                        value!.isEmpty ? 'Please select date of birth' : null,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                ),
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
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  if (value.length != 10) {
                    return 'Phone number must be 10 digits';
                  }
                  return null;
                },
              ),

              // Blood Group
              Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: DropdownButtonFormField<String>(
                  value: _selectedBloodGroup,
                  decoration: InputDecoration(
                    labelText: 'Blood Group',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  items: _bloodGroups
                      .map((group) => DropdownMenuItem(
                            value: group,
                            child: Text(group),
                          ))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedBloodGroup = value),
                  validator: (value) =>
                      value == null ? 'Please select blood group' : null,
                ),
              ),

              // Address
              _buildTextField(
                label: 'Address',
                controller: _addressController,
                maxLines: 2,
                validator: (value) =>
                    value!.isEmpty ? 'Please enter address' : null,
              ),

              // Reason
              _buildTextField(
                label: 'Reason for Visit / Symptoms',
                controller: _reasonController,
                maxLines: 2,
                validator: (value) =>
                    value!.isEmpty ? 'Please enter reason for visit' : null,
              ),

              // Email (optional)
              _buildTextField(
                label: 'Email (optional)',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        .hasMatch(value)) {
                      return 'Enter a valid email';
                    }
                  }
                  return null;
                },
              ),

              SizedBox(height: 24.h),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveAppointment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Confirm Booking',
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
    Widget? suffixIcon,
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
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        validator: validator,
      ),
    );
  }
}