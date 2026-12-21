import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:opsifi_flutter/controller/attendance/face_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/view/page/main/attendance/sequential_face_capture_screen.dart';

class NewScreen extends StatelessWidget {
  const NewScreen({super.key});

  // ── date helpers ────────────────────────────────────────────────────────────
  static String _fmtDate(DateTime d) {
    const months = [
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
      'December'
    ];
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<FaceController>()
        ? Get.find<FaceController>()
        : Get.put(FaceController());

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F4),
      // ── Drawer ─────────────────────────────────────────────────────────────
      drawer: _CheckInDrawer(
        controller: controller,
        onEditFaceTap: () {
          Navigator.of(context).pop(); // close drawer
          _showAddFaceSheet(context, controller);
        },
        onMonthlyAttendanceTap: () {
          Navigator.of(context).pop(); // close drawer
          Get.toNamed(AppRoutes.monthlyAttendanceScreen);
        },
        onReportsTap: () {
          Navigator.of(context).pop(); // close drawer
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.bar_chart_rounded,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Attendance Reports',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Coming Soon!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF7e61ca),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'We\'re working on detailed attendance reports. Stay tuned!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment(0.707, -0.707),
                          end: Alignment(-0.707, 0.707),
                          colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => Navigator.of(context).pop(),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 13),
                            child: Text(
                              'Got it',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF7F4),
        elevation: 0,
        centerTitle: true,
        // hamburger opens drawer automatically via Scaffold
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF475569)),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text(
          'Check-In',
          style: TextStyle(
            color: Color(0xFF475569),
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: -0.4,
          ),
        ),
      ),
      body: Obx(() {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Inline sync banner (shown while loading / syncing from server)
              if (controller.isLoading.value) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF7e61ca),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Sync Face Scan',
                          style: const TextStyle(
                              color: Color(0xFF5B21B6),
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              // Compact face scan status chip
              _FaceScanStatusChip(controller: controller),
              const SizedBox(height: 14),
              // Big landing hero card
              _LandingHeroCard(controller: controller),
              const SizedBox(height: 24),

              // Main action buttons — only show when ALL loading is done
              if (controller.isLoading.value ||
                  controller.isCheckingAttendance.value) ...[
                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF7e61ca),
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Please wait…',
                        style: TextStyle(
                          color: Color(0xFF5B21B6),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (controller.hasEmbedding.value) ...[
                Row(
                  children: [
                    Expanded(
                      child: _ActionBox(
                        label: 'Scan to\nCheck-in',
                        icon: Icons.face_retouching_natural,
                        colors: const [Color(0xFFD946EF), Color(0xFFEC4899)],
                        onTap: () => Get.toNamed(AppRoutes.faceScannerScreen),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _ActionBox(
                        label: 'Scan to\nCheck-out',
                        icon: Icons.logout_rounded,
                        colors: const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        onTap: () => Get.toNamed(AppRoutes.faceScannerScreen),
                      ),
                    ),
                  ],
                ),
              ] else if (!controller.isLoading.value &&
                  !controller.isCheckingAttendance.value) ...[
                _GradientButton(
                  label: 'Set Up Face Recognition',
                  icon: Icons.add_a_photo_outlined,
                  onTap: () => _showAddFaceSheet(context, controller),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  void _showAddFaceSheet(BuildContext context, FaceController controller) {
    // Only clear if this is a new setup, not an edit
    if (controller.serverImageUrls.isEmpty) {
      controller.capturedImages.clear();
    } else {
      // For editing, ensure server URLs are fresh
      controller.checkEmbeddingStatus();
    }
    controller.errorMessage.value = null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddFaceSheet(controller: controller),
    );
  }
}

// ── Check-In Drawer ───────────────────────────────────────────────────────────

class _CheckInDrawer extends StatelessWidget {
  final FaceController controller;
  final VoidCallback onEditFaceTap;
  final VoidCallback onMonthlyAttendanceTap;
  final VoidCallback onReportsTap;

  const _CheckInDrawer({
    required this.controller,
    required this.onEditFaceTap,
    required this.onMonthlyAttendanceTap,
    required this.onReportsTap,
  });

  static String _fmtDate(DateTime d) {
    const months = [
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
      'December'
    ];
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF7e61ca), Color(0xFFEC4899)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.5), width: 2),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // User name
                  Text(
                    Globals.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Today's date
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: Colors.white70, size: 13),
                      const SizedBox(width: 5),
                      Text(
                        _fmtDate(now),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Attendance badge
                  Obx(() {
                    final marked = controller.isTodayAttendanceMarked.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: marked
                            ? const Color(0xFF48BB78).withOpacity(0.25)
                            : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: marked
                              ? const Color(0xFF48BB78).withOpacity(0.6)
                              : Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            marked
                                ? Icons.check_circle_rounded
                                : Icons.schedule_rounded,
                            size: 13,
                            color: marked
                                ? const Color(0xFF9AE6B4)
                                : Colors.white70,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            marked ? 'Attendance Marked' : 'Not Marked Today',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: marked
                                  ? const Color(0xFF9AE6B4)
                                  : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Menu items ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Edit Face Scan
                  Obx(() {
                    final hasEmbedding = controller.hasEmbedding.value;
                    return _DrawerTile(
                      icon: hasEmbedding
                          ? Icons.edit_outlined
                          : Icons.add_a_photo_outlined,
                      label:
                          hasEmbedding ? 'Edit Face Scan' : 'Set Up Face Scan',
                      subtitle: hasEmbedding
                          ? 'Update your registered face photos'
                          : 'Add your face to enable check-in',
                      accentColor: const Color(0xFF7e61ca),
                      onTap: onEditFaceTap,
                    );
                  }),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  // Monthly Attendance
                  _DrawerTile(
                    icon: Icons.calendar_month_rounded,
                    label: 'My Monthly Attendance',
                    subtitle: 'View your monthly attendance calendar',
                    accentColor: const Color(0xFF0EA5E9),
                    onTap: onMonthlyAttendanceTap,
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  // Attendance Reports
                  _DrawerTile(
                    icon: Icons.bar_chart_rounded,
                    label: 'Attendance Reports',
                    subtitle: 'View your attendance history',
                    accentColor: const Color(0xFFEC4899),
                    onTap: onReportsTap,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEC4899).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Soon',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFEC4899),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ── Drawer tile ───────────────────────────────────────────────────────────────

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;
  final Widget? trailing;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: accentColor, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ] else
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: Color(0xFFCBD5E0)),
          ],
        ),
      ),
    );
  }
}

// ── Action Box (icon above label, used in row) ──────────────────────────────────

class _ActionBox extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final List<Color> colors;

  const _ActionBox({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.first.withOpacity(0.28),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Gradient button (matches login screen CTA) ────────────────────────────────

class _GradientButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final List<Color>? colors;

  const _GradientButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final gradientColors =
        colors ?? const [Color(0xFFD946EF), Color(0xFFEC4899)];
    return Container(
      height: 52,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.707, -0.707),
          end: const Alignment(-0.707, 0.707),
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Outline secondary button ──────────────────────────────────────────────────

class _OutlineButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _OutlineButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: const Color(0xFF7e61ca)),
      label: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF7e61ca),
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: const BorderSide(color: Color(0xFF7e61ca), width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// ── Face Scan Status Chip (compact) ─────────────────────────────────────────

class _FaceScanStatusChip extends StatelessWidget {
  final FaceController controller;
  const _FaceScanStatusChip({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ready = controller.hasEmbedding.value;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: ready
                    ? const LinearGradient(
                        colors: [Color(0xFF43E97B), Color(0xFF38F9D7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                ready ? Icons.verified_user_rounded : Icons.face_outlined,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ready ? 'Face Scan Added' : 'Face Scan Not Added',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ready
                          ? const Color(0xFF22543D)
                          : const Color(0xFF702459),
                    ),
                  ),
                  Text(
                    ready ? 'Ready for check-in' : 'Set up to enable check-in',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color:
                    ready ? const Color(0xFF48BB78) : const Color(0xFFFC8181),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (ready
                            ? const Color(0xFF48BB78)
                            : const Color(0xFFFC8181))
                        .withOpacity(0.5),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ── Landing Hero Card (big) ───────────────────────────────────────────────────

class _LandingHeroCard extends StatelessWidget {
  final FaceController controller;
  const _LandingHeroCard({required this.controller});

  static String _fmtFull(DateTime d) {
    const months = [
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
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Obx(() {
      final attendanceMarked = controller.isTodayAttendanceMarked.value;
      final isCheckingAttendance = controller.isCheckingAttendance.value;

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF7e61ca), Color(0xFFEC4899)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7e61ca).withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date (big)
            Text(
              _fmtFull(now),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              color: Colors.white.withOpacity(0.2),
            ),
            const SizedBox(height: 14),
            // Attendance status (flat, no box)
            Row(
              children: [
                Icon(
                  attendanceMarked
                      ? Icons.check_circle_rounded
                      : Icons.schedule_rounded,
                  color: attendanceMarked
                      ? const Color(0xFF9AE6B4)
                      : Colors.white70,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's Attendance",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        attendanceMarked
                            ? 'Attendance Marked ✓'
                            : 'Not Marked Yet',
                        style: TextStyle(
                          color: attendanceMarked
                              ? const Color(0xFF9AE6B4)
                              : Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isCheckingAttendance)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white70,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

// ── Add Face Bottom Sheet ─────────────────────────────────────────────────────

class _AddFaceSheet extends StatelessWidget {
  final FaceController controller;
  const _AddFaceSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Obx(() => Text(
                    controller.serverImageUrls.isNotEmpty
                        ? 'Update Face Scan'
                        : 'Add Face Scan',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A202C),
                      letterSpacing: -0.4,
                    ),
                  )),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Capture 3 clear photos: front, left, and right profile.',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(() => ListView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      // Server images info banner
                      if (controller.serverImageUrls.isNotEmpty &&
                          controller.capturedImages.isEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FFF4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF9AE6B4)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.cloud_done_outlined,
                                  color: Color(0xFF38A169), size: 16),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Photos already uploaded. Capture 3 new photos to update them.',
                                  style: TextStyle(
                                      color: Color(0xFF276749), fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Image preview row
                      _ImageCaptureRow(controller: controller),
                      const SizedBox(height: 16),

                      // ── Buttons below image row ────────────────────────────
                      Obx(() {
                        final hasServerImages =
                            controller.serverImageUrls.isNotEmpty;
                        final hasLocalImages = controller.capturedImages
                            .any((f) => f.path.isNotEmpty);
                        final hasAny = hasServerImages || hasLocalImages;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // When images exist: show Remove All only
                            if (hasAny) ...[
                              OutlinedButton.icon(
                                onPressed: controller.isProcessing.value
                                    ? null
                                    : () {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            title: const Text(
                                              'Remove All Photos',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 16),
                                            ),
                                            content: const Text(
                                              'This will remove all saved face photos. You will need to add new photos to use face check-in.',
                                              style: TextStyle(fontSize: 13),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                  controller.removeAllImages();
                                                },
                                                child: const Text(
                                                  'Remove All',
                                                  style: TextStyle(
                                                      color: Color(0xFFE53E3E),
                                                      fontWeight:
                                                          FontWeight.w700),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: Color(0xFFE53E3E), size: 18),
                                label: const Text(
                                  'Remove All Photos',
                                  style: TextStyle(
                                    color: Color(0xFFE53E3E),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  side: const BorderSide(
                                      color: Color(0xFFE53E3E), width: 1.5),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ],

                            // When no images: show Add / Select button
                            if (!hasAny) ...[
                              OutlinedButton.icon(
                                onPressed: controller.isProcessing.value
                                    ? null
                                    : () async {
                                        final result =
                                            await Navigator.of(context)
                                                .push<List<File>>(
                                          MaterialPageRoute(
                                            fullscreenDialog: true,
                                            builder: (_) =>
                                                const SequentialFaceCaptureScreen(),
                                          ),
                                        );
                                        if (result != null &&
                                            result.length == 3) {
                                          controller
                                              .setAllCapturedImages(result);
                                        }
                                      },
                                icon: const Icon(Icons.camera_alt_outlined,
                                    size: 18, color: Color(0xFF7e61ca)),
                                label: const Text(
                                  'Add Photos',
                                  style: TextStyle(
                                    color: Color(0xFF7e61ca),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  side: const BorderSide(
                                      color: Color(0xFF7e61ca), width: 1.5),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ],
                          ],
                        );
                      }),

                      const SizedBox(height: 16),

                      // Error
                      if (controller.errorMessage.value != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF5F5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFEB2B2)),
                          ),
                          child: Text(
                            controller.errorMessage.value!,
                            style: const TextStyle(
                                color: Color(0xFFE53E3E), fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Processing indicator
                      if (controller.isProcessing.value) ...[
                        const LinearProgressIndicator(
                          color: Color(0xFF7e61ca),
                          backgroundColor: Color(0xFFE9D8FD),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.processingStatus.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Color(0xFF64748B), fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                      ],

                      Obx(() {
                        final validImages = controller.capturedImages
                            .where((img) => img.path.isNotEmpty)
                            .length;
                        final isReadyToSave =
                            validImages == FaceController.requiredImages;

                        // Only show the save/update button when all 3 new
                        // local images are captured — no grey placeholder
                        if (!isReadyToSave) return const SizedBox.shrink();

                        final hadServerImages =
                            controller.serverImageUrls.isNotEmpty;
                        return Container(
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment(0.707, -0.707),
                              end: Alignment(-0.707, 0.707),
                              colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFFD946EF).withOpacity(0.25),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: controller.isProcessing.value
                                  ? null
                                  : () async {
                                      final success = await controller
                                          .processAndSaveEmbeddings();
                                      if (success && context.mounted) {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Face data saved successfully!'),
                                            backgroundColor: Color(0xFF38A169),
                                          ),
                                        );
                                      }
                                    },
                              child: Center(
                                child: controller.isProcessing.value
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        hadServerImages
                                            ? 'Update Face Scan'
                                            : 'Save Face Scan',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Image Capture Row ─────────────────────────────────────────────────────────

class _ImageCaptureRow extends StatelessWidget {
  final FaceController controller;
  const _ImageCaptureRow({required this.controller});

  static const _labels = ['Front', 'Left', 'Right'];
  static const _icons = [
    Icons.face_outlined,
    Icons.face_retouching_natural,
    Icons.face_2_outlined,
  ];
  static const _descriptions = [
    'Tap to capture front view',
    'Tap to capture left profile',
    'Tap to capture right profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Row(
        children: List.generate(FaceController.requiredImages, (i) {
          final hasLocalImage = i < controller.capturedImages.length &&
              controller.capturedImages[i].path.isNotEmpty;
          final serverUrl = (i < controller.serverImageUrls.length &&
                  controller.serverImageUrls[i].isNotEmpty)
              ? controller.serverImageUrls[i]
              : null;
          final hasAnyImage = hasLocalImage || serverUrl != null;

          ImageProvider? imageProvider;
          if (hasLocalImage) {
            imageProvider = FileImage(controller.capturedImages[i]);
          } else if (serverUrl != null) {
            imageProvider = CachedNetworkImageProvider(serverUrl);
          }

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < 2 ? 10.0 : 0),
              child: Column(
                children: [
                  GestureDetector(
                    // Tapping an empty box opens sequential capture;
                    // filled boxes use the X button to remove
                    onTap: hasAnyImage ||
                            controller.isProcessing.value ||
                            controller.isCapturingImage[i]
                        ? null
                        : () async {
                            final result =
                                await Navigator.of(context).push<List<File>>(
                              MaterialPageRoute(
                                fullscreenDialog: true,
                                builder: (_) =>
                                    const SequentialFaceCaptureScreen(),
                              ),
                            );
                            if (result != null && result.length == 3) {
                              controller.setAllCapturedImages(result);
                            }
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 96,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: hasAnyImage
                              ? const Color(0xFF7e61ca)
                              : controller.isProcessing.value ||
                                      controller.isCapturingImage[i]
                                  ? const Color(0xFFCBD5E0)
                                  : const Color(0xFF7e61ca).withOpacity(0.3),
                          width: hasAnyImage ? 2 : 1.5,
                        ),
                        image: imageProvider != null
                            ? DecorationImage(
                                image: imageProvider,
                                fit: BoxFit.cover,
                              )
                            : null,
                        color: hasAnyImage
                            ? null
                            : controller.isProcessing.value ||
                                    controller.isCapturingImage[i]
                                ? const Color(0xFFF5F5F5)
                                : const Color(0xFFF8F8FF),
                      ),
                      child: hasAnyImage
                          ? Stack(
                              children: [
                                // Server image indicator (subtle cloud badge)
                                if (!hasLocalImage && serverUrl != null)
                                  Positioned(
                                    bottom: 4,
                                    left: 4,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.cloud,
                                        color: Colors.white,
                                        size: 10,
                                      ),
                                    ),
                                  ),
                                // Loading overlay for this position
                                if (controller.isCapturingImage[i])
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            'Processing...',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            )
                          : controller.isCapturingImage[i]
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF7e61ca),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Processing...',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: const Color(0xFF7e61ca),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _icons[i],
                                        color: controller.isProcessing.value ||
                                                controller.isCapturingImage[i]
                                            ? const Color(0xFFCBD5E0)
                                            : const Color(0xFF7e61ca)
                                                .withOpacity(0.6),
                                        size: 32,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _descriptions[i],
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: controller
                                                      .isProcessing.value ||
                                                  controller.isCapturingImage[i]
                                              ? const Color(0xFFCBD5E0)
                                              : const Color(0xFF7e61ca)
                                                  .withOpacity(0.8),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _labels[i],
                    style: TextStyle(
                      fontSize: 12,
                      color: hasAnyImage
                          ? const Color(0xFF7e61ca)
                          : const Color(0xFF718096),
                      fontWeight:
                          hasAnyImage ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      );
    });
  }

  void _showImagePickerOptions(
      BuildContext context, FaceController controller, int position) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    'Capture ${_labels[position]} Photo',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose how you want to capture your ${_labels[position].toLowerCase()} profile photo',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Options
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _PickerOptionTile(
                    icon: Icons.camera_alt_outlined,
                    title: 'Camera',
                    subtitle: 'Take a new photo',
                    color: const Color(0xFF7e61ca),
                    onTap: () async {
                      Navigator.pop(context);
                      await controller.pickImageForPosition(
                          position, ImageSource.camera);
                    },
                  ),
                  const SizedBox(height: 12),
                  _PickerOptionTile(
                    icon: Icons.photo_library_outlined,
                    title: 'Gallery',
                    subtitle: 'Choose from gallery',
                    color: const Color(0xFF475569),
                    onTap: () async {
                      Navigator.pop(context);
                      await controller.pickImageForPosition(
                          position, ImageSource.gallery);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _PickerOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _PickerOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: color.withOpacity(0.6),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sheet action button ───────────────────────────────────────────────────────

class _SheetActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _SheetActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: enabled ? color.withOpacity(0.07) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled ? color.withOpacity(0.35) : Colors.grey.shade200,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: enabled ? color : Colors.grey, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: enabled ? color : Colors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
