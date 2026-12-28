import 'package:farmer/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

class OverviewRow extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const OverviewRow({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppConstants.brandGreen,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
