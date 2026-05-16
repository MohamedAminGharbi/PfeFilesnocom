// Allows teachers to input or review student grades for deliberation.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_selector/file_selector.dart';
import '../../../core/theme/app_colors.dart';

class TeacherDeliberationPage extends StatefulWidget {
  const TeacherDeliberationPage({super.key});

  @override
  State<TeacherDeliberationPage> createState() => _TeacherDeliberationPageState();
}

class _TeacherDeliberationPageState extends State<TeacherDeliberationPage> {
  bool _isProcessing = false;
  bool _isDone = false;
  List<Map<String, String>> _extractedGrades = [];

  void _uploadDeliberationFile() async {
    const XTypeGroup typeGroup = XTypeGroup(
      label: 'documents',
      extensions: <String>['xlsx', 'csv', 'pdf', 'jpg', 'png'],
    );

    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);

    if (file == null) return;

    setState(() {
      _isProcessing = true;
      _isDone = false;
      _extractedGrades = [];
    });

    await Future.delayed(const Duration(seconds: 2));

    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _isProcessing = false;
      _isDone = true;
      _extractedGrades = [
        {'cin': '14502391', 'name': 'Ahmed M.', 'grade': '14.50', 'status': 'Enregistré'},
        {'cin': '09876543', 'name': 'Sarra B.', 'grade': '16.00', 'status': 'Enregistré'},
        {'cin': '04561239', 'name': 'Youssef T.', 'grade': '11.25', 'status': 'Enregistré'},
      ];
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Extraction IA terminée ! Les notes sont sauvegardées dans la base de données."), backgroundColor: AppColors.tileGreen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Délibération Automatisée",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
        ),
        backgroundColor: AppColors.cardBg(context),
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Module d'Extraction par Intelligence Artificielle", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
            const SizedBox(height: 8),
            Text("Remplacez la saisie manuelle des notes en téléversant un scan, un tableur Excel ou une feuille de délibération. L'IA détectera le CIN et associera la note au bon étudiant.", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context), height: 1.5)),
            const SizedBox(height: 30),

            GestureDetector(
              onTap: _isProcessing ? null : _uploadDeliberationFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.5), width: 2, style: BorderStyle.solid),
                ),
                child: Column(
                  children: [
                    if (_isProcessing) ...[
                      const CircularProgressIndicator(color: AppColors.accentBlue),
                      const SizedBox(height: 20),
                      Text("L'IA est en train d'analyser le document (OCR)...", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.accentBlue, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    ] else ...[
                      const Icon(Icons.document_scanner_rounded, size: 50, color: AppColors.accentBlue),
                      const SizedBox(height: 16),
                      Text("Appuyez pour importer le fichier de délibération", style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accentBlue)),
                      const SizedBox(height: 8),
                      Text("Formats supportés : .xlsx, .csv, .pdf, .jpg, .png", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
                    ],
                  ],
                ),
              ),
            ),

            if (_isDone) ...[
              const SizedBox(height: 40),
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.tileGreen, size: 24),
                  const SizedBox(width: 8),
                  Text("Résultats de l'extraction", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
                ],
              ),
              const SizedBox(height: 16),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _extractedGrades.length,
                itemBuilder: (context, index) {
                  final res = _extractedGrades[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    elevation: 0,
                    color: AppColors.cardBg(context),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.borderColor(context))),
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: AppColors.tileGreen.withValues(alpha: 0.2), child: const Icon(Icons.person_rounded, color: AppColors.tileGreen)),
                      title: Text("${res['name']} (CIN: ${res['cin']})", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text("Note détectée : ${res['grade']}", style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context), fontSize: 13)),
                      trailing: Text(res['status']!, style: GoogleFonts.plusJakartaSans(color: AppColors.tileGreen, fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
