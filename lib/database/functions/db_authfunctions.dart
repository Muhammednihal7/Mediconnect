import 'package:hive_flutter/hive_flutter.dart';
import 'package:mediconnect/database/models/admin_model.dart';

// Check if admin account exists
Future<bool> adminExists() async {
  final box = await Hive.openBox<AdminModel>('AdminDb');
  return box.isNotEmpty;
}

// Register new admin
Future<bool> registerAdmin(String hospitalName, String password) async {
  final box = await Hive.openBox<AdminModel>('AdminDb');
  final exists = box.values.any((a) => a.hospitalName == hospitalName);
  if (exists) return false;

  final admin = AdminModel(
    hospitalName: hospitalName,
    password: password,
  );
  await box.add(admin);
  return true;
}

Future<AdminModel?> loginAdmin(String hospitalName, String password) async {
  final box = await Hive.openBox<AdminModel>('AdminDb');
  try {
    return box.values.firstWhere(
      (a) => a.hospitalName == hospitalName && a.password == password,
    );
  } catch (e) {
    return null;
  }
}

// Get current admin
Future<AdminModel?> getCurrentAdmin() async {
  final box = await Hive.openBox<AdminModel>('AdminDb');
  if (box.isEmpty) return null;
  return box.values.first;
}