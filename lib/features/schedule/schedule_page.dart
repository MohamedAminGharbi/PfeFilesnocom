// Displays the weekly or daily class schedule for the user.

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/schedule_item.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final List<String> days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
  late int selectedDayIndex = () {
    final int wd = DateTime.now().weekday;
    return (wd - 1).clamp(0, days.length - 1);
  }();
  late Future<List<dynamic>> _scheduleFuture;
  String _userClasse = "";

  @override
  void initState() {
    super.initState();
    _scheduleFuture = _loadSchedule();
  }

  Future<List<dynamic>> _loadSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final classe = prefs.getString('user_classe') ?? '';
    if (mounted) setState(() => _userClasse = classe);
    if (classe.isEmpty) return [];
    return await ApiService.getSchedule(classe);
  }

  Future<void> _refresh() async {
    final future = _loadSchedule();
    setState(() => _scheduleFuture = future);
    await future.catchError((_) => <dynamic>[]);
  }

  Color _getColorForSubject(int index) {
    const colors = [
      AppColors.accentBlue,
      AppColors.tileGreen,
      AppColors.tileRed,
      AppColors.tileOrange,
      AppColors.tilePurple,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              "schedule.title".tr(),
              style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context)),
            ),
            if (_userClasse.isNotEmpty)
              Text(
                _userClasse,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedText(context),
                ),
              ),
          ],
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Rafraîchir',
            color: AppColors.headerText(context),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 90,
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: days.length,
              itemBuilder: (context, index) {
                final isSelected = selectedDayIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => selectedDayIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    width: 65,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.navBarBg(context) : AppColors.cardBg(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderColor(context)),
                    ),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOutCubic,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.headerText(context),
                          fontWeight: FontWeight.bold,
                        ),
                        child: Text("schedule.${days[index].toLowerCase()}".tr()),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _scheduleFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(children: [
                      SizedBox(
                        height: 300,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.mutedText(context)),
                              const SizedBox(height: 12),
                              Text('Erreur de chargement',
                                  style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              Text('Tirez vers le bas pour réessayer',
                                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ]),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(children: [
                      SizedBox(
                        height: 300,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_today_rounded, size: 48, color: AppColors.mutedText(context)),
                              const SizedBox(height: 12),
                              Text(
                                _userClasse.isEmpty
                                    ? 'Aucune classe assignée.'
                                    : 'Aucun emploi du temps pour $_userClasse.',
                                style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w600),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "L'admin n'a pas encore publié votre emploi du temps.",
                                style: TextStyle(color: AppColors.mutedText(context), fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              Text('↑ Tirez vers le bas pour actualiser',
                                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                    ]),
                  );
                }

                final todayString = days[selectedDayIndex];
                final dayItems = snapshot.data!
                    .where((item) => item['day_of_week'] == todayString)
                    .toList();

                if (dayItems.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(children: [
                      SizedBox(
                        height: 300,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.free_breakfast_rounded, size: 48, color: AppColors.mutedText(context)),
                              const SizedBox(height: 12),
                              Text('Aucun cours ce jour-là.',
                                  style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ]),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: dayItems.length + 1,
                    itemBuilder: (context, index) {
                      if (index == dayItems.length) return const SizedBox(height: 100);
                      final item = dayItems[index];
                      return ScheduleItem(
                        time: "${item['start_time']}\n${item['end_time']}",
                        subject: item['subject'] ?? 'Unknown',
                        room: item['room'] ?? 'TBD',
                        type: item['class_type'] ?? 'Cours',
                        color: _getColorForSubject(index),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
