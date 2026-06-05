import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mediconnect/database/models/appointment_model.dart';

// Notifier to update UI reactively
ValueNotifier<List<AppointmentModel>> appointmentNotifier = ValueNotifier([]);

// Add a new appointment
Future<void> addAppointment(AppointmentModel appointment) async {
  final box = await Hive.openBox<AppointmentModel>('AppointmentsDb');
  int id = await box.add(appointment);
  appointment.id = id;
  await box.put(id, appointment);
  await getAllAppointments();
}

// Get all appointments
Future<void> getAllAppointments() async {
  final box = await Hive.openBox<AppointmentModel>('AppointmentsDb');
  appointmentNotifier.value = box.values.toList();
  appointmentNotifier.notifyListeners();
}

// Update appointment status (Upcoming / Completed / Cancelled)
Future<void> updateAppointmentStatus(int id, String status) async {
  final box = await Hive.openBox<AppointmentModel>('AppointmentsDb');
  final appointment = box.get(id);
  if (appointment != null) {
    appointment.status = status;
    await box.put(id, appointment);
    await getAllAppointments();
  }
}

// Delete an appointment
Future<void> deleteAppointment(int id) async {
  final box = await Hive.openBox<AppointmentModel>('AppointmentsDb');
  await box.delete(id);
  await getAllAppointments();
}

// Get appointments filtered by status
List<AppointmentModel> getAppointmentsByStatus(String status) {
  return appointmentNotifier.value
      .where((a) => a.status == status)
      .toList();
}

// Get today's appointments for notifications
List<AppointmentModel> getTodaysAppointments() {
  final today = DateTime.now();
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final todayStr =
      '${today.day.toString().padLeft(2, '0')} ${months[today.month - 1]} ${today.year}';
  return appointmentNotifier.value
      .where((a) => a.appointmentDate == todayStr)
      .toList();
}
