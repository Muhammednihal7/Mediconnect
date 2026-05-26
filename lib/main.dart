import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mediconnect/database/models/appointment_model.dart';
import 'package:mediconnect/database/models/department_model.dart';
import 'package:mediconnect/database/models/doctor_model.dart';
import 'package:mediconnect/screens/splash/splash.dart';
import 'package:mediconnect/database/models/admin_model.dart';
import 'package:mediconnect/database/models/shift_model.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Register adapters
  if (!Hive.isAdapterRegistered(DepartmentModelAdapter().typeId)) {
    Hive.registerAdapter(DepartmentModelAdapter());
  }
  if (!Hive.isAdapterRegistered(DoctorModelAdapter().typeId)) {
    Hive.registerAdapter(DoctorModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppointmentModelAdapter().typeId)) {
    Hive.registerAdapter(AppointmentModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AdminModelAdapter().typeId)) {
  Hive.registerAdapter(AdminModelAdapter());
}
if (!Hive.isAdapterRegistered(ShiftModelAdapter().typeId)) {
  Hive.registerAdapter(ShiftModelAdapter());
}


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 640),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: child,
        );
      },
      child: const ScreenSplash(),
    );
  }
}