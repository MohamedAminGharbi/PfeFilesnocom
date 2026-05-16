// Provides an interface for teachers to manage and publish student grades.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class TeacherGradesPage extends StatefulWidget {
  const TeacherGradesPage({super.key});

  @override
  State<TeacherGradesPage> createState() => _TeacherGradesPageState();
}

class _TeacherGradesPageState extends State<TeacherGradesPage> {
  final List<Map<String, String>> _notes = [
    {'title': 'Rappel de DS', 'content': 'Préparer les copies d\'examen pour la classe DSI 2 ce vendredi.', 'date': '15 Mai 2026'},
    {'title': 'Réunion pédagogique', 'content': 'Discuter du nouveau programme de développement mobile avec le département.', 'date': '12 Mai 2026'},
  ];

  void _showNoteEditor({Map<String, String>? note, int? index}) {
    final titleController = TextEditingController(text: note?['title'] ?? '');
    final contentController = TextEditingController(text: note?['content'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          decoration: BoxDecoration(
            color: AppColors.cardBg(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note == null ? "Nouvelle note personnelle" : "Modifier la note",
                style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: "Titre du mémo",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: "Contenu ou rappel",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty && contentController.text.isNotEmpty) {
                      setState(() {
                        if (note == null) {
                          _notes.insert(0, {
                            'title': titleController.text,
                            'content': contentController.text,
                            'date': "Aujourd'hui",
                          });
                        } else {
                          _notes[index!] = {
                            'title': titleController.text,
                            'content': contentController.text,
                            'date': "Modifié à l'instant",
                          };
                        }
                      });
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text("Sauvegarder", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _deleteNote(int index) {
    setState(() {
      _notes.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Note supprimée."), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Notes Personnelles",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
        ),
        backgroundColor: AppColors.cardBg(context),
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: _notes.isEmpty
          ? Center(
              child: Text("Aucune note. Appuyez sur + pour en créer une.", style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context))),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 1,
                  color: AppColors.cardBg(context),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                note['title']!,
                                style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context)),
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_horiz_rounded, color: AppColors.mutedText(context)),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showNoteEditor(note: note, index: index);
                                } else if (value == 'delete') {
                                  _deleteNote(index);
                                }
                              },
                              itemBuilder: (BuildContext context) => [
                                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Modifier')])),
                                PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 18), const SizedBox(width: 8), const Text('Supprimer', style: TextStyle(color: Colors.red))])),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          note['date']!,
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.accentBlue, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          note['content']!,
                          style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mainText(context).withValues(alpha: 0.8), height: 1.4),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteEditor(),
        backgroundColor: AppColors.accentBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
