import 'package:farmer/features/activities/domain/activity_record.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LatestActivityCard extends StatelessWidget {
  final ActivityRecord record;

  const LatestActivityCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final isPlanting = record.type == ActivityType.planting;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: isPlanting
              ? Colors.green.withValues(alpha: 0.12)
              : Colors.orange.withValues(alpha: 0.12),
          child: Icon(
            isPlanting
                ? Icons.spa_outlined
                : Icons.agriculture_outlined,
            color: isPlanting ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          record.crop,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${record.field}\n${DateFormat.yMMMd().format(record.date)}',
          ),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
