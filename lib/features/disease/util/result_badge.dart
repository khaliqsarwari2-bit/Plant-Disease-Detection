import 'package:farmer/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

class ResultBadge extends StatelessWidget {
  final int count;

  const ResultBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: count > 0
            ? AppConstants.brandGreen.withValues(alpha: 0.12)
            : Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count found',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: count > 0
              ? AppConstants.brandGreen
              : Colors.orange.shade800,
        ),
      ),
    );
  }
}
