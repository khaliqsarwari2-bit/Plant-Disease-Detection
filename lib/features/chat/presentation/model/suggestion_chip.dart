import 'package:flutter/material.dart';

class SuggestionChip extends StatelessWidget {
  const SuggestionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(
        icon,
        size: 17,
        color: const Color(0xFF12B981),
      ),
      label: Text(label),
      onPressed: onTap,
      side: BorderSide(
        color: const Color(0xFF12B981).withValues(alpha: 0.25),
      ),
    );
  }
}
