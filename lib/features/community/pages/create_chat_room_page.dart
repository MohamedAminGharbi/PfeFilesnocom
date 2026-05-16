// Provides a form interface for users to create a new community chat room.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class CreateChatRoomPage extends StatefulWidget {
  const CreateChatRoomPage({super.key});

  @override
  State<CreateChatRoomPage> createState() => _CreateChatRoomPageState();
}

class _CreateChatRoomPageState extends State<CreateChatRoomPage> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedTarget = 'Toute la classe';
  String _selectedClass = 'DSI 2';

  final List<String> _classes = ['DSI 2', 'RSI 2', 'MDW 3'];
  final List<String> _students = ['Ahmed M.', 'Sarra B.', 'Youssef T.', 'Amine K.'];

  final Set<String> _selectedStudents = {};

  void _createRoom() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Veuillez entrer un nom pour le salon")));
      return;
    }

    String participants = _selectedTarget == 'Toute la classe'
        ? 'la classe $_selectedClass'
        : '${_selectedStudents.length} étudiant(s) sélectionné(s)';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Salon '${_nameController.text}' créé pour $participants."), backgroundColor: AppColors.tileGreen),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "Nouveau Salon de Chat",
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
            Text("Nom du salon", style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: "Ex: Projet PFE, Soutien Algo...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppColors.cardBg(context),
              ),
            ),
            const SizedBox(height: 24),

            Text("Participants", style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTarget = 'Toute la classe'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTarget == 'Toute la classe' ? AppColors.accentBlue : AppColors.cardBg(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _selectedTarget == 'Toute la classe' ? AppColors.accentBlue : AppColors.borderColor(context)),
                      ),
                      child: Center(child: Text("Toute la classe", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: _selectedTarget == 'Toute la classe' ? Colors.white : AppColors.mainText(context)))),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTarget = 'Individuel'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTarget == 'Individuel' ? AppColors.accentBlue : AppColors.cardBg(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _selectedTarget == 'Individuel' ? AppColors.accentBlue : AppColors.borderColor(context)),
                      ),
                      child: Center(child: Text("Individuel", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: _selectedTarget == 'Individuel' ? Colors.white : AppColors.mainText(context)))),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            if (_selectedTarget == 'Toute la classe') ...[
              Text("Sélectionner la classe", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(color: AppColors.cardBg(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor(context))),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedClass,
                    items: _classes.map((String c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)))).toList(),
                    onChanged: (val) => setState(() => _selectedClass = val!),
                  ),
                ),
              ),
            ] else ...[
              Text("Sélectionner les étudiants", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(color: AppColors.cardBg(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor(context))),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final student = _students[index];
                    final isChecked = _selectedStudents.contains(student);
                    return CheckboxListTile(
                      title: Text(student, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: AppColors.mainText(context))),
                      value: isChecked,
                      activeColor: AppColors.accentBlue,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedStudents.add(student);
                          } else {
                            _selectedStudents.remove(student);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _createRoom,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text("Créer le salon de Chat", style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
