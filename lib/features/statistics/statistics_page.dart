import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../activities/domain/activity_record.dart';
import '../activities/presentation/activity_cubit.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Farm Statistics')),
      body:
          BlocBuilder<ActivityCubit, ActivityState>(builder: (context, state) {
        final planting = state.recordsOf(ActivityType.planting).length;
        final harvesting = state.recordsOf(ActivityType.harvesting).length;
        return ListView(padding: const EdgeInsets.all(18), children: [
          _StatCard(
              title: 'Planting records',
              value: planting,
              icon: Icons.spa_outlined),
          _StatCard(
              title: 'Harvesting records',
              value: harvesting,
              icon: Icons.agriculture_outlined),
          _StatCard(
              title: 'Total activities',
              value: planting + harvesting,
              icon: Icons.analytics_outlined),
          const SizedBox(height: 12),
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                      'Statistics are calculated from activity records saved locally on this device.'))),
        ]);
      }));
}

class _StatCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  const _StatCard(
      {required this.title, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          leading: Icon(icon, color: Colors.green, size: 32),
          title: Text(title),
          trailing: Text('$value',
              style:
                  const TextStyle(fontSize: 25, fontWeight: FontWeight.bold))));
}
