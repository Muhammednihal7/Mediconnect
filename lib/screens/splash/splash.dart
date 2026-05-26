import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_appointmentfunctions.dart';
import 'package:mediconnect/database/functions/db_authfunctions.dart';
import 'package:mediconnect/database/functions/db_departmentfunctions.dart';
import 'package:mediconnect/database/functions/db_doctorfunctions.dart';
import 'package:mediconnect/screens/auth/login.dart';
import 'package:mediconnect/screens/auth/setup.dart';


class ScreenSplash extends StatefulWidget {
  const ScreenSplash({super.key});

  @override
  State<ScreenSplash> createState() => _ScreenSplashState();
}

class _ScreenSplashState extends State<ScreenSplash> {
  String _loadingText = 'Initializing...';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadDataAndNavigate();
  }

  Future<void> _loadDataAndNavigate() async {
    try {
      // Step 1
      setState(() => _loadingText = 'Loading departments...');
      await getAllDepartment();

      // Step 2
      setState(() => _loadingText = 'Loading doctors...');
      await getAllDoctors();

      // Step 3
      setState(() => _loadingText = 'Loading appointments...');
      await getAllAppointments();

      // Step 4 — minimum splash display time
      setState(() => _loadingText = 'Ready!');
      await Future.delayed(const Duration(milliseconds: 500));

      // Navigate to home
      final exists = await adminExists();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (ctx) => exists ? const ScreenLogin() : const ScreenSetup(),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _loadingText = 'Something went wrong. Please restart the app.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            SizedBox(
              width: 200.w,
              height: 200.h,
              child: Image.asset('assets/splash.png'),
            ),

            SizedBox(height: 40.h),

            // Loading indicator or error
            if (!_hasError) ...[
              SizedBox(
                width: 30.w,
                height: 30.h,
                child: const CircularProgressIndicator(
                  color: Colors.blue,
                  strokeWidth: 3,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                _loadingText,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Colors.grey[600],
                ),
              ),
            ] else ...[
              Icon(Icons.error_outline, color: Colors.red, size: 40.sp),
              SizedBox(height: 12.h),
              Text(
                _loadingText,
                style: TextStyle(fontSize: 13.sp, color: Colors.red),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                    _loadingText = 'Initializing...';
                  });
                  _loadDataAndNavigate();
                },
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}