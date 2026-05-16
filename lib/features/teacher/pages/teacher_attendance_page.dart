// Provides an interface for teachers to take and manage student attendance.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class TeacherAttendancePage extends StatefulWidget {
  const TeacherAttendancePage({super.key});

  @override
  State<TeacherAttendancePage> createState() => _TeacherAttendancePageState();
}

class _TeacherAttendancePageState extends State<TeacherAttendancePage> {
  String _selectedClass = "DSI 2";
  final List<String> _classes = ["DSI 2", "RSI 2", "MDW 3"];

  final Map<String, bool> _studentsAttendance = {
    "Ahmed M.": false,
    "Sarra B.": false,
    "Youssef T.": false,
    "Amine K.": false,
    "Nour El Houda": false,
  };

  void _submitAttendance() {

    final absents = _studentsAttendance.entries.where((e) => e.value).map((e) => e.key).toList();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Appel enregistré. Notification d'absence envoyée en temps réel à : ${absents.isEmpty ? 'Aucun' : absents.join(', ')}"),
        backgroundColor: AppColors.tileGreen,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Appel & Absences",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
        ),
        backgroundColor: AppColors.cardBg(context),
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: Column(
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.cardBg(context),
            child: Row(
              children: [
                Text("Classe : ", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.mainText(context))),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderColor(context)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedClass,
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down_rounded),
                        items: _classes.map((String c) {
                          return DropdownMenuItem<String>(
                            value: c,
                            child: Text(c, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedClass = val);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Étudiants (${_studentsAttendance.length})", style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context), fontWeight: FontWeight.bold)),
                Text("Cocher si Absent", style: GoogleFonts.plusJakartaSans(color: AppColors.tileRed, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _studentsAttendance.length,
              itemBuilder: (context, index) {
                String studentName = _studentsAttendance.keys.elementAt(index);
                bool isAbsent = _studentsAttendance[studentName]!;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: isAbsent ? const Color(0xFFEF4444).withValues(alpha: 0.1) : AppColors.cardBg(context),
                  elevation: 0,
                  borderOnForeground: true,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isAbsent ? AppColors.tileRed : AppColors.accentBlue.withValues(alpha: 0.2),
                      child: Text(studentName[0], style: TextStyle(color: isAbsent ? Colors.white : AppColors.accentBlue, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(studentName, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: AppColors.mainText(context))),
                    trailing: Checkbox(
                      value: isAbsent,
                      activeColor: AppColors.tileRed,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _studentsAttendance[studentName] = val;
                          });
                        }
                      },
                    ),
                    onTap: () {
                      setState(() {
                        _studentsAttendance[studentName] = !isAbsent;
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: _submitAttendance,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              "Valider la feuille de présence",
              style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
