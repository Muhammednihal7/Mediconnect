import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

ValueNotifier<List<DoctorModel>> doctorNotifier = ValueNotifier([]);

Future<void> addDoctors(DoctorModel value) async {
  final doctorDb = await Hive.openBox<DoctorModel>('DoctorsDb');
  int id = await doctorDb.add(value);
  value.id = id;
  await doctorDb.put(id, value);
  doctorNotifier.notifyListeners();
  await getAllDoctors();
}

Future<void> getAllDoctors() async {
  final doctorDb = await Hive.openBox<DoctorModel>('DoctorsDb');
  doctorNotifier.value.clear();
  doctorNotifier.value.addAll(doctorDb.values);
  doctorNotifier.notifyListeners();
}

Future<void> deleteDoctor(int id) async {
  final doctorDb = await Hive.openBox<DoctorModel>('DoctorsDb');
  await doctorDb.delete(id);
  await getAllDoctors();
}
Future<void> updateDoctor(DoctorModel doctor) async {
  final box = await Hive.openBox<DoctorModel>('DoctorsDb'); 
  await box.put(doctor.id, doctor);
  await getAllDoctors();
}

Future<void> refreshDoctorList() async {
  final box = await Hive.openBox<DoctorModel>('DoctorsDb'); 
  doctorNotifier.value = box.values.toList();
  doctorNotifier.notifyListeners();
}

Future<void> toggleDoctorAvailability(DoctorModel doctor) async {
  final box = await Hive.openBox<DoctorModel>('DoctorsDb');
  doctor.isAvailable = !(doctor.isAvailable ?? true);
  await box.put(doctor.id, doctor);
  await getAllDoctors();
}


bool isDoctorOnLeave(DoctorModel doctor) {
  if (doctor.leaveStart == null || doctor.leaveEnd == null) return false;

  try {
    final today = DateTime.now();
    final start = _parseLeaveDate(doctor.leaveStart!);
    final end = _parseLeaveDate(doctor.leaveEnd!);

    if (start == null || end == null) return false;

    return today.isAfter(start.subtract(const Duration(days: 1))) &&
        today.isBefore(end.add(const Duration(days: 1)));
  } catch (e) {
    return false;
  }
}

DateTime? _parseLeaveDate(String dateStr) {
  try {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final parts = dateStr.split(' ');
    final day = int.parse(parts[0]);
    final month = months.indexOf(parts[1]) + 1;
    final year = int.parse(parts[2]);
    return DateTime(year, month, day);
  } catch (e) {
    return null;
  }
}


Future<void> setDoctorLeave(
    DoctorModel doctor, String leaveStart, String leaveEnd) async {
  final box = await Hive.openBox<DoctorModel>('DoctorsDb');
  doctor.leaveStart = leaveStart;
  doctor.leaveEnd = leaveEnd;
  await box.put(doctor.id, doctor);
  await getAllDoctors();

}


Future<void> cancelDoctorLeave(DoctorModel doctor) async {
  final box = await Hive.openBox<DoctorModel>('DoctorsDb');
  doctor.leaveStart = null;
  doctor.leaveEnd = null;
  await box.put(doctor.id, doctor);
  await getAllDoctors();
}