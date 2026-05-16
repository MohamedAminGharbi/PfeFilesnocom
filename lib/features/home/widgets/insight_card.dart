// A visual card widget used to highlight key metrics or insights on the dashboard.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';

class InsightCard extends StatefulWidget {
  const InsightCard({super.key});

  @override
  State<InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<InsightCard> {

  List<dynamic> _todaySlots = [];
  Map<String, dynamic>? _nextClass;
  bool _loading = true;
  bool _noSchedule = false;

  Timer? _ticker;
  Duration _timeLeft = Duration.zero;
  bool _inProgress = false;

  final List<String> _dayKeys = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  void initState() {
    super.initState();
    _loadAndCompute();

    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) _computeNext();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadAndCompute() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final classe = prefs.getString('user_classe') ?? '';
      if (classe.isEmpty) {
        if (mounted) setState(() { _loading = false; _noSchedule = true; });
        return;
      }
      final schedule = await ApiService.getSchedule(classe);
      if (mounted) {
        _todaySlots = schedule;
        _computeNext();
        setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() { _loading = false; _noSchedule = true; });
    }
  }

  void _computeNext() {
    if (_todaySlots.isEmpty) {
      setState(() { _noSchedule = true; _nextClass = null; });
      return;
    }

    final now = DateTime.now();

    final todayKey = _dayKeys[now.weekday - 1 < _dayKeys.length
        ? now.weekday - 1
        : _dayKeys.length - 1];

    final todayClasses = _todaySlots
        .where((s) => s['day_of_week'] == todayKey)
        .toList()
      ..sort((a, b) => (a['start_time'] as String)
          .compareTo(b['start_time'] as String));

    Map<String, dynamic>? found;
    bool inProgress = false;

    for (final slot in todayClasses) {
      final start = _parseTime(slot['start_time'] ?? '00:00');
      final end   = _parseTime(slot['end_time']   ?? '00:00');

      final startDt = DateTime(now.year, now.month, now.day, start.$1, start.$2);
      final endDt   = DateTime(now.year, now.month, now.day, end.$1,   end.$2);

      if (now.isBefore(endDt)) {
        found = slot;
        inProgress = now.isAfter(startDt);
        break;
      }
    }

    if (found == null) {
      final tomorrowKey = _dayKeys[now.weekday % _dayKeys.length];
      final tomorrowClasses = _todaySlots
          .where((s) => s['day_of_week'] == tomorrowKey)
          .toList()
        ..sort((a, b) => (a['start_time'] as String)
            .compareTo(b['start_time'] as String));
      if (tomorrowClasses.isNotEmpty) {
        found = tomorrowClasses.first;
        inProgress = false;
      }
    }

    if (found == null) {
      setState(() { _nextClass = null; _noSchedule = true; });
      return;
    }

    final dayKey = found['day_of_week'] as String;
    final int dayOffset = _dayKeys.indexOf(dayKey) - (now.weekday - 1);
    final targetBase = now.add(Duration(days: dayOffset));

    final timePart = inProgress
        ? _parseTime(found['end_time'] ?? '00:00')
        : _parseTime(found['start_time'] ?? '00:00');

    final targetDt = DateTime(
      targetBase.year, targetBase.month, targetBase.day,
      timePart.$1, timePart.$2,
    );

    final diff = targetDt.difference(now);

    setState(() {
      _nextClass  = found;
      _timeLeft   = diff.isNegative ? Duration.zero : diff;
      _inProgress = inProgress;
      _noSchedule = false;
    });
  }

  (int, int) _parseTime(String t) {
    final parts = t.split(':');
    return (int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 0);
  }

  String _formatDuration(Duration d) {
    if (d.inHours >= 1) return '${d.inHours}h ${d.inMinutes.remainder(60)}min';
    return '${d.inMinutes}min';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? AppColors.darkSurface : AppColors.navy;
    final shadow = isDark
        ? Colors.black.withValues(alpha: 0.4)
        : AppColors.navy.withValues(alpha: 0.2);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(28),
        border: isDark ? Border.all(color: AppColors.darkDivider, width: 1) : null,
        boxShadow: [BoxShadow(color: shadow, blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: _loading
          ? _buildLoading()
          : _noSchedule || _nextClass == null
              ? _buildNoSchedule()
              : _buildNextClass(),
    );
  }

  Widget _buildLoading() {
    return const SizedBox(
      height: 90,
      child: Center(
        child: SizedBox(
          width: 24, height: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54),
        ),
      ),
    );
  }

  Widget _buildNoSchedule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "home.nextClass".tr().toUpperCase(),
          style: const TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Text("home.noUpcomingClasses".tr(), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text("home.enjoyFreeTime".tr(), style: const TextStyle(color: Colors.white60, fontSize: 13)),
      ],
    );
  }

  Widget _buildNextClass() {
    final subject  = _nextClass!['subject']    ?? 'Cours';
    final room     = _nextClass!['room']       ?? '—';
    final start    = _nextClass!['start_time'] ?? '';
    final end      = _nextClass!['end_time']   ?? '';
    final type     = _nextClass!['class_type'] ?? 'Cours';

    final typeColors = {
      'Cours': const Color(0xFF3B82F6),
      'TD':    const Color(0xFF10B981),
      'TP':    const Color(0xFFF59E0B),
    };
    final typeColor = typeColors[type] ?? const Color(0xFF3B82F6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Row(
          children: [
            Text(
              (_inProgress ? "home.inProgress".tr() : "home.nextClass".tr()).toUpperCase(),
              style: const TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold),
            ),
            const Spacer(),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(type, style: TextStyle(color: typeColor, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Text(
          subject,
          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold, height: 1.2),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 6),

        Text(
          "$room  •  $start – $end",
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_outlined, color: AppColors.accentBlue, size: 15),
              const SizedBox(width: 6),
              Text(
                _inProgress
                    ? "${"home.endsIn".tr()} ${_formatDuration(_timeLeft)}"
                    : "${"home.startsIn".tr()} ${_formatDuration(_timeLeft)}",
                style: const TextStyle(color: AppColors.accentBlue, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
