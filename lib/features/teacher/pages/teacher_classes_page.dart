// Lists the classes and courses assigned to the teacher.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class TeacherClassesPage extends StatelessWidget {
  const TeacherClassesPage({super.key});

  @override
  Widget build(BuildContext context) {

    final List<Map<String, dynamic>> classes = [
      {'name': 'DSI 2', 'students': 32, 'speciality': 'Développement de Systèmes d\'Information', 'icon': Icons.code_rounded, 'color': AppColors.accentBlue},
      {'name': 'RSI 2', 'students': 28, 'speciality': 'Réseaux et Systèmes Informatiques', 'icon': Icons.router_rounded, 'color': AppColors.tilePurple},
      {'name': 'MDW 3', 'students': 25, 'speciality': 'Multimédia et Développement Web', 'icon': Icons.web_rounded, 'color': AppColors.tileOrange},
      {'name': 'DSI 3', 'students': 30, 'speciality': 'Développement de Systèmes d\'Information', 'icon': Icons.code_rounded, 'color': AppColors.accentBlue},
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Mes Classes",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
        ),
        backgroundColor: AppColors.cardBg(context),
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: classes.length,
        itemBuilder: (context, index) {
          final c = classes[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.cardBg(context),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 6, offset: const Offset(0, 3))],
              border: Border.all(color: AppColors.borderColor(context)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (c['color'] as Color).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(c['icon'] as IconData, color: c['color'] as Color),
              ),
              title: Text(
                c['name'] as String,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.mainText(context)),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(c['speciality'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.people_alt_rounded, size: 14, color: AppColors.mutedText(context)),
                      const SizedBox(width: 4),
                      Text("${c['students']} étudiants", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
                    ],
                  ),
                ],
              ),
              trailing: Icon(Icons.arrow_forward_ios_rounded, color: AppColors.mutedText(context), size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Détails de la classe ${c['name']}")),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
