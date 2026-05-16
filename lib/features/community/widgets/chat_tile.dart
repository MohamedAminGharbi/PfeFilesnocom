// A reusable list tile widget representing a chat room summary in the community hub.

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ChatTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool hasUnread;

  const ChatTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.hasUnread = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOutCubic,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.mainText(context)),
                  child: Text(title),
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOutCubic,
                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 12),
                  child: Text(subtitle),
                ),
              ],
            ),
          ),
          if (hasUnread)
            Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.tileRed, shape: BoxShape.circle)),
          Icon(Icons.chevron_right_rounded, color: AppColors.mutedText(context)),
        ],
      ),
    );
  }
}
