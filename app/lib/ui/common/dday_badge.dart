import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DdayBadge extends StatelessWidget {
  final int dDay;
  const DdayBadge({super.key, required this.dDay});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isUrgent = dDay <= 2;
    final color = isUrgent ? c.red : c.accent;
    final text = dDay < 0 ? '종료' : dDay == 0 ? 'D-DAY' : 'D-$dDay';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
