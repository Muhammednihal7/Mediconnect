import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_authfunctions.dart';
import 'package:mediconnect/screens/appointment/myappointments.dart';
import 'package:mediconnect/screens/doctor/listdr.dart';
import 'package:mediconnect/screens/home/analytics.dart';
import 'package:mediconnect/screens/notifications/notifications.dart';
import 'package:mediconnect/screens/profile/profile.dart';
import 'package:mediconnect/screens/home/home_content.dart';

class ScreenHome extends StatefulWidget {
  const ScreenHome({super.key});

  @override
  State<ScreenHome> createState() => _ScreenHomeState();
}

class _ScreenHomeState extends State<ScreenHome> {
  int _selectedIndex = 0;

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _hospitalName = 'Admin';

  final List<Widget> _pages = [
    const HomeContent(searchQuery: ''),
    const ScreenListDr(fromNav: true),
    const ScreenNotific(),
    const ScreenMyAppointments(),
    const ScreenProfile(),
  ];

  @override
  void initState() {
    super.initState();

    _loadHospitalName();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  Future<void> _loadHospitalName() async {
    final admin = await getCurrentAdmin();

    if (admin != null && mounted) {
      setState(() => _hospitalName = admin.hospitalName);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;

      if (index != 0) {
        _searchController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      // ================= APP BAR =================

      appBar: _selectedIndex == 0
          ? PreferredSize(
              preferredSize: Size.fromHeight(145.h),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1976D2),
                      Color(0xFF42A5F5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 12.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TOP ROW

                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (ctx) =>
                                        const ScreenProfile(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.all(10.r),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.business,
                                  color: Colors.white,
                                  size: 22.sp,
                                ),
                              ),
                            ),

                            SizedBox(width: 12.w),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome Back',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.sp,
                                    ),
                                  ),

                                  SizedBox(height: 2.h),

                                  Text(
                                    _hospitalName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Container(
                              decoration: BoxDecoration(
                                color:
                                    Colors.white.withOpacity(0.18),
                                borderRadius:
                                    BorderRadius.circular(14.r),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (ctx) =>
                                          const ScreenAnalytics(),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.analytics_outlined,
                                  color: Colors.white,
                                  size: 24.sp,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 24.h),

                        // SEARCH BAR

                        Container(
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(18.r),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.black.withOpacity(0.08),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: const Color(0xFF1A1A2E),
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,

                              hintText:
                                  'Search doctors or departments...',

                              hintStyle: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 13.sp,
                              ),

                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey[400],
                                size: 22.sp,
                              ),

                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                      },
                                      icon: Icon(
                                        Icons.close,
                                        color: Colors.grey[400],
                                        size: 20.sp,
                                      ),
                                    )
                                  : null,

                              contentPadding:
                                  EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,

      //  BODY 

      body: _selectedIndex == 0
    ? LayoutBuilder(
        builder: (context, constraints) => SizedBox(
          height: constraints.maxHeight,
          child: HomeContent(searchQuery: _searchQuery),
        ),
      )
    : _pages[_selectedIndex],


      //  BOTTOM NAV 

      bottomNavigationBar: Container(
        margin: EdgeInsets.only(
          left: 14.w,
          right: 14.w,
          bottom: 12.h,
        ),
        padding: EdgeInsets.symmetric(vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,

          selectedItemColor: const Color(0xFF2196F3),
          unselectedItemColor: Colors.grey[400],

          selectedLabelStyle: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),

          unselectedLabelStyle: TextStyle(
            fontSize: 10.sp,
          ),

          iconSize: 23.sp,

          items: [
            BottomNavigationBarItem(
              icon: _buildNavIcon(
                Icons.home_outlined,
                false,
              ),
              activeIcon: _buildNavIcon(
                Icons.home,
                true,
              ),
              label: 'Home',
            ),

            BottomNavigationBarItem(
              icon: _buildNavIcon(
                Icons.people_outline,
                false,
              ),
              activeIcon: _buildNavIcon(
                Icons.people,
                true,
              ),
              label: 'Doctors',
            ),

            BottomNavigationBarItem(
              icon: _buildNavIcon(
                Icons.notifications_outlined,
                false,
              ),
              activeIcon: _buildNavIcon(
                Icons.notifications,
                true,
              ),
              label: 'Alerts',
            ),

            BottomNavigationBarItem(
              icon: _buildNavIcon(
                Icons.calendar_month_outlined,
                false,
              ),
              activeIcon: _buildNavIcon(
                Icons.calendar_month,
                true,
              ),
              label: 'Appointments',
            ),

            BottomNavigationBarItem(
              icon: _buildNavIcon(
                Icons.person_outline,
                false,
              ),
              activeIcon: _buildNavIcon(
                Icons.person,
                true,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
  

  Widget _buildNavIcon(IconData icon, bool isSelected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),

        SizedBox(height: 3.h),

        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 4.h,
          width: isSelected ? 18.w : 0,
          decoration: BoxDecoration(
            color: const Color(0xFF2196F3),
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
      ],
    );
  }
}