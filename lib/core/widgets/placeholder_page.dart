// Provides a generic placeholder UI for incomplete or under-construction pages.

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../theme/app_colors.dart';

Widget buildPlaceholderPage(String title, IconData icon, Color color, String subtitle) {
  return Builder(
    builder: (context) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context))),
          centerTitle: true,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.headerText(context)),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 80, color: color.withValues(alpha: 0.5)),
              const SizedBox(height: 20),
              Text(subtitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.headerText(context))),
              const SizedBox(height: 10),
              Text("common.comingSoon".tr(), style: TextStyle(color: AppColors.mutedText(context))),
            ],
          ),
        ),
      );
    },
  );
}
