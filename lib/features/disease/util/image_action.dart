import 'package:farmer/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

class ImageAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const ImageAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Material(
            color: onTap == null
                ? Colors.grey.shade100
                : Colors.white,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(15),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Icon(
                  icon,
                  size: 24,
                  color: onTap == null
                      ? Colors.black26
                      : AppConstants.brandGreen,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: onTap == null
                ? Colors.black38
                : AppConstants.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
