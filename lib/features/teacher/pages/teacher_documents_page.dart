// Provides access to administrative documents and resources for teachers.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_selector/file_selector.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';

class TeacherDocumentsPage extends StatefulWidget {
  const TeacherDocumentsPage({super.key});

  @override
  State<TeacherDocumentsPage> createState() => _TeacherDocumentsPageState();
}

class _TeacherDocumentsPageState extends State<TeacherDocumentsPage> {
  final List<Map<String, String>> _uploadedDocs = [
    {'name': 'Cours_Chap1_Mobile.pdf', 'class': 'DSI 2', 'size': '2.4 MB', 'type': 'pdf', 'date': 'Hier'},
    {'name': 'TD_Securite_Systeme.docx', 'class': 'RSI 2', 'size': '1.1 MB', 'type': 'doc', 'date': '12 Mai'},
  ];

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String selectedClass = 'DSI 2';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.cardBg(context),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text("Partager un document", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Sélectionnez la classe destinataire :", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.borderColor(context)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedClass,
                        items: ['DSI 2', 'RSI 2', 'MDW 3'].map((String val) {
                          return DropdownMenuItem<String>(
                            value: val,
                            child: Text(val, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
                          );
                        }).toList(),
                        onChanged: (newVal) {
                          if (newVal != null) {
                            setDialogState(() => selectedClass = newVal);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _simulateFileUpload(selectedClass);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.5), style: BorderStyle.solid),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.cloud_upload_rounded, size: 40, color: AppColors.accentBlue),
                            const SizedBox(height: 12),
                            Text("Sélectionner un fichier\n(PDF, Word, PPT...)", textAlign: TextAlign.center, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.accentBlue, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Annuler", style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context))),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _simulateFileUpload(String targetClass) async {
    const XTypeGroup typeGroup = XTypeGroup(
      label: 'documents',
      extensions: <String>['pdf', 'doc', 'docx', 'ppt', 'pptx'],
    );

    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);
    if (file == null) return;

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Téléversement du fichier en cours..."), duration: Duration(seconds: 1)),
    );

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _uploadedDocs.insert(0, {
        'name': file.name,
        'class': targetClass,
        'size': '4.2 MB',
        'type': file.name.split('.').last.toLowerCase(),
        'date': 'À l\'instant',
        'path': file.path,
      });
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Le document a été envoyé avec succès à la classe !"),
          backgroundColor: AppColors.tileGreen,
        ),
      );
    }
  }

  IconData _getFileIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf_rounded;
      case 'doc':
      case 'docx': return Icons.description_rounded;
      default: return Icons.insert_drive_file_rounded;
    }
  }

  Color _getFileColor(String type) {
    if (type.toLowerCase() == 'pdf') return const Color(0xFFEF4444);
    if (type.toLowerCase().startsWith('doc')) return const Color(0xFF3B82F6);
    if (type.toLowerCase().startsWith('ppt')) return const Color(0xFFF59E0B);
    return Colors.grey;
  }

  void _showDocOptions(BuildContext context, Map<String, String> doc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.mutedText(context).withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text(doc['name']!, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 20),
            _actionTile(context, Icons.visibility_rounded, "Aperçu / Télécharger", const Color(0xFF3B82F6), () => _launchDoc(doc)),
            const SizedBox(height: 10),
            _actionTile(context, Icons.delete_rounded, "Supprimer", AppColors.tileRed, () {
              Navigator.pop(context);
              setState(() => _uploadedDocs.remove(doc));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Document supprimé avec succès."), backgroundColor: AppColors.tileRed));
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _launchDoc(Map<String, String> doc) async {
    Navigator.pop(context);
    String path = doc['path'] ?? 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf';
    final uri = Uri.parse(path.startsWith('http') ? path : 'file:///$path');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        final fallbackUri = Uri.parse('https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf');
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible de prévisualiser ce fichier sur votre téléphone.")));
      }
    }
  }

  Widget _actionTile(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Mes Documents",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
        ),
        backgroundColor: AppColors.cardBg(context),
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),

      body: _uploadedDocs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_off_outlined, size: 60, color: AppColors.mutedText(context).withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text("Aucun document partagé", style: GoogleFonts.plusJakartaSans(fontSize: 16, color: AppColors.mutedText(context))),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _uploadedDocs.length,
              itemBuilder: (context, index) {
                final doc = _uploadedDocs[index];
                final iconColor = _getFileColor(doc['type']!);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: AppColors.cardBg(context),
                  elevation: 1,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_getFileIcon(doc['type']!), color: iconColor, size: 28),
                    ),
                    title: Text(
                      doc['name']!,
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.accentBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                              child: Text(doc['class']!, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentBlue)),
                            ),
                            const SizedBox(width: 8),
                            Text("${doc['size']} • ${doc['date']}", style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.more_vert_rounded, color: AppColors.mutedText(context)),
                      onPressed: () => _showDocOptions(context, doc),
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showUploadDialog,
        backgroundColor: AppColors.accentBlue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text("Nouveau", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}
