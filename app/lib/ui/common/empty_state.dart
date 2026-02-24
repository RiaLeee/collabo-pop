import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EmptyState extends StatelessWidget {
  final String message;
  final String? buttonText;
  final VoidCallback? onTap;

  const EmptyState({
    super.key,
    required this.message,
    this.buttonText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: TextStyle(color: c.grey, fontSize: 15),
          ),
          if (buttonText != null) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: onTap,
              child: Text(buttonText!),
            ),
          ],
        ],
      ),
    );
  }
}
