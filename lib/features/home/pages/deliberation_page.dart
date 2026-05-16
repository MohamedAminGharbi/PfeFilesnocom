// Shows the student's final results and academic deliberations.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';
import 'dart:math' as math;

class SubjectResult {
  final String code;
  final String name;
  final double noteCC;
  final double noteTP;
  final double noteExam;
  final double coefficient;

  const SubjectResult({
    required this.code,
    required this.name,
    required this.noteCC,
    required this.noteTP,
    required this.noteExam,
    required this.coefficient,
  });

  factory SubjectResult.fromJson(Map<String, dynamic> json) {
    return SubjectResult(
      code: json['code'] ?? '',
      name: json['subject'] ?? '',
      noteCC: double.tryParse(json['note_cc']?.toString() ?? '0') ?? 0.0,
      noteTP: double.tryParse(json['note_tp']?.toString() ?? '0') ?? 0.0,
      noteExam: double.tryParse(json['note_exam']?.toString() ?? '0') ?? 0.0,
      coefficient: double.tryParse(json['coefficient']?.toString() ?? '1') ?? 1.0,
    );
  }

  double get moyenne => (noteCC * 0.20 + noteTP * 0.30 + noteExam * 0.50);

  String get mention {
    if (moyenne >= 16) return 'Très Bien';
    if (moyenne >= 14) return 'Bien';
    if (moyenne >= 12) return 'Assez Bien';
    if (moyenne >= 10) return 'Passable';
    return 'Non Validé';
  }

  Color get mentionColor {
    if (moyenne >= 16) return const Color(0xFF10B981);
    if (moyenne >= 14) return const Color(0xFF3B82F6);
    if (moyenne >= 12) return const Color(0xFFF59E0B);
    if (moyenne >= 10) return const Color(0xFF8B5CF6);
    return const Color(0xFFEF4444);
  }

  bool get isValidated => moyenne >= 10;
}

class DeliberationPage extends StatefulWidget {
  const DeliberationPage({super.key});

  @override
  State<DeliberationPage> createState() => _DeliberationPageState();
}

class _DeliberationPageState extends State<DeliberationPage>
    with SingleTickerProviderStateMixin {
  String _selectedSemester = 'S1';
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnim;
  bool _showAllSubjects = false;

  Map<String, List<SubjectResult>> _semesterData = {};
  bool _isLoading = true;

  List<SubjectResult> get _subjects => _semesterData[_selectedSemester] ?? [];

  double get _moyenne {
    if (_subjects.isEmpty) return 0;
    double totalWeighted = 0;
    double totalCoeff = 0;
    for (final s in _subjects) {
      totalWeighted += s.moyenne * s.coefficient;
      totalCoeff += s.coefficient;
    }
    return totalCoeff > 0 ? totalWeighted / totalCoeff : 0;
  }

  int get _validatedCount => _subjects.where((s) => s.isValidated).length;

  @override
  void initState() {
    super.initState();
    _gaugeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _gaugeAnim = CurvedAnimation(parent: _gaugeController, curve: Curves.easeOutCubic);
    _gaugeController.forward();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final studentId = prefs.getString('user_id') ?? '';

    final data = await ApiService.getDeliberation(studentId);

    Map<String, List<SubjectResult>> groupedData = {};
    for (var item in data) {
      final sem = item['semester'] ?? 'S1';
      groupedData.putIfAbsent(sem, () => []);
      groupedData[sem]!.add(SubjectResult.fromJson(item));
    }

    setState(() {
      _semesterData = groupedData;
      if (groupedData.isNotEmpty) {

        final keys = groupedData.keys.toList()..sort();
        _selectedSemester = keys.last;
      }
      _isLoading = false;
    });
  }

  void _changeSemester(String sem) {
    if (sem == _selectedSemester) return;
    setState(() {
      _selectedSemester = sem;
      _showAllSubjects = false;
    });
    _gaugeController.reset();
    _gaugeController.forward();
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Délibération')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : Colors.white;
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg;
    final accent = AppColors.tileOrange;

    final displayedSubjects = _showAllSubjects ? _subjects : _subjects.take(3).toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Délibération',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: Icon(Icons.share_rounded, color: accent),
              onPressed: () => _showShareDialog(context),
            ),
          ),
        ],
      ),
      body: _semesterData.isEmpty ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assessment_rounded, size: 72, color: accent.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('Aucune délibération', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.mainText(context))),
            const SizedBox(height: 6),
            Text('Les résultats ne sont pas encore disponibles', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))),
          ],
        ),
      ) : ListView(
        padding: EdgeInsets.zero,
        children: [

          Container(
            color: surface,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              children: [

                Row(
                  children: _semesterData.keys.map((sem) {
                    final isSelected = sem == _selectedSemester;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _changeSemester(sem),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? accent : accent.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            sem,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: isSelected ? Colors.white : accent,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [

                    AnimatedBuilder(
                      animation: _gaugeAnim,
                      builder: (context, _) => SizedBox(
                        width: 130,
                        height: 130,
                        child: CustomPaint(
                          painter: _GaugePainter(
                            progress: _gaugeAnim.value * (_moyenne / 20),
                            isDark: isDark,
                            color: accent,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _moyenne.toStringAsFixed(2),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.mainText(context),
                                  ),
                                ),
                                Text(
                                  '/ 20',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: AppColors.mutedText(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _statRow(context, 'Modules validés', '$_validatedCount / ${_subjects.length}', accent),
                          const SizedBox(height: 12),
                          _statRow(context, 'Mention', _getMention(_moyenne), _getMentionColor(_moyenne)),
                          const SizedBox(height: 12),
                          _statRow(context, 'Semestre', _selectedSemester, AppColors.accentBlue),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _moyenne >= 10
                  ? const Color(0xFF10B981).withValues(alpha: 0.1)
                  : const Color(0xFFEF4444).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _moyenne >= 10
                    ? const Color(0xFF10B981).withValues(alpha: 0.3)
                    : const Color(0xFFEF4444).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _moyenne >= 10 ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: _moyenne >= 10 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _moyenne >= 10
                        ? 'Félicitations ! Semestre $_selectedSemester validé avec succès.'
                        : 'Semestre $_selectedSemester non validé. Rattrapage requis.',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: _moyenne >= 10 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Résultats par matière',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppColors.mainText(context),
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...displayedSubjects.map((s) => _SubjectCard(subject: s, surface: surface, context: context)),
          if (_subjects.length > 3)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: GestureDetector(
                onTap: () => setState(() => _showAllSubjects = !_showAllSubjects),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: accent.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _showAllSubjects ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                        color: accent,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _showAllSubjects
                            ? 'Afficher moins'
                            : 'Voir les ${_subjects.length - 3} autres matières',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: accent,
                        ),
                      ),
                    ],
  ),
                ),
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _statRow(BuildContext context, String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            color: AppColors.mutedText(context),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  String _getMention(double m) {
    if (m >= 16) return 'Très Bien';
    if (m >= 14) return 'Bien';
    if (m >= 12) return 'Assez Bien';
    if (m >= 10) return 'Passable';
    return 'Non Validé';
  }

  Color _getMentionColor(double m) {
    if (m >= 16) return const Color(0xFF10B981);
    if (m >= 14) return const Color(0xFF3B82F6);
    if (m >= 12) return const Color(0xFFF59E0B);
    if (m >= 10) return const Color(0xFF8B5CF6);
    return const Color(0xFFEF4444);
  }

  void _showShareDialog(BuildContext context) {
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
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mutedText(context).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text('Exporter le Relevé', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 16),
            _exportOption(context, Icons.picture_as_pdf_rounded, 'Télécharger en PDF', const Color(0xFFEF4444)),
            const SizedBox(height: 10),
            _exportOption(context, Icons.image_rounded, 'Enregistrer comme Image', const Color(0xFF3B82F6)),
            const SizedBox(height: 10),
            _exportOption(context, Icons.share_rounded, 'Partager', const Color(0xFF10B981)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _exportOption(BuildContext context, IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context))),
          ],
        ),
      ),
    );
  }
}

class _SubjectCard extends StatefulWidget {
  final SubjectResult subject;
  final Color surface;
  final BuildContext context;

  const _SubjectCard({required this.subject, required this.surface, required this.context});

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.subject;

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        decoration: BoxDecoration(
          color: widget.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: s.mentionColor.withValues(alpha: 0.2),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: s.mentionColor.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: s.mentionColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      s.code,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: s.mentionColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.mainText(context),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        s.moyenne.toStringAsFixed(2),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: s.mentionColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: s.mentionColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          s.mention,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: s.mentionColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: s.moyenne / 20,
                  backgroundColor: s.mentionColor.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(s.mentionColor),
                  minHeight: 4,
                ),
              ),

              if (_expanded) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _noteRow('Contrôle Continu (20%)', s.noteCC, context),
                      if (s.noteTP > 0) _noteRow('Travaux Pratiques (30%)', s.noteTP, context),
                      _noteRow('Examen Final (50%)', s.noteExam, context),
                      const Divider(height: 16),
                      _noteRow('Coefficient', s.coefficient, context, isCoeff: true),
                    ],
                  ),
                ),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.mutedText(context),
                  ),
                  Text(
                    _expanded ? 'Masquer' : 'Détails',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.mutedText(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _noteRow(String label, double value, BuildContext context, {bool isCoeff = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))),
          Text(
            isCoeff ? value.toStringAsFixed(0) : '${value.toStringAsFixed(1)} / 20',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: AppColors.mainText(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final bool isDark;
  final Color color;

  _GaugePainter({required this.progress, required this.isDark, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;

    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.progress != progress;
}
