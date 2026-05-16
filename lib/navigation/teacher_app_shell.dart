// Defines the main navigation structure and layout for teacher users.

import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import '../core/theme/app_colors.dart';
import '../features/teacher/teacher_dashboard.dart';
import '../features/schedule/schedule_page.dart';
import '../features/community/community_hub.dart';
import '../features/profile/identity_hub.dart';
import '../features/study_buddy/screens/study_buddy_screen.dart';

class TeacherAppShell extends StatefulWidget {
  const TeacherAppShell({super.key});

  @override
  State<TeacherAppShell> createState() => _TeacherAppShellState();
}

class _TeacherAppShellState extends State<TeacherAppShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const TeacherDashboard(),
    const SchedulePage(),
    const StudyBuddyScreen(),
    const CommunityHub(),
    const IdentityHub(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        index: _currentIndex,
        height: 75,
        backgroundColor: Colors.transparent,
        color: AppColors.navBarBg(context),
        buttonBackgroundColor: AppColors.navBarBg(context),
        animationDuration: const Duration(milliseconds: 400),
        animationCurve: Curves.easeInOutCubic,
        items: [
          _navIcon(Icons.grid_view_rounded, 0),
          _navIcon(Icons.calendar_month_rounded, 1),
          _navIcon(Icons.smart_toy_rounded, 2),
          _navIcon(Icons.forum_rounded, 3),
          _navIcon(Icons.person_pin_rounded, 4),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _navIcon(IconData icon, int index) {
    bool isSelected = _currentIndex == index;
    return Icon(
      icon,
      size: 28,
      color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
    );
  }
}
