// Lists the students enrolled in the teacher's classes for tracking and management.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class TeacherStudentsPage extends StatelessWidget {
  const TeacherStudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Mes Étudiants",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
        ),
        backgroundColor: AppColors.cardBg(context),
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Top 3 de la promotion", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
            const SizedBox(height: 16),
            _buildPodium(context),
            const SizedBox(height: 30),
            Text("Liste par classes", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
            const SizedBox(height: 16),
            _buildClassGroup(context, "DSI 2"),
            const SizedBox(height: 16),
            _buildClassGroup(context, "RSI 2"),
          ],
        ),
      ),
    );
  }

  Widget _buildPodium(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _buildPodiumStep(context, 2, "Ahmed M.", 14.5, const Color(0xFFC0C0C0), 100),
        _buildPodiumStep(context, 1, "Sarra B.", 16.2, const Color(0xFFFFD700), 130),
        _buildPodiumStep(context, 3, "Youssef T.", 13.8, const Color(0xFFCD7F32), 80),
      ],
    );
  }

  Widget _buildPodiumStep(BuildContext context, int rank, String name, double score, Color color, double height) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: color.withValues(alpha: 0.2),
          child: Text("$rank", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: color, fontSize: 18)),
        ),
        const SizedBox(height: 8),
        Text(name, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.mainText(context))),
        Text("$score/20", style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))),
        const SizedBox(height: 8),
        Container(
          width: 80,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.8),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Center(
            child: Text("$rank", style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white.withValues(alpha: 0.5))),
          ),
        ),
      ],
    );
  }

  Widget _buildClassGroup(BuildContext context, String className) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accentBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text("Classe $className", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.accentBlue)),
        ),
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          itemBuilder: (context, index) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.tilePurple.withValues(alpha: 0.1),
                child: const Icon(Icons.person, color: AppColors.tilePurple),
              ),
              title: Text("Étudiant ${index + 1}", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: AppColors.mainText(context))),
              subtitle: Text("Matricule: 123456$index", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
              trailing: IconButton(
                icon: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.mutedText(context)),
                onPressed: () {},
              ),
            );
          },
        ),
      ],
    );
  }
}
