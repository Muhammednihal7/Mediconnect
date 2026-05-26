import 'dart:typed_data';

import 'package:hive/hive.dart';
part 'appointment_model.g.dart';

@HiveType(typeId: 3)
class AppointmentModel extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String patientName;

  @HiveField(2)
  String patientPhone;

  @HiveField(3)
  String patientDob;

  @HiveField(4)
  String patientAddress;

  @HiveField(5)
  String patientBloodGroup;

  @HiveField(6)
  String visitReason;

  @HiveField(7)
  String? patientEmail;

  @HiveField(8)
  String doctorName;

  @HiveField(9)
  String doctorDepartment;

  @HiveField(10)
  String? doctorImagePath;

  @HiveField(11)
  String appointmentDate;

  @HiveField(12)
  String appointmentTime;

  @HiveField(13)
  String status;

  @HiveField(14)
 Uint8List? doctorImageBytes;

  AppointmentModel({
    this.id,
    required this.patientName,
    required this.patientPhone,
    required this.patientDob,
    required this.patientAddress,
    required this.patientBloodGroup,
    required this.visitReason,
    this.patientEmail,
    required this.doctorName,
    required this.doctorDepartment,
    this.doctorImagePath,
    required this.appointmentDate,
    required this.appointmentTime,
    this.doctorImageBytes,
    this.status = 'Upcoming',
  });
}