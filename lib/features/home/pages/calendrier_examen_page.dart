// Presents the student's exam schedule and related calendar events.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';
import 'dart:math' as math;

enum ExamStatus { scheduled, today, passed, cancelled }

extension ExamStatusUI on ExamStatus {
  Color get color {
    switch (this) {
      case ExamStatus.scheduled: return const Color(0xFF3B82F6);
      case ExamStatus.today: return const Color(0xFF10B981);
      case ExamStatus.passed: return const Color(0xFF64748B);
      case ExamStatus.cancelled: return const Color(0xFFEF4444);
    }
  }

  String get label {
    switch (this) {
      case ExamStatus.scheduled: return 'Planifié';
      case ExamStatus.today: return 'Aujourd\'hui';
      case ExamStatus.passed: return 'Passé';
      case ExamStatus.cancelled: return 'Annulé';
    }
  }

  IconData get icon {
    switch (this) {
      case ExamStatus.scheduled: return Icons.event_rounded;
      case ExamStatus.today: return Icons.today_rounded;
      case ExamStatus.passed: return Icons.check_circle_outline_rounded;
      case ExamStatus.cancelled: return Icons.cancel_outlined;
    }
  }
}

class ExamEntry {
  final int id;
  final String subject;
  final String code;
  final String date;
  final String time;
  final String room;
  final String duration;
  final ExamStatus status;
  final String responsible;
  final Color color;
  final int dayOfMonth;
  final int month;

  const ExamEntry({
    required this.id,
    required this.subject,
    required this.code,
    required this.date,
    required this.time,
    required this.room,
    required this.duration,
    required this.status,
    required this.responsible,
    required this.color,
    required this.dayOfMonth,
    required this.month,
  });

  factory ExamEntry.fromJson(Map<String, dynamic> json) {
    DateTime? dt;
    int day = 1;
    int mon = 1;
    String formattedDate = '';

    if (json['exam_date'] != null) {
      dt = DateTime.parse(json['exam_date']);
      day = dt.day;
      mon = dt.month;
      formattedDate = DateFormat('dd MMM yyyy', 'fr_FR').format(dt);
    }

    ExamStatus s = ExamStatus.scheduled;
    if (dt != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final examDate = DateTime(dt.year, dt.month, dt.day);

      if (examDate.isBefore(today)) {
        s = ExamStatus.passed;
      } else if (examDate.isAtSameMomentAs(today)) {
        s = ExamStatus.today;
      } else {
        s = ExamStatus.scheduled;
      }
    }

    return ExamEntry(
      id: json['id'],
      subject: json['subject'] ?? '',
      code: json['code'] ?? '',
      date: formattedDate,
      time: json['exam_time']?.substring(0, 5) ?? '',
      room: json['room'] ?? '',
      duration: json['duration'] ?? '',
      status: s,
      responsible: json['responsible'] ?? '',
      color: s.color,
      dayOfMonth: day,
      month: mon,
    );
  }
}

class CalendrierExamenPage extends StatefulWidget {
  const CalendrierExamenPage({super.key});

  @override
  State<CalendrierExamenPage> createState() => _CalendrierExamenPageState();
}

class _CalendrierExamenPageState extends State<CalendrierExamenPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? _selectedDay;
  bool _showCalendar = true;

  List<ExamEntry> _exams = [];
  bool _isLoading = true;

  Set<int> get _examDays => _exams.map((e) => e.dayOfMonth).toSet();

  List<ExamEntry> get _selectedDayExams => _selectedDay == null
      ? []
      : _exams.where((e) => e.dayOfMonth == _selectedDay).toList();

  List<ExamEntry> get _tabExams {
    switch (_tabController.index) {
      case 0: return _exams;
      case 1: return _exams.where((e) => e.status == ExamStatus.scheduled || e.status == ExamStatus.today).toList();
      case 2: return _exams.where((e) => e.status == ExamStatus.passed).toList();
      default: return _exams;
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)..addListener(() => setState(() {}));
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await ApiService.getExams();
    setState(() {
      _exams = data.map((j) => ExamEntry.fromJson(j)).toList();
      if (_exams.isNotEmpty) {

        final today = DateTime.now();
        final upcoming = _exams.where((e) => e.month >= today.month).toList();
        if (upcoming.isNotEmpty) {
          upcoming.sort((a,b) => a.dayOfMonth.compareTo(b.dayOfMonth));
          _selectedDay = upcoming.first.dayOfMonth;
        } else {
          _selectedDay = _exams.first.dayOfMonth;
        }
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Calendrier des Examens')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : Colors.white;
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg;
    const accent = Colors.blueGrey;

    final upcoming = _exams.where((e) => e.status == ExamStatus.scheduled).length;
    final todayExam = _exams.where((e) => e.status == ExamStatus.today).length;
    final passed = _exams.where((e) => e.status == ExamStatus.passed).length;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Calendrier des Examens', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18)),
        actions: [
          IconButton(
            icon: Icon(_showCalendar ? Icons.view_list_rounded : Icons.calendar_month_rounded, color: accent),
            onPressed: () => setState(() => _showCalendar = !_showCalendar),
          ),
        ],
      ),
      body: Column(
        children: [

          Container(
            color: surface,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              children: [
                _statPill(context, 'Aujourd\'hui', '$todayExam', const Color(0xFF10B981)),
                const SizedBox(width: 10),
                _statPill(context, 'À venir', '$upcoming', const Color(0xFF3B82F6)),
                const SizedBox(width: 10),
                _statPill(context, 'Passés', '$passed', const Color(0xFF64748B)),
              ],
            ),
          ),

          AnimatedCrossFade(
            duration: const Duration(milliseconds: 350),
            crossFadeState: _showCalendar ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            firstChild: _buildMiniCalendar(context, surface),
            secondChild: const SizedBox.shrink(),
          ),

          Container(
            color: surface,
            child: TabBar(
              controller: _tabController,
              labelColor: accent,
              unselectedLabelColor: AppColors.mutedText(context),
              indicatorColor: accent,
              labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13),
              tabs: const [
                Tab(text: 'Tous'),
                Tab(text: 'À venir'),
                Tab(text: 'Passés'),
              ],
            ),
          ),

          Expanded(
            child: _tabExams.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                  itemCount: _tabExams.length,
                  itemBuilder: (ctx, i) {
                    final exam = _tabExams[i];
                    return _ExamCard(
                      exam: exam,
                      surface: surface,
                      isSelectedDay: _selectedDay == exam.dayOfMonth,
                      onTap: () => _showExamDetail(context, exam),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _statPill(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 22, color: color)),
            Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.mutedText(context))),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniCalendar(BuildContext context, Color surface) {
    final daysInMonth = 30;
    final firstWeekday = 3;

    return Container(
      color: surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.chevron_left_rounded, size: 20),
              const SizedBox(width: 8),
              Text('Avril 2026', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, size: 20),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: ['L', 'M', 'M', 'J', 'V', 'S', 'D'].map((d) => Expanded(
              child: Text(d, textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.mutedText(context))),
            )).toList(),
          ),
          const SizedBox(height: 6),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1.2),
            itemCount: daysInMonth + firstWeekday,
            itemBuilder: (ctx, i) {
              if (i < firstWeekday) return const SizedBox.shrink();
              final day = i - firstWeekday + 1;
              final hasExam = _examDays.contains(day);
              final isSelected = _selectedDay == day;
              final isToday = day == 14;

              return GestureDetector(
                onTap: hasExam ? () => setState(() => _selectedDay = isSelected ? null : day) : null,
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3B82F6)
                        : isToday
                            ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        '$day',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: hasExam || isSelected ? FontWeight.w800 : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : hasExam ? const Color(0xFF3B82F6) : AppColors.mainText(context),
                        ),
                      ),
                      if (hasExam && !isSelected)
                        Positioned(
                          bottom: 2,
                          child: Container(
                            width: 4, height: 4,
                            decoration: const BoxDecoration(
                              color: Color(0xFF3B82F6),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),

          if (_selectedDay != null && _selectedDayExams.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_note_rounded, color: Color(0xFF3B82F6), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${_selectedDayExams.length} examen${_selectedDayExams.length > 1 ? 's' : ''} le $_selectedDay Avr',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF3B82F6)),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _selectedDay = null),
                    child: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF3B82F6)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_available_rounded, size: 72, color: Colors.blueGrey.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text('Aucun examen', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.mainText(context))),
          const SizedBox(height: 6),
          Text('Vous êtes à jour !', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))),
        ],
      ),
    );
  }

  void _showExamDetail(BuildContext context, ExamEntry exam) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, controller) => Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.mutedText(context).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: exam.status.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.quiz_rounded, color: exam.status.color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: exam.status.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(exam.status.icon, size: 12, color: exam.status.color),
                              const SizedBox(width: 4),
                              Text(exam.status.label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w800, color: exam.status.color)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(exam.subject, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 17)),
                        Text(exam.code, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _detailChip(context, Icons.calendar_today_rounded, exam.date, const Color(0xFF3B82F6)),
                  _detailChip(context, Icons.access_time_rounded, exam.time, const Color(0xFFF59E0B)),
                  _detailChip(context, Icons.room_rounded, exam.room, const Color(0xFF10B981)),
                  _detailChip(context, Icons.timer_rounded, exam.duration, const Color(0xFF8B5CF6)),
                  _detailChip(context, Icons.person_rounded, exam.responsible, const Color(0xFFEF4444)),
                ],
              ),
              const SizedBox(height: 24),

              if (exam.status == ExamStatus.scheduled)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [const Color(0xFF3B82F6).withValues(alpha: 0.15), const Color(0xFF8B5CF6).withValues(alpha: 0.15)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.hourglass_top_rounded, color: Color(0xFF3B82F6)),
                      const SizedBox(width: 8),
                      Text(
                        'Dans ${exam.dayOfMonth - 14} jour${exam.dayOfMonth - 14 != 1 ? 's' : ''}',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16, color: const Color(0xFF3B82F6)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Conseils', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 13)),
                    const SizedBox(height: 8),
                    _tipRow(context, '📚', 'Révisez les chapitres principaux 48h avant'),
                    _tipRow(context, '🕐', 'Arrivez 15 min avant le début de l\'examen'),
                    _tipRow(context, '📝', 'Apportez vos papiers d\'identité étudiant'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailChip(BuildContext context, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.mainText(context)), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _tipRow(BuildContext context, String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context)))),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamEntry exam;
  final Color surface;
  final bool isSelectedDay;
  final VoidCallback onTap;

  const _ExamCard({
    required this.exam,
    required this.surface,
    required this.isSelectedDay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPassed = exam.status == ExamStatus.passed;

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: isPassed ? 0.6 : 1.0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelectedDay
                  ? exam.status.color.withValues(alpha: 0.4)
                  : AppColors.borderColor(context),
              width: isSelectedDay ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelectedDay
                    ? exam.status.color.withValues(alpha: 0.08)
                    : AppColors.shadowColor(context),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [

              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: exam.status.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      '${exam.dayOfMonth}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w900, color: exam.status.color),
                    ),
                    Text(
                      'AVR',
                      style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w700, color: exam.status.color),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            exam.subject,
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.mainText(context)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: exam.status.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(exam.status.icon, size: 11, color: exam.status.color),
                              const SizedBox(width: 3),
                              Text(exam.status.label, style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: exam.status.color)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        _miniInfo(context, Icons.access_time_rounded, exam.time),
                        const SizedBox(width: 10),
                        _miniInfo(context, Icons.room_rounded, exam.room),
                        const SizedBox(width: 10),
                        _miniInfo(context, Icons.timer_rounded, exam.duration),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(exam.code, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedText(context))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniInfo(BuildContext context, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: AppColors.mutedText(context)),
        const SizedBox(width: 3),
        Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))),
      ],
    );
  }
}
