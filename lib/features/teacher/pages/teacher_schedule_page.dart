// Displays the teacher's specific class schedule and timetable.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class TeacherSchedulePage extends StatefulWidget {
  const TeacherSchedulePage({super.key});

  @override
  State<TeacherSchedulePage> createState() => _TeacherSchedulePageState();
}

class _TeacherSchedulePageState extends State<TeacherSchedulePage> {
  bool _isOptimizing = false;

  void _requestScheduleChange(BuildContext context, String sessionDetails) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBg(context),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Demande de changement d'horaire", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
              const SizedBox(height: 8),
              Text("Séance: $sessionDetails", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))),
              const SizedBox(height: 20),
              TextField(
                decoration: InputDecoration(
                  labelText: "Nouvel horaire ou jour souhaité",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.access_time_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: "Motif de la demande",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Votre demande de modification a été soumise à l'administration.")),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text("Envoyer la demande", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  void _runAIOptimization() async {
    setState(() => _isOptimizing = true);

    await Future.delayed(const Duration(seconds: 3));

    setState(() => _isOptimizing = false);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("L'IA a résolu les conflits : Votre emploi du temps est désormais optimisé !"), backgroundColor: AppColors.tileGreen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Emploi du temps",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
        ),
        backgroundColor: AppColors.cardBg(context),
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isOptimizing ? null : _runAIOptimization,
              icon: _isOptimizing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.auto_awesome_rounded, color: Colors.white),
              label: Text(
                _isOptimizing ? "Optimisation IA en cours..." : "Optimiser avec l'IA",
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tilePurple,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          const SizedBox(height: 20),

          _buildDaySchedule(context, "Lundi", [
            {'time': '08:30 - 10:00', 'course': 'Développement Mobile', 'class': 'DSI 2', 'room': 'Labo 4'},
            {'time': '10:15 - 11:45', 'course': 'Sécurité Informatique', 'class': 'RSI 2', 'room': 'Labo 2'},
          ]),
          const SizedBox(height: 20),
          _buildDaySchedule(context, "Mardi", [
            {'time': '14:00 - 15:30', 'course': 'Développement Web', 'class': 'MDW 3', 'room': 'Salle 12'},
          ]),
        ],
      ),
    );
  }

  Widget _buildDaySchedule(BuildContext context, String day, List<Map<String, String>> sessions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(day, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentBlue)),
        const SizedBox(height: 12),
        ...sessions.map((s) => _buildSessionCard(context, s)),
      ],
    );
  }

  Widget _buildSessionCard(BuildContext context, Map<String, String> session) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.cardBg(context),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, size: 16, color: AppColors.tileOrange),
                    const SizedBox(width: 6),
                    Text(session['time']!, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.tileOrange)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.edit_calendar_rounded, color: AppColors.accentBlue, size: 20),
                  tooltip: 'Demander un changement',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _requestScheduleChange(context, "${session['course']} avec ${session['class']}"),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(session['course']!, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.mutedText(context).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(session['class']!, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mainText(context))),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    Icon(Icons.room_rounded, size: 14, color: AppColors.mutedText(context)),
                    const SizedBox(width: 4),
                    Text(session['room']!, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
