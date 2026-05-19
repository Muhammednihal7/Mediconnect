import 'package:mediconnect/database/models/department_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

ValueNotifier<List<DepartmentModel>> departmentListNotify = ValueNotifier([]);

Future<void> addDepartment(DepartmentModel value) async {
  final box = await Hive.openBox<DepartmentModel>('departments');

  final isExists = box.values.any((dept) => dept.department == value.department);

  if (!isExists) {
    int id = await box.add(value);
    value.id = id;
    await box.put(id, value);
    await getAllDepartment();
  } else {
    print('Department already exists');
  }
}

Future<void> getAllDepartment() async {
  final box = await Hive.openBox<DepartmentModel>('departments');
  departmentListNotify.value = box.values.toList(); // ← replaces list, triggers notifier
}


IconData getDepartmentIcon(String department) {
  final name = department.toLowerCase();

  if (name.contains('cardio') || name.contains('heart')) {
    return Icons.monitor_heart;
  } else if (name.contains('dent')) {
    return Icons.medical_services;
  } else if (name.contains('derma') || name.contains('skin')) {
    return Icons.face;
  } else if (name.contains('ent') || name.contains('ear') || name.contains('nose')) {
    return Icons.hearing;
  } else if (name.contains('ortho') || name.contains('bone')) {
    return Icons.accessibility_new;
  } else if (name.contains('neuro') || name.contains('brain')) {
    return Icons.psychology;
  } else if (name.contains('paediat') || name.contains('child') || name.contains('pediatr')) {
    return Icons.child_care;
  } else if (name.contains('gynae') || name.contains('gyneco') || name.contains('obstet')) {
    return Icons.pregnant_woman;
  } else if (name.contains('ophthal') || name.contains('eye')) {
    return Icons.remove_red_eye;
  } else if (name.contains('gastro') || name.contains('stomach')) {
    return Icons.sick;
  } else if (name.contains('pulmo') || name.contains('lung') || name.contains('chest')) {
    return Icons.air;
  } else if (name.contains('urol') || name.contains('kidney')) {
    return Icons.water_drop;
  } else if (name.contains('oncol') || name.contains('cancer')) {
    return Icons.biotech;
  } else if (name.contains('psych') || name.contains('mental')) {
    return Icons.self_improvement;
  } else if (name.contains('radio') || name.contains('scan') || name.contains('xray')) {
    return Icons.document_scanner;
  } else if (name.contains('emergency') || name.contains('casualty')) {
    return Icons.emergency;
  } else if (name.contains('general') || name.contains('gp')) {
    return Icons.local_hospital;
  } else {
    return Icons.medical_services; // default
  }
}