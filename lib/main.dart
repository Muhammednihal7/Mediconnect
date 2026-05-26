import 'package:flutter/foundation.dart';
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
    return LayoutBuilder(
      builder: (context, constraints) {
        // If the screen width is larger than a typical mobile (500px), it's a tablet or desktop viewport
        final isTabletOrDesktop = constraints.maxWidth > 500;
        
        // On tablet/desktop, set designSize to match the actual screen dimensions. 
        // This stops ScreenUtil from scaling fonts/paddings to giant sizes on wider viewports.
        final Size designSize = isTabletOrDesktop
            ? Size(constraints.maxWidth, constraints.maxHeight)
            : const Size(360, 640);

        return ScreenUtilInit(
          designSize: designSize,
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => MaterialApp(
            debugShowCheckedModeBanner: false,
            home: child,
          ),
          child: const ScreenSplash(),
        );
      },
    );
  }
}