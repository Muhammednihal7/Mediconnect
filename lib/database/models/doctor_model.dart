import 'package:hive/hive.dart';
import 'package:mediconnect/database/models/shift_model.dart';
import 'dart:typed_data';

part 'doctor_model.g.dart';

@HiveType(typeId: 2)
class DoctorModel extends HiveObject { 
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? department;

  @HiveField(3)
  String? imagePath;

  @HiveField(4)
  String? qualification;

  @HiveField(5)
  int? age;

  @HiveField(6)
  int phone;

  @HiveField(7)
  String? biography;

  @HiveField(8)
  String? fromTime;

  @HiveField(9)
  String? toTime;

  @HiveField(10)
  String? certificatePath;

  @HiveField(11)
  bool isAvailable;

  @HiveField(12)
  String? leaveStart;

  @HiveField(13)
  String? leaveEnd;

   @HiveField(14)
  List<ShiftModel>? shifts;

  @HiveField(15)
  Uint8List? imageBytes;

  @HiveField(16)
  Uint8List? certificateBytes;

  


  var specialty;

  DoctorModel({
    this.id,
    required this.name,
    required this.department,
    required this.imagePath,
    required this.qualification,
    required this.age,
    required this.phone,
    required this.biography,
    required this.fromTime,
    required this.toTime,
    required this.certificatePath,
    this.isAvailable = true,
    this.leaveStart,
    this.leaveEnd,
    this.shifts,
    this.imageBytes,
    this.certificateBytes,
   
  });
}
