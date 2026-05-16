// Acts as the main dashboard and entry point for the teacher's interface.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_colors.dart';
import '../home/widgets/dashboard_tile.dart';
import 'pages/teacher_classes_page.dart';
import 'pages/teacher_students_page.dart';
import 'pages/teacher_attendance_page.dart';
import 'pages/teacher_grades_page.dart';
import 'pages/teacher_documents_page.dart';
import 'pages/teacher_deliberation_page.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  void _showNotificationsPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceBg(context),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("settings.notifications".tr(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
                    IconButton(icon: Icon(Icons.close, color: AppColors.mutedText(context)), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              Divider(height: 1, color: AppColors.borderColor(context)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.notifications_off_outlined, size: 48, color: AppColors.mutedText(context)),
                      const SizedBox(height: 16),
                      Text("teacher.noNotifications".tr(), style: TextStyle(color: AppColors.mutedText(context))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [

              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 40),
                    Text(
                      "teacher.dashboardTitle".tr(),
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.headerText(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        letterSpacing: 1.2,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_none_rounded),
                      onPressed: () => _showNotificationsPanel(context),
                      color: AppColors.headerText(context),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),

                      _buildWelcomeCard(context),
                      const SizedBox(height: 30),

                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 15,
                        crossAxisSpacing: 15,
                        childAspectRatio: 1.3,
                        children: [
                          DashboardTile(title: "teacher.myClasses".tr(), icon: Icons.class_rounded, color: AppColors.accentBlue, page: const TeacherClassesPage()),
                          DashboardTile(title: "teacher.myStudents".tr(), icon: Icons.people_alt_rounded, color: AppColors.tileOrange, page: const TeacherStudentsPage()),
                          DashboardTile(title: "home.absences".tr(), icon: Icons.how_to_reg_rounded, color: AppColors.tileGreen, page: const TeacherAttendancePage()),
                          DashboardTile(title: "teacher.aiDeliberation".tr(), icon: Icons.auto_awesome_rounded, color: AppColors.tileOrange, page: const TeacherDeliberationPage()),
                          DashboardTile(title: "teacher.memos".tr(), icon: Icons.edit_document, color: AppColors.tileRed, page: const TeacherGradesPage()),
                          DashboardTile(title: "home.documents".tr(), icon: Icons.folder_rounded, color: Colors.blueGrey, page: const TeacherDocumentsPage()),
                        ],
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? AppColors.darkSurface : AppColors.navy;
    final shadow = isDark
        ? Colors.black.withValues(alpha: 0.4)
        : AppColors.navy.withValues(alpha: 0.2);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(28),
        border: isDark ? Border.all(color: AppColors.darkDivider, width: 1) : null,
        boxShadow: [BoxShadow(color: shadow, blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "teacher.welcome".tr(),
                style: const TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              const Icon(Icons.school_rounded, color: Colors.white54, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "teacher.welcomeDesc".tr(),
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, height: 1.2),
            maxLines: 2,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.accentBlue, size: 15),
                const SizedBox(width: 6),
                Text(
                  "teacher.readyForToday".tr(),
                  style: const TextStyle(color: AppColors.accentBlue, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
