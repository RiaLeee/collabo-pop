import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DdayBadge extends StatelessWidget {
  final int dDay;
  final bool isSoldoutType;
  final bool isUpcoming;
  const DdayBadge({super.key, required this.dDay, this.isSoldoutType = false, this.isUpcoming = false});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    if (isSoldoutType) {
      const purple = AppColors.neonPurple;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: purple.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: purple.withValues(alpha: 0.4)),
        ),
        child: const Text(
          '품절 시 종료',
          style: TextStyle(
            color: purple,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final isUrgent = dDay <= 2;
    final color = isUrgent ? c.red : c.accent;
    final text = dDay < 0
        ? '종료'
        : dDay == 0
            ? 'D-DAY'
            : isUpcoming
                ? '시작 D-$dDay'
                : 'D-$dDay';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(2),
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
