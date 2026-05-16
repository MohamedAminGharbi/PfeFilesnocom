// A widget representing a single class session or event in the schedule.

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ScheduleItem extends StatelessWidget {
  final String time;
  final String subject;
  final String room;
  final String type;
  final Color color;

  const ScheduleItem({
    super.key,
    required this.time,
    required this.subject,
    required this.room,
    required this.type,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              style: TextStyle(color: AppColors.mutedText(context), fontSize: 12, fontWeight: FontWeight.bold),
              child: Text(time),
            ),
          ),
          Column(
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              Expanded(child: Container(width: 2, color: color.withValues(alpha: 0.2))),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg(context),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOutCubic,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.mainText(context)),
                          child: Text(subject),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(type, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: AppColors.mutedText(context)),
                      const SizedBox(width: 4),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeInOutCubic,
                        style: TextStyle(color: AppColors.mutedText(context), fontSize: 13),
                        child: Text(room),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
