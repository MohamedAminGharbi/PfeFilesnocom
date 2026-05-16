// A reusable row widget for individual settings options or toggles.

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final Widget? trailing;
  final String? trailingText;
  final bool hideArrow;
  final Color? textColor;
  final VoidCallback? onTap;

  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.iconColor,
    this.trailing,
    this.trailingText,
    this.hideArrow = false,
    this.textColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: textColor ?? AppColors.mainText(context))),
      trailing: trailing ?? (hideArrow
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingText != null) Text(trailingText!, style: TextStyle(color: AppColors.mutedText(context), fontSize: 13)),
                if (trailingText != null) const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.mutedText(context)),
              ],
            )),
      onTap: onTap,
    );
  }
}
