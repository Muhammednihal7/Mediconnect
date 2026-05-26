import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_authfunctions.dart';
import 'package:mediconnect/database/models/admin_model.dart';
import 'package:mediconnect/screens/auth/login.dart';

class ScreenProfile extends StatefulWidget {
  const ScreenProfile({super.key});

  @override
  State<ScreenProfile> createState() => _ScreenProfileState();
}

class _ScreenProfileState extends State<ScreenProfile> {
  AdminModel? _admin;

  @override
  void initState() {
    super.initState();
    _loadAdmin();
  }

  Future<void> _loadAdmin() async {
    final admin = await getCurrentAdmin();
    setState(() => _admin = admin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: TextStyle(color: Colors.white, fontSize: 20.sp),
        ),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        children: [
          // Hospital info header
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24.r),
                bottomRight: Radius.circular(24.r),
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45.r,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.local_hospital,
                    size: 45.sp,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  _admin?.hospitalName ?? 'Hospital Name',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Admin Account',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),


          SizedBox(height: 16.h),

          // Menu items
         _buildSectionHeader('Account'),

_buildProfileTile(
  Icons.description_outlined,
  'Terms & Conditions',
  onTap: () {
    _showInfoDialog(
      title: 'Terms & Conditions',
      content:
          'This hospital management application is intended for administrative and appointment management purposes only. Users must ensure that all patient and doctor information entered is accurate and confidential. Unauthorized access, misuse of data, or modification of records is strictly prohibited.',
    );
  },
),

_buildProfileTile(
  Icons.info_outline,
  'About',
  onTap: () {
    _showInfoDialog(
      title: 'About',
      content:
          'MediConnect is a hospital management application designed to manage doctors, appointments, departments, and patient interactions efficiently. The app helps streamline hospital administrative workflows with a clean and user-friendly interface.',
    );
  },
),

_buildProfileTile(
  Icons.help_outline,
  'Help',
  onTap: () {
    _showInfoDialog(
      title: 'Help & Support',
      content:
          'Need help with MediConnect?\n\n'
          'For assistance regarding appointments, doctors, departments, or technical issues, please contact support.\n\n'
          'Email: mhmdnihal543@gmail.com\n'
          'Phone: +91 7306680067\n\n'
          'Please ensure all doctor and appointment details are entered correctly before contacting support.',
    );
  },
),

          _buildProfileTile(
            Icons.logout,
            'Log Out',
            color: Colors.red,
            onTap: () {
              showDialog(
  context: context,
  builder: (ctx) => AlertDialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20.r),
    ),
    contentPadding: EdgeInsets.all(20.w),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 30.r,
          backgroundColor: Colors.red.withOpacity(0.12),
          child: Icon(
            Icons.logout_rounded,
            color: Colors.red,
            size: 34.sp,
          ),
        ),

        SizedBox(height: 16.h),

        Text(
          'Log Out',
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(height: 10.h),

        Text(
          'Are you sure you want to log out of your account?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.grey[700],
            height: 1.5,
          ),
        ),

        SizedBox(height: 20.h),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  padding:
                      EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(12.r),
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),

            SizedBox(width: 10.w),

            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);

                  Navigator.of(context)
                      .pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (ctx) =>
                          const ScreenLogin(),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding:
                      EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(12.r),
                  ),
                ),
                child: const Text(
                  'Log Out',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);
            },
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }


  Widget _buildProfileTile(
    IconData icon,
    String title, {
    VoidCallback? onTap,
    Color? color,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: ListTile(
        leading: CircleAvatar(
          radius: 18.r,
          backgroundColor:
              (color ?? Colors.blue).withOpacity(0.1),
          child: Icon(icon,
              color: color ?? Colors.blue, size: 20.sp),
        ),
        title: Text(
          title,
          style: TextStyle(
              fontSize: 15.sp,
              color: color ?? Colors.black),
        ),
        trailing: Icon(Icons.chevron_right,
            size: 20.sp, color: Colors.grey),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    );
  }

  void _showInfoDialog({
  required String title,
  required String content,
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),

      title: Text(
        title,
        style: TextStyle(
          fontSize: 17.sp,
          fontWeight: FontWeight.bold,
        ),
      ),

      content: SingleChildScrollView(
        child: Text(
          content,
          style: TextStyle(
            fontSize: 13.sp,
            height: 1.5,
            color: Colors.grey[700],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(ctx);
          },
          child: Text(
            'Close',
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.blue,
            ),
          ),
        ),
      ],
    ),
  );
}
}