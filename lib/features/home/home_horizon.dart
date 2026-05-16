// Acts as the main dashboard for students, presenting quick actions and overview widgets.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_colors.dart';
import 'pages/digital_badge_page.dart';
import 'pages/dashboard_pages.dart';
import 'widgets/dashboard_tile.dart';
import 'widgets/insight_card.dart';

class HomeHorizon extends StatelessWidget {
  const HomeHorizon({super.key});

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
                      Text("Aucune notification pour le moment", style: TextStyle(color: AppColors.mutedText(context))),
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
    return SafeArea(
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
                    "ISET SILIANA",
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.headerText(context),
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      letterSpacing: 1.2,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showNotificationsPanel(context),
                    icon: Icon(Icons.notifications_none_rounded, color: AppColors.headerText(context)),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const InsightCard(),
                  const SizedBox(height: 30),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15,
                    childAspectRatio: 1.3,
                    children: [
                      DashboardTile(title: "Digital Badge", icon: Icons.badge_rounded, color: AppColors.accentBlue, page: const DigitalBadgePage()),
                      DashboardTile(title: "home.deliberation".tr(), icon: Icons.grade_rounded, color: AppColors.tileOrange, page: const DeliberationPage()),
                      DashboardTile(title: "home.documents".tr(), icon: Icons.folder_rounded, color: AppColors.tilePurple, page: const DocumentsPage()),
                      DashboardTile(title: "home.internships".tr(), icon: Icons.business_center_rounded, color: AppColors.tileGreen, page: const StageEmploisPage()),
                      DashboardTile(title: "home.announcements".tr(), icon: Icons.campaign_rounded, color: AppColors.tileRed, page: const AnnoncesPage()),
                      DashboardTile(title: "home.examCalendar".tr(), icon: Icons.event_note_rounded, color: Colors.blueGrey, page: const CalendrierExamenPage()),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
