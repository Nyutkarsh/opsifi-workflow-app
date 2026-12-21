import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/global.dart';

class MonthlyAttendanceScreen extends StatefulWidget {
  const MonthlyAttendanceScreen({super.key});

  @override
  State<MonthlyAttendanceScreen> createState() =>
      _MonthlyAttendanceScreenState();
}

class _MonthlyAttendanceScreenState extends State<MonthlyAttendanceScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _dailyData = {};
  int _presentDays = 0;
  int _absentDays = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  String get _dateParam {
    final d = _selectedMonth;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-01';
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final userId = Globals.userId;
      final url =
          '${EndPoints.mainUrl}/api/checkIn/attendance/monthly-summary/$userId?date=$_dateParam';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${Globals.token}',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _dailyData = (decoded['dailyData'] as Map<String, dynamic>?) ?? {};
          _presentDays = decoded['presentDays'] as int? ?? 0;
          _absentDays = decoded['absentDays'] as int? ?? 0;
        });
      } else {
        setState(() => _error = 'Failed to load data (${response.statusCode})');
      }
    } catch (e) {
      setState(() => _error = 'Network error. Please try again.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  int get _holidayCount =>
      _dailyData.values.where((v) => (v as Map)['holiday'] == true).length;

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }

  void _changeMonth(int delta) {
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    final now = DateTime.now();
    // Prevent navigating to future months
    if (next.year > now.year ||
        (next.year == now.year && next.month > now.month)) return;
    setState(() => _selectedMonth = next);
    _fetchData();
  }

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1F5F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF475569), size: 20),
          onPressed: () => Get.back(),
        ),
        centerTitle: true,
        title: const Text(
          'My Monthly Attendance',
          style: TextStyle(
            color: Color(0xFF1A202C),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF7e61ca)))
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline,
                                color: Color(0xFFFC8181), size: 48),
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: const TextStyle(color: Color(0xFF64748B)),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _fetchData,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF7e61ca),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Retry',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        child: Column(
                          children: [
                            _buildSummarySection(),
                            const SizedBox(height: 16),
                            _buildCalendar(),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      color: const Color(0xFFF1F5F9),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded,
                color: Color(0xFF475569), size: 28),
            onPressed: () => _changeMonth(-1),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2)),
              ],
            ),
            child: Text(
              '${_monthNames[_selectedMonth.month - 1]}, ${_selectedMonth.year}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A202C),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.chevron_right_rounded,
                color: _isCurrentMonth
                    ? const Color(0xFFCBD5E0)
                    : const Color(0xFF475569),
                size: 28),
            onPressed: _isCurrentMonth ? null : () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // User row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7e61ca), Color(0xFFEC4899)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  Globals.userName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Summary cards
          Row(
            children: [
              _SummaryCard(
                label: 'Present days',
                count: _presentDays,
                color: const Color(0xFF38A169),
                bgColor: const Color(0xFFF0FFF4),
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(width: 10),
              _SummaryCard(
                label: 'Absent days',
                count: _absentDays,
                color: const Color(0xFFE53E3E),
                bgColor: const Color(0xFFFFF5F5),
                icon: Icons.cancel_outlined,
              ),
              const SizedBox(width: 10),
              _SummaryCard(
                label: 'Holidays',
                count: _holidayCount,
                color: const Color(0xFFD97706),
                bgColor: const Color(0xFFFFFBEB),
                icon: Icons.celebration_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    // weekday: Mon=1..Sun=7
    final firstWeekday = DateTime(year, month, 1).weekday;

    // Build flat list of cells (null = empty padding slot)
    final cells = <int?>[...List<int?>.filled(firstWeekday - 1, null)];
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(d);
    }
    // Pad to full rows
    while (cells.length % 7 != 0) cells.add(null);

    const colHeaders = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance Calendar',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 16),
          // Header row
          Row(
            children: colHeaders
                .map(
                  (h) => Expanded(
                    child: Center(
                      child: Text(
                        h,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          // Day grid
          ...List.generate(cells.length ~/ 7, (rowIdx) {
            final rowCells = cells.sublist(rowIdx * 7, rowIdx * 7 + 7);
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: rowCells.map((day) {
                  if (day == null) return const Expanded(child: SizedBox());
                  final key =
                      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
                  final data = _dailyData[key] as Map<String, dynamic>?;
                  final status = data?['checkInStatus'] as String? ?? '';
                  final holidayName = data?['holidayName'] as String? ?? '';
                  return Expanded(
                      child: _CalendarCell(
                          day: day, status: status, holidayName: holidayName));
                }).toList(),
              ),
            );
          }),
          const SizedBox(height: 16),
          // Legend
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: const [
        _LegendItem(color: Color(0xFF38A169), label: 'Present', isLine: true),
        _LegendItem(color: Color(0xFFE53E3E), label: 'Absent', isLine: true),
        _LegendItem(color: Color(0xFFCBD5E0), label: 'Weekend'),
        _LegendItem(color: Color(0xFFFEF08A), label: 'Holiday'),
      ],
    );
  }
}

// ── Summary Card ──────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bgColor;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.bgColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Icon(icon, color: Colors.white, size: 14),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Calendar Cell ─────────────────────────────────────────────────────────────

class _CalendarCell extends StatelessWidget {
  final int day;
  final String status;
  final String holidayName;

  const _CalendarCell(
      {required this.day, required this.status, this.holidayName = ''});

  @override
  Widget build(BuildContext context) {
    Color? bgColor;
    Color? lineColor;

    switch (status) {
      case 'PRESENT':
        lineColor = const Color(0xFF38A169);
        break;
      case 'ABSENT':
        lineColor = const Color(0xFFE53E3E);
        break;
      case 'WEEKEND':
        bgColor = const Color(0xFFCBD5E0);
        break;
      case 'HOLIDAY':
        bgColor = const Color(0xFFFEF08A);
        break;
    }

    final textColor = bgColor != null
        ? const Color(0xFF475569)
        : lineColor != null
            ? const Color(0xFF1A202C)
            : const Color(0xFF94A3B8);

    final isHoliday = status == 'HOLIDAY';

    return GestureDetector(
      onTap: isHoliday && holidayName.isNotEmpty
          ? () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  backgroundColor: Colors.white,
                  contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEF08A),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.celebration_rounded,
                            color: Color(0xFFB45309), size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        holidayName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A202C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Public Holiday',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK',
                          style: TextStyle(color: Color(0xFF6366F1))),
                    ),
                  ],
                ),
              )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              if (lineColor != null) ...[
                const SizedBox(height: 4),
                Container(
                  height: 3,
                  width: 22,
                  decoration: BoxDecoration(
                    color: lineColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Legend Item ───────────────────────────────────────────────────────────────

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isLine;

  const _LegendItem({
    required this.color,
    required this.label,
    this.isLine = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        isLine
            ? Container(
                width: 22,
                height: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.black12),
                ),
              ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
