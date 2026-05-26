import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mediconnect/database/functions/db_appointmentfunctions.dart';
import 'package:mediconnect/database/models/appointment_model.dart';

class ScreenAnalytics extends StatefulWidget {
  const ScreenAnalytics({super.key});

  @override
  State<ScreenAnalytics> createState() => _ScreenAnalyticsState();
}

class _ScreenAnalyticsState extends State<ScreenAnalytics> {
  int _touchedIndex = -1;

  // Get appointment count per department
  Map<String, int> _getDepartmentCounts(List<AppointmentModel> appointments) {
    final Map<String, int> counts = {};
    for (final a in appointments) {
      counts[a.doctorDepartment] = (counts[a.doctorDepartment] ?? 0) + 1;
    }
    return counts;
  }

  // Get top doctor by most appointments
  String _getTopDoctor(List<AppointmentModel> appointments) {
    if (appointments.isEmpty) return 'N/A';
    final Map<String, int> counts = {};
    for (final a in appointments) {
      counts[a.doctorName] = (counts[a.doctorName] ?? 0) + 1;
    }
    return counts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  // Get appointments per month for last 3 months
 Map<String, int> _getMonthlyAppointments(
    List<AppointmentModel> appointments) {
  final Map<String, int> monthly = {};
  final now = DateTime.now();

  // Initialize last 3 months with 0
  for (int i = 2; i >= 0; i--) {
    final month = DateTime(now.year, now.month - i, 1);
    final monthName = _monthName(month.month);
    monthly[monthName] = 0;
  }

  const monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  for (final a in appointments) {
    try {
      // New format: "06 May 2026"
      final parts = a.appointmentDate.split(' ');
      if (parts.length == 3) {
        final month = monthNames.indexOf(parts[1]) + 1;
        final year = int.parse(parts[2]);
        final monthDateTime = DateTime(year, month, 1);

        for (int i = 2; i >= 0; i--) {
          final targetMonth = DateTime(now.year, now.month - i, 1);
          if (monthDateTime.month == targetMonth.month &&
              monthDateTime.year == targetMonth.year) {
            final monthName = _monthName(month);
            monthly[monthName] = (monthly[monthName] ?? 0) + 1;
          }
        }
      }
    } catch (_) {}
  }

  return monthly;
}
  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  // Colors for pie chart sections
  final List<Color> _pieColors = [
    Colors.blue,
    Colors.purple,
    Colors.amber,
    Colors.green,
    Colors.red,
    Colors.cyan,
    Colors.orange,
    Colors.pink,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Analytics',
          style: TextStyle(color: Colors.white, fontSize: 18.sp),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ValueListenableBuilder<List<AppointmentModel>>(
        valueListenable: appointmentNotifier,
        builder: (context, appointments, _) {
          final deptCounts = _getDepartmentCounts(appointments);
          final topDoctor = _getTopDoctor(appointments);
          final monthlyData = _getMonthlyAppointments(appointments);

          return ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              // Summary cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Total Appointments',
                      value: '${appointments.length}',
                      color: Colors.cyan,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildSummaryCard(
                      label: 'Top Doctor',
                      value: topDoctor,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24.h),

              // Pie chart
              Text(
                'Appointments by Department',
                style: TextStyle(
                    fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16.h),

              appointments.isEmpty
                  ? _buildEmptyChart('No appointment data yet')
                  : Column(
                      children: [
                        SizedBox(
                          height: 220.h,
                          child: PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback:
                                    (FlTouchEvent event, pieTouchResponse) {
                                  setState(() {
                                    if (!event
                                            .isInterestedForInteractions ||
                                        pieTouchResponse == null ||
                                        pieTouchResponse.touchedSection ==
                                            null) {
                                      _touchedIndex = -1;
                                      return;
                                    }
                                    _touchedIndex = pieTouchResponse
                                        .touchedSection!
                                        .touchedSectionIndex;
                                  });
                                },
                              ),
                              sections: _buildPieSections(deptCounts,
                                  appointments.length),
                              centerSpaceRadius: 40.r,
                              sectionsSpace: 2,
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        // Legend
                        Wrap(
                          spacing: 12.w,
                          runSpacing: 8.h,
                          children: deptCounts.keys
                              .toList()
                              .asMap()
                              .entries
                              .map((entry) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12.w,
                                  height: 12.h,
                                  decoration: BoxDecoration(
                                    color: _pieColors[
                                        entry.key % _pieColors.length],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Text(entry.value,
                                    style: TextStyle(fontSize: 12.sp)),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),

              SizedBox(height: 24.h),

              // Bar chart
              Text(
                'Appointments Over Time',
                style: TextStyle(
                    fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16.h),

              appointments.isEmpty
                  ? _buildEmptyChart('No appointment data yet')
                  : SizedBox(
                      height: 220.h,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (monthlyData.values.isEmpty
                                      ? 5
                                      : monthlyData.values.reduce(
                                              (a, b) => a > b ? a : b) +
                                          2)
                              .toDouble(),
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28.w,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: TextStyle(fontSize: 11.sp),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final months =
                                      monthlyData.keys.toList();
                                  if (value.toInt() < months.length) {
                                    return Text(
                                      months[value.toInt()],
                                      style: TextStyle(fontSize: 11.sp),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false)),
                          ),
                          gridData: FlGridData(
                            show: true,
                            horizontalInterval: 1,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: Colors.grey.withOpacity(0.2),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: monthlyData.values
                              .toList()
                              .asMap()
                              .entries
                              .map(
                                (entry) => BarChartGroupData(
                                  x: entry.key,
                                  barRods: [
                                    BarChartRodData(
                                      toY: entry.value.toDouble(),
                                      color: Colors.blue,
                                      width: 22.w,
                                      borderRadius:
                                          BorderRadius.circular(4.r),
                                    ),
                                  ],
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),

              SizedBox(height: 24.h),

              // Status breakdown
              Text(
                'Status Breakdown',
                style: TextStyle(
                    fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: _buildStatusCard(
                      label: 'Upcoming',
                      count: appointments
                          .where((a) => a.status == 'Upcoming')
                          .length,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildStatusCard(
                      label: 'Completed',
                      count: appointments
                          .where((a) => a.status == 'Completed')
                          .length,
                      color: Colors.green,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildStatusCard(
                      label: 'Cancelled',
                      count: appointments
                          .where((a) => a.status == 'Cancelled')
                          .length,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20.h),
            ],
          );
        },
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(
      Map<String, int> deptCounts, int total) {
    final entries = deptCounts.entries.toList();
    return entries.asMap().entries.map((entry) {
      final index = entry.key;
      final dept = entry.value;
      final isTouched = index == _touchedIndex;
      final percentage = total > 0 ? (dept.value / total * 100) : 0;

      return PieChartSectionData(
        color: _pieColors[index % _pieColors.length],
        value: dept.value.toDouble(),
        title: '${percentage.toStringAsFixed(0)}%\n${dept.key}',
        radius: isTouched ? 70.r : 60.r,
        titleStyle: TextStyle(
          fontSize: isTouched ? 13.sp : 11.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
                fontSize: 13.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard({
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChart(String message) {
    return Container(
      height: 150.h,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[500]),
        ),
      ),
    );
  }
}