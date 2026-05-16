// A layout container widget used to group related settings items.

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class SettingsContainer extends StatelessWidget {
  final List<Widget> children;

  const SettingsContainer({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: children.asMap().entries.map((entry) {
          int index = entry.key;
          Widget child = entry.value;
          bool isLast = index == children.length - 1;

          if (isLast) return child;
          return Column(
            children: [
              child,
              Divider(height: 1, thickness: 1, color: AppColors.dividerColor(context), indent: 56),
            ],
          );
        }).toList(),
      ),
    );
  }
}
